from full24 import *
import os,time,traceback
dest=root/'Reports'/'Dynamics'
def setup(f,i,p):
    mode,prof=divmod(i,1000000)
    a=prepare(f,prof,p)
    deck=p/'Case.LMSMotionSolverInput'
    lines=deck.read_bytes().splitlines()
    ang=a['yaw_deg']
    speed=a['speed_kmh']/3.6
    vx,vy=[float(lines[j][20:40])/3 for j in [7746,7766]]
    assert abs(math.hypot(vx,vy)-speed)<.002,(vx,vy)
    if mode%10==1:
        lines[7746]=lines[7746][:20]+b.num(0)+lines[7746][40:]
        lines[7766]=lines[7766][:20]+b.num(3*speed)+lines[7766][40:]
    variant=mode//10
    if variant in [1,2,3,4]:
        lines[6504]=lines[6504].replace(b'SPARSE    ',[b'',b'FULL      ',b'DENSE     ',b'BANDED    ',b'MUMPS     '][variant])
    if variant==5 or variant>=7:
        j=next(j for j,x in enumerate(lines) if x.startswith(b'BODY     EBODY1 '))
        lines[j+5]=b.num(.001)*4
    if variant in (12,13,14,15,19,20,21,22,23):
        count=0
        for j,x in enumerate(lines):
            if not x.startswith(b'BODY     EBODY') or not 25<=int(x.split()[1][5:])<=125:continue
            m=float(lines[j+5][:20])
            radius=.0115
            transverse=m*(3*radius**2+.3**2)/12
            lines[j+5]=lines[j+5][:20]+b.num(transverse)*2+b.num(m*radius**2/2)
            count+=1
        assert count==101
    if variant==23:
        for j,gain,src in ((7651,0.95,124),(7098,1.05,625)):
            target=632 if src==124 else 631
            expr=f'test((dist_m(HIEROBJECT124,HIEROBJECT632)>2.05),{gain}*SPLINE_CURVE1(dist_m(HIEROBJECT{src},HIEROBJECT{target})),0)'.encode()
            assert 79<len(expr)<=158
            lines[j:j+2]=[expr[:79]+b'\\',expr[79:].ljust(80)]
        a.update(bias=.05,local=True)
    if variant in (19,20,21,22):
        bias={19:0,20:.025,21:-.025,22:.05}[variant]
        for j,gain in ((7651,1-bias),(7098,1+bias)):
            assert b'SPLINE_CURVE1' in lines[j]
            expr=f'test((dist_m(HIEROBJECT124,HIEROBJECT632)>2.05),{gain:g}*SPLINE_CURVE1((dist_m(HIEROBJECT625,HIEROBJECT631)+dist_m(HIEROBJECT124,HIEROBJECT632))*0.5),0)'.encode()
            assert 79<len(expr)<=158
            lines[j:j+2]=[expr[x:x+79]+b'\\' for x in range(0,len(expr)-79,79)]+[expr[(len(expr)-1)//79*79:].ljust(80)]
        a['bias']=bias
    if 7<=variant<=11 or variant in (13,14,15):
        stiff,damp={7:(1e8,3000),8:(1e8,10000),9:(1e7,3000),10:(5e7,5000),11:(1e8,1000),13:(1e7,3000),14:(1e8,10000),15:(5e7,5000)}[variant]
        for j in range(6610,6788,19):
            assert float(lines[j][:20])==1e8 and float(lines[j][20:40])==1e5
            lines[j]=b.num(stiff)+b.num(damp)+lines[j][40:]
        a.update(stiff=stiff,damp=damp)
    if variant==6:
        lines[6516]=lines[6516].replace(b'FALSE',b'TRUE ').replace(b'         1     BANDED',b'         2     BANDED')
    deck.write_bytes(b'\r\n'.join(lines)+b'\r\n')
    a.update(attempt=i,deck_sha=hashlib.sha256(deck.read_bytes()).hexdigest(),vx_orig=vx,vy_orig=vy)
    return a
b.prepare=setup
def run(job):
    k,i=job
    name=rows[k]['id']
    assert rows[k]['status']!='zero'
    p=b.base/'Cases'/name/f'pass{i}'
    target=dest/('Study' if '--study' in sys.argv else 'Pilot')/str(i)/(k+'.json')
    if target.exists():return
    target.parent.mkdir(parents=True,exist_ok=True)
    f=root/'Grid/SM_Results/AnalysisCase.5'/name/('AnalysisCase.5.'+name+'.LMSMotionSolverInput')
    assert hashlib.sha256(f.read_bytes()).hexdigest()==rows[k]['source_sha']
    while b.memory()<1200:time.sleep(3)
    d=b.runjob(f,i,480)
    try:
        h=p/'Case.LMSMotionInfo'
        log=h.read_text('gbk',errors='replace') if h.exists() else ''
        d.update(warnings=dict(collections.Counter(re.findall(r'\[(\d{4})\]',log))),tail=log[-460:] if not d['finished'] else '')
        if d['finished']:
            d.update(extract.read(p/'job.json'))
            if 'bias' in d:check_split(p,d)
            geometry(p,d,p)
            metrics(p,d)
        else:d['verified']=False
    except Exception:
        d['verified']=False;d['issue']=traceback.format_exc()[-460:]
    d.update(code=k,solver_path='')
    target.with_suffix('.tmp').write_text(json.dumps(d))
    target.with_suffix('.tmp').replace(target)
    print(k,i,d.get('status'),d.get('verified'),d.get('sparse'),d.get('max_abs_x_m'),d.get('elapsed'),d.get('error',''),d.get('issue',''),flush=True)
    assert p.resolve().is_relative_to(b.base.resolve()) and b.base.name.startswith('VLstudy_')
    shutil.rmtree(p)
import collections
def check_split(p,d):
    import bisect
    s=(p/'Case.LMSMotionSolverInput').read_bytes().splitlines()
    j=next(i for i,x in enumerate(s) if x.startswith(b'CURVE    ESPLINE_CURVE1 '))
    points=[float(a[k:k+20]) for a in s[j+4:j+504] for k in range(0,80,20)]
    x,y=points[::2],points[1::2]
    err=0
    with (p/'channels.csv').open() as f:
        for r in csv.DictReader(f):
            l,h=float(r['Ldis_m']),float(r['Rdis_m'])
            z=(l+h)/2
            if abs(h-2.05)<1e-5:continue
            force=0
            if h>2.05:
                m=bisect.bisect_right(x,z)
                assert 0<m<len(x)
                force=y[m-1]+(z-x[m-1])*(y[m]-y[m-1])/(x[m]-x[m-1])
            for c,pos,gain in [('Llz_N',l,1+d['bias']),('Rlz_N',h,1-d['bias'])]:
                val=force
                if d.get('local') and h>2.05:
                    m=bisect.bisect_right(x,pos)
                    assert 0<m<len(x)
                    val=y[m-1]+(pos-x[m-1])*(y[m]-y[m-1])/(x[m]-x[m-1])
                err=max(err,abs(float(r[c])-val*gain))
    d['force_check_N']=err
def metrics(p,d):
    deck=(p/'Case.LMSMotionSolverInput').read_bytes().splitlines()
    masses={int(x.split()[1][5:]):float(deck[j+5][:20]) for j,x in enumerate(deck) if x.startswith(b'BODY     EBODY')}
    mass=sum(masses[n] for n in range(2,25) if n not in (3,20))
    def yaw(q):
        w,x,y,z=q
        return math.degrees(math.atan2(2*(w*z+x*y),1-2*(y*y+z*z)))
    maxvx=maxdrift=maxyaw=work=neg=0
    series=[]
    with (p/'Case.LMSMotionResults').open('rb') as h:
        h.seek(-70000*d['frames'],2)
        for j in range(d['frames']):
            a=h.read(70000)
            x,y,z,w,q1,q2,q3,vx,vy,vz=struct.unpack_from('<10f',a,560)
            t=struct.unpack_from('<f',a)[0]
            head=yaw((w,q1,q2,q3))
            fl,dl=struct.unpack_from('<ff',a,17362*4)
            fr,dr=struct.unpack_from('<ff',a,17376*4)
            assert math.isfinite(vx+vy+head+vz)
            if j==0:
                d.update(vx0=vx,vy0=vy,yaw0=head,mass_kg=mass,ke0_J=.5*mass*(vx*vx+vy*vy))
            else:
                dw=.5*((fl+pl)*(dl-xl)+(fr+pr)*(dr-xr))
                work+=dw;neg+=min(dw,0)
            if j%40==0 or j==d['frames']-1:
                series.append([round(v,5) for v in (t,x,y,vx,vy,head,fl,fr)])
            pl,pr,xl,xr=fl,fr,dl,dr
            maxvx=max(maxvx,abs(vx));maxyaw=max(maxyaw,abs(head));maxdrift=max(maxdrift,abs(x-d['x0_m']))
    d.update(vx_end=vx,yaw_end=head,max_vx=maxvx,max_yaw=maxyaw,drift_m=maxdrift,work_J=work,reverse_J=neg,work_ratio=work/d['ke0_J'],series=series)
    d['ic_ok']=abs(d['yaw0']-d['yaw_deg'])<.03 and abs(math.hypot(d['vx0'],d['vy0'])-d['speed_kmh']/3.6)<.03 and abs(d['vx0']-(0 if d['attempt']//1000000%10 else d['vx_orig']))<.03
if __name__=='__main__':
    keys=[k for k,v in rows.items() if v['status']!='zero'] if sys.argv[2]=='all' else sys.argv[2].split(',')
    with tempfile.TemporaryDirectory(prefix='VLstudy_') as temp:
        b.base=extract.base=Path(temp)
        with cf.ThreadPoolExecutor(int(sys.argv[1])) as pool:list(pool.map(run,[(k,int(i)) for k in keys for i in sys.argv[3:] if i.isdigit()]))

