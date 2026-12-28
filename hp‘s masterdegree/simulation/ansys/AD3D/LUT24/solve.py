import asyncio,sys,os,time,subprocess,socket,json,math,traceback
from pathlib import Path
from fastmcp import Client
ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'mcp' if (ROOT/'mcp').is_dir() else ROOT.parents[2]/'tools/aedt_workflow_mcp'))
import aedt_workflow_mcp as m

cfg=json.loads((ROOT/(sys.argv[1]+'.json')).read_text(encoding='utf-8-sig'))
tag=sys.argv[1] if len(sys.argv)>1 else 'G2'
cfg['cases']=cfg['groups'][tag]
out=ROOT/(tag+'_'+time.strftime('%Y%m%d_%H%M%S'))
def log(*v):
    print(*v,flush=True)
    with (out/'run.log').open('a',encoding='utf8') as f:print(*v,file=f)

class Brake(m.AedtWorkflow):
    def build_brake(self,project:str,design:str,gap:float,speed:float,mesh:float,dt:float):
        """Build axial retarder with two independently banded opposed rotors."""
        p=self._project(project,writable=True)
        p.InsertDesign("Maxwell 3D",design,"Transient","")
        a=self._app(project,design,writable=True)
        mod=a.modeler
        mod.model_units='mm'
        N=cfg['turns']
        t=cfg['stage_ms']
        speeds=cfg['rpm']
        n=len(speeds)
        motion=f'{speeds[-1]}rpm'
        for j in range(n-1,0,-1):motion=f'if(Time<{t*j}ms,{speeds[j-1]}rpm,{motion})'
        bh=json.loads((ROOT/'steel1008.json').read_text(encoding='utf-8-sig'))
        for name,sig in [('PoleSteel',0),('DiscSteel',cfg['sigma'])]:
            mat=a.materials.add_material(name)
            mat.permeability=bh
            mat.conductivity=sig
        def cyl(name,x,z,r,l,mat):
            obj=mod.create_cylinder('Z',[x,0,z],r,l,num_sides=0,name=name,material=mat)
            assert obj,name
            return obj
        def ring(name,x,z,r,ri,l,mat):
            obj=cyl(name,x,z,r,l,mat)
            tool=cyl('Void'+name,x,z-1,ri,l+2,'vacuum')
            assert mod.subtract(name,tool.name,keep_originals=False)
            return obj
        L=81.5
        for i,side in enumerate([1,-1]):
            thick=cfg.get('disc',20)
            d=ring('Disc'+str(i),0,L+gap if side>0 else -L-gap-thick,176,cfg.get('bore',80),thick,'DiscSteel')
            d.color=(70,120,156)
            wrap=cyl('Wrap'+str(i),0,side*(L+gap*.75),178,side*(thick+2),'vacuum')
            wrap.transparency=.98
            band=cyl('Band'+str(i),0,side*(L+gap/2),180,side*(thick+5),'vacuum')
            band.transparency=.96
        log('rotors built')
        groups=[];sheets=[];coils=[]
        for i in range(1 if cfg.get('sector') else 8):
            hcoil=cfg.get('coil_height',116);x=130; rc=cfg.get('core',27); ri=rc+1 if rc!=27 else 29; ro=48 if rc!=27 else 47
            core=cyl('Pole'+str(i),x,-72,rc,144,'PoleSteel')
            shoes=[cyl('Shoe'+str(i)+'x'+str(j),x,z,cfg.get('shoe',42),10,'PoleSteel') for j,z in enumerate([-L,L-10])]
            assert mod.unite([core.name]+[z.name for z in shoes])
            wire=ring('W'+str(i),x,-hcoil/2,ro,ri,hcoil,'copper')
            sheet=mod.create_rectangle('XZ',[x+ri,0,-hcoil/2],[hcoil,ro-ri],name='Terminal'+str(i))
            assert sheet;log(sheet.name,sheet.bounding_box)
            if i:assert mod.rotate([wire.name,sheet.name,core.name],'Z',45*i)
            sheets.append(sheet.name);coils.append(wire.name)
            core.color=(96,108,121)
            wire.color=(201,110,48)
        if cfg.get('sector'):
            region=cyl('Outer',0,-170,255,340,'vacuum')
            parts=['Disc0','Disc1','Wrap0','Wrap1','Band0','Band1','Outer']
            assert mod.split(parts,'ZX',sides='PositiveOnly')
            assert mod.rotate(parts,'Z',-45)
            assert mod.split(parts,'ZX',sides='NegativeOnly')
            assert mod.rotate(parts,'Z',45)
            assert mod.rotate(['W0','Pole0','Terminal0'],'Z',22.5)
            faces=[(f.id,f.center) for f in mod['Outer'].faces if len(f.edges)==4 and abs(f.area-86700)<1]
            log('faces',faces)
            master=next(k for k,p in faces if p and abs(p[1])<.01 and p[0]>100 and abs(p[2])<.01)
            slave=next(k for k,p in faces if p and abs(p[1]-p[0])<.01 and abs(p[2])<.01)
            assert a.assign_master_slave(master,slave,['0mm']*3,['0mm','0mm','100mm'],['0mm']*3,['0mm','0mm','100mm'],reverse_master=True,reverse_slave=False,same_as_master=False)
            assert a.change_symmetry_multiplier(8)
        else:region=mod.create_region(40)
        log('objects',mod.solid_names,mod.sheet_names)
        if cfg['voltage']:
            winding=a.assign_winding(winding_type='Voltage',is_solid=False,current=4*cfg['amps'],parallel_branches=4,voltage=24,resistance=.25,name='FieldDC')
        else:
            winding=a.assign_winding(is_solid=False,current=str(cfg['amps'])+'A',name='FieldDC')
        cs=[]
        for i,sheet in enumerate(sheets):
            c=a.assign_coil([sheet],conductors_number=N,polarity='Positive' if i%2==0 else 'Negative',name='Term'+str(i))
            assert c
            cs.append(c.name)
        assert a.add_winding_coils(winding.name,cs)
        assert a.eddy_effects_on(['Disc0','Disc1'],True,False)
        assert a.eddy_effects_on(coils,False,False)
        for i in range(2):
            moving=a.assign_rotate_motion('Band'+str(i),has_rotation_limits=False,angular_velocity=motion)
            assert moving
            log('motion',moving.name)
        assert a.mesh.assign_length_mesh(['Disc0','Disc1'],True,mesh,None,'DiscMesh')
        # Local tangential edge controls on every interface crossed by axial flux.
        # Do not rely on face indices after sector cuts.
        controls={'WorkingFace':[],'GapFaces':[]}
        for name,level,key,count in [('Disc',L+gap,'WorkingFace',2),('Wrap',L+.75*gap,'GapFaces',2),('Band',L+.5*gap,'GapFaces',2),('Pole',L,'GapFaces',1)]:
            for i in range(count):
                sel=[]
                for face in mod[name+str(i)].faces:
                    zz=[float(v.position[2]) for v in face.vertices]
                    if not zz or max(zz)-min(zz)>1e-5 or abs(abs(zz[0])-level)>1e-5:continue
                    if name=='Pole' and face.area<4000:continue
                    sel.append(face.id)
                    log(key,name,i,face.id,zz[0],face.area)
                assert len(sel)==(2 if name=='Pole' else 1),(name,sel)
                controls[key].extend(sel)
        for k,ids in controls.items():
            if k=='WorkingFace' and cfg.get('skin'):
                assert a.mesh.assign_skin_depth(ids,skin_depth='1.5mm',triangulation_max_length='10mm',layers_number='2',name='Skin2')
                continue
            if not cfg[k]:continue
            assert a.mesh.assign_length_mesh(ids,False,cfg[k],None,k)
        setup=a.create_setup('Pulse')
        setup.props['StopTime']=f'{n*t}ms'
        setup.props['TimeStep']=f'{dt}ms'
        assert setup.update()
        assert setup.set_save_fields(start=0,stop=n*t,count=t,units='ms')
        return {'design':design,'setup':setup.name}
    def solve_setup(self,project:str,design:str,setup:str,cores:int=1):
        """Run a transient analysis, with trace checks at export."""
        a=self._app(project,design,writable=True)
        if not a.analyze_setup(setup,cores=cores,blocking=True):
            raise self._error("Transient solve failed",project,design)
        return {'analyzed':setup}
    def extract_brake(self,project:str,design:str):
        """List transient quantities."""
        a=self._app(project,design,writable=True)
        post=a.post
        log('solutions',a.existing_analysis_sweeps)
        cats=post.available_quantities_categories(report_category='Transient',solution='Pulse : Transient')
        for cat in cats:
            log(cat,post.available_report_quantities(report_category='Transient',solution='Pulse : Transient',quantities_category=cat))
        rpt=a.odesign.GetModule('ReportSetup')
        if recover:
            names=list(rpt.GetAllReportNames() or [])
            if names:rpt.DeleteReports(names)
        for title,expr in [('Torque',['Moving1.Torque','Moving2.Torque']),('Loss',['SolidLoss']),('EMF',['InducedVoltage(FieldDC)']),('Current',['Current(FieldDC)' if cfg['voltage'] else 'InputCurrent(FieldDC)']),('Speed',['Moving1.Speed','Moving2.Speed'])]:
            try:
                rpt.CreateReport(title,'Transient','Rectangular Plot','Pulse : Transient',[],['Time:=',['All']],['X Component:=','Time','Y Component:=',expr])
                rpt.ExportToFile(title,str(out/(design+'_'+title+'.csv')),False)
            except Exception as e:log('report error',str(e))
            if not (out/(design+'_'+title+'.csv')).is_file():raise RuntimeError('Missing '+title)
        return {'design':design}

async def run(port):
    m.TOOL_NAMES=(*m.TOOL_NAMES,'build_brake','extract_brake')
    w=Brake(out,'2024.2',port,*m.load_pyaedt())
    async with Client(m.create_server(w),timeout=43200) as c:
        async def call(tool,**kw):
            log(tool,kw)
            r=await c.call_tool(tool,kw)
            log(r.data)
        project='Telma3D_'+tag
        await call('connect_aedt',port=port,non_graphical=True)
        if recover:
            await call('open_project',relative_path=project+'.aedt')
        else:
            await call('new_project',name=project)
        try:
            for name,g,v,h,dt in cfg['cases']:
                ctx=dict(project=project,design=name)
                if not recover:
                    await call('build_brake',**ctx,gap=g,speed=v,mesh=h,dt=dt)
                    await call('save_project',project=project)
                    if cfg.get('build_only'):continue
                    await call('solve_setup',**ctx,setup='Pulse',cores=cfg.get('cores',1))
                    await call('save_project',project=project)
                await call('extract_brake',**ctx)
                await call('save_project',project=project)
            await call('save_project',project=project)
        finally:
            await call('disconnect_aedt')
if __name__=='__main__':
    if not __debug__:raise RuntimeError("Use normal Python execution without -O")
    out.mkdir()
    recover=len(sys.argv)>2
    if recover:
        import shutil
        original=Path(sys.argv[2]).resolve()
        proj='Telma3D_'+tag+'.aedt'
        assert json.loads((original/'params.json').read_text())==cfg
        shutil.copy2(original/proj,out/proj)
        shutil.copytree(original/(proj+'results'),out/(proj+'results'))
        shutil.copy2(original/'batch.log',out/'solve.log')
        log('Read completed simulation from',original)
    log(out)
    (out/'params.json').write_text(json.dumps(cfg,indent=2))
    with socket.socket() as s:
        s.bind(('127.0.0.1',0))
        port=s.getsockname()[1]
    exe=Path(os.environ['ANSYSEM_ROOT242'])/'ansysedt.exe'
    with (out/'client.log').open('w') as f:
        p=subprocess.Popen([str(exe),'-ng','-grpcsrv',str(port)],cwd=out,stdout=f,stderr=f,creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            for _ in range(65):
                if p.poll()!=None:raise RuntimeError('AEDT exit')
                if m.check_port(port)['reachable']:break
                time.sleep(.5)
            asyncio.run(run(port))
        except Exception:
            log(traceback.format_exc())
            raise
        finally:
            if p.poll()==None:p.terminate()
            p.wait()
            (out/f'Telma3D_{tag}.aedt.lock').unlink(missing_ok=True)

























