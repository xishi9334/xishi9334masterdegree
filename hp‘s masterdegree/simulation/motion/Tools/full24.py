from pathlib import Path
import sys,csv,json,struct,shutil,math,hashlib,re,concurrent.futures as cf,tempfile,gzip
root=Path(__file__).resolve().parent.parent
motion=Path(r'D:\masterdegree\simulation\motion')
old=motion/'1T_UAV_192'
sys.path.insert(0,str(old/'Tools'))
import retry as rt,extract
b=rt.b
b.base=extract.base=root
rows={d['code']:d for d in csv.DictReader((old/'cases192.csv').open(encoding='utf-8-sig'))}
codes=[k for k,d in rows.items() if d['status'] in ['no_load','horizon']]
def pars(i):
    shift,step=divmod(i,1000)
    assert 0<=shift<400 and 10<=step<=500
    return (shift/1e4 if shift<300 else .015),step/1e6
def pitch(i):
    n=i//1000
    return .03 if n<300 else (n-20)/1e4
def offset(i,z):
    return pars(i)[0]-(round(z/.03)-5.5)*(pitch(i)-.03)
def prepare(f,i,out):
    shift,step=pars(i)
    a=rt.original(f,3,out)
    p=out/'Case.LMSMotionSolverInput'
    lines=p.read_bytes().splitlines()
    assert float(lines[6506][40:60])==5 and float(lines[6506][60:])==.001
    lines[6517]=b.num(step)+lines[6517][20:]
    for n in range(638,658,2):
        j=next(j for j,x in enumerate(lines) if x.startswith(f'HIEROBJ  EHIEROBJECT{n} '.encode()))+5
        z=float(lines[j][40:60])
        assert .029<z<.301
        if shift:
            loc=z-offset(i,z)
            assert 0<loc<.3
            lines[j]=lines[j][:40]+b.num(loc)+lines[j][60:]
    p.write_bytes(b'\r\n'.join(lines)+b'\r\n')
    a.update(attempt=i,shift_mm=shift*1000,pitch_mm=pitch(i)*1000,step_s=step,deck_sha=hashlib.sha256(p.read_bytes()).hexdigest())
    return a
b.prepare=prepare
def geometry(p,d,out):
    best=0;worst=-1e9;first=None;nearm=0;end=0
    with (p/'Case.LMSMotionResults').open('rb') as h,gzip.open(out/'trace.csv.gz','wt',encoding='ascii',newline='',compresslevel=4) as g:
        h.seek(7760+80*struct.unpack_from('<i',h.read(136),124)[0])
        g.write('t_s,Vy_mps,Y_m,hookY_m,gap_m,near_m,L_N,R_N,right_m,raw_mm,X_m,spring_N\n')
        for j in range(d['frames']):
            a=struct.unpack('<17500f',h.read(70000))
            t,x,y,z=a[0],a[60],a[61],a[62]
            gap=y-max(a[981:4982:40])
            if t>=d['onset_s'] if d['onset_s'] is not None else False:
                worst=max(worst,gap)
                if gap>.5 and first is None:first=t
            near=math.sqrt(min((x-a[k])**2+(y-a[k+1])**2+(z-a[k+2])**2 for k in range(980,4981,40)))
            if d['onset_s'] is not None and t>=d['onset_s']:nearm=max(nearm,near)
            vals=[t,a[17360],a[141],y,gap,near,a[17362],a[17376],a[17377],a[17408]*1000,a[140],a[17409]]
            assert all(map(math.isfinite,vals))
            g.write(','.join(f'{v:.7g}' for v in vals)+'\n')
    d.update(gap_end=gap,gap_max=worst if d['onset_s'] else None,near_max=nearm if d['onset_s'] else None,first_gap=first)
    d['verified']=bool(d['status']=='stop' and first is None and abs(gap)<.5 and nearm<.5 and d['end_mps']>=0 and d['hookwarn']==0 and d['force_check_N']<.01 and d['brake_table_out']==0 and d['cap_error_N']<.01)
def run(item):
    key,i=item
    assert key in codes
    name=rows[key]['id']
    p=b.base/'Cases'/name/f'pass{i}'
    out=root/'Review'/'Full'/key/str(i)
    if (out/'summary.json').exists():return
    if shutil.disk_usage(b.base).free<6e9:raise RuntimeError('Disk reserve')
    f=old/'Grid/SM_Results/AnalysisCase.5'/name/('AnalysisCase.5.'+name+'.LMSMotionSolverInput')
    assert hashlib.sha256(f.read_bytes()).hexdigest()==rows[key]['source_sha']
    d=b.runjob(f,i,720)
    out.mkdir(exist_ok=True,parents=True)
    if d['finished']:
        d=extract.read(p/'job.json')
        geometry(p,d,out)
        for fn in ['Case.LMSMotionSolverInput','Case.LMSMotionInfo']:
            with (p/fn).open('rb') as h,gzip.open(out/(fn+'.gz'),'wb') as g:shutil.copyfileobj(h,g)
    d.update(code=key,solver_path=out.relative_to(root).as_posix())
    (out/'summary.json').write_text(json.dumps(d,indent=1))
    print(key,i,d.get('status'),d.get('verified'),d.get('error'),flush=True)
if __name__=='__main__':
    with tempfile.TemporaryDirectory(prefix='VL24_') as temp:
        b.base=extract.base=Path(temp)
        with cf.ThreadPoolExecutor(int(sys.argv[1])) as pool:list(pool.map(run,[(v.split('.')[0],int(v.split('.')[1])) for v in sys.argv[2:]]))
