"""Run each 13.3 design export in isolation. No modifications to CAD or source decks."""
import os,sys,math,re,json,time,hashlib,struct,csv,ctypes,subprocess,concurrent.futures as cf
from pathlib import Path
base=Path(__file__).resolve().parent.parent
vl=Path(r'D:\Program Files\LMS\LMS Virtual.Lab 13.3\VirtualLab')
bin=vl/'DynMotionSolver/execute/intel64'
env=dict(os.environ,VLMOTIONSLV=str(vl/'DynMotionSolver'),TIC_IGNORE_EXTINIT="1",PLATFORM='intel64',TWMode='VL')
env['PATH']=str(bin)+';'+str(vl/'win_b64/code/bin')+';'+env['PATH']
def num(x):
    v,e=f'{x:.13e}'.split('e')
    return f'{v}E{int(e):+04d}'.encode()
def prepare(inp,attempt=1,folder=None):
    key=inp.parent.name
    a,b,c,d=map(int,re.findall(r'R(\d)',key))
    vy=[200,215,225,0][a-1]
    angle=[0,2,4,6][b-1]
    ht=[5,7,9][c-1]
    extra=[1.8,3.6,5.3,0][d-1]
    raw=inp.read_bytes()
    lines=raw.splitlines()
    assert len(raw)>1300000 and raw.count(b'INITIAL  EINITCOND_2_BODY4 ')==1
    j=next(i for i,x in enumerate(lines) if x.startswith(b'INITIAL  EINITCOND_2_BODY4 '))
    assert b'X.DIFF' in lines[j+1] and b'BODY126' in lines[j]
    old=float(lines[j+2][:20])
    assert abs(old-(.15+1.727*math.sin(angle/57.3)))<1e-6,(old,angle)
    lines[j+2]=num(old+extra)+lines[j+2][20:]
    # The original table is [0, 0.0915) and dist_m is nonnegative.
    j=next(i for i,x in enumerate(lines) if x.startswith(b'EXPRESS  DEXPRESSION50 '))
    x=b'dist_m (HIEROBJECT115, HIEROBJECT118)'
    assert lines[j+2].strip()==b'(SPLINE_CURVE9('+x+b')*0.5)'
    expr=b'(SPLINE_CURVE9(test (('+x+b'>0.091499999),0.091499999,'+x+b'))*0.5)'
    lines[j]=lines[j].replace(b'FALSE              1',b'FALSE              2')
    lines[j+2:j+3]=[expr[:79]+b'\\',expr[79:].ljust(80)]
    j=next(i for i,x in enumerate(lines) if x.startswith(b'DYNAMIC  E'))
    h=[.0005,.0001,.00025,.0002,.0004,.000125][attempt-1]
    lines[j+1]=num(h)+lines[j+1][20:]
    assert num(h) and len(lines[j+1])==80
    # Auxiliary camera is fixed to ground. Keep mass, regularize its singular rotational inertia only.
    j=next(i for i,x in enumerate(lines) if x.startswith(b'BODY     EBODY1 '))
    assert lines[j+5]==num(1e-9)+num(1e-27)*3 and b'Camera ' in raw
    lines[j+5]=num(1e-9)*4
    s=b'\r\n'.join(lines)+b'\r\n'
    s=s.replace(b'  500000000;',b'   10000000;')
    assert b'500000000;' not in s
    if folder:
        (folder/'Case.LMSMotionSolverInput').write_bytes(s)
    return dict(id=key,speed_kmh=vy,yaw_deg=angle,LZSR_mm=ht,extra_m=extra,icX_m=old+extra,step_s=h,attempt=attempt,
                source_sha=hashlib.sha256(raw).hexdigest(),deck_sha=hashlib.sha256(s).hexdigest())
def memory():
    m=(ctypes.c_ulonglong*8)();m[0]=64
    ctypes.windll.kernel32.GlobalMemoryStatusEx(m)
    return min(m[2],m[4])/1e6
def runjob(inp,attempt,timeout):
    out=base/'Cases'/inp.parent.name/f'pass{attempt}'
    out.mkdir(exist_ok=False,parents=True)
    t=time.time()
    meta={'id':inp.parent.name,'attempt':attempt}
    try:
        meta=prepare(inp,attempt,out)
        (out/'input.json').write_text(json.dumps(meta,indent=2))
        proc=subprocess.Popen([str(bin/'motionslv.exe'),'Case.LMSMotionSolverInput'],env=env,cwd=out,creationflags=subprocess.CREATE_NO_WINDOW,stdout=subprocess.DEVNULL,stderr=subprocess.STDOUT)
        meta['pid']=proc.pid
        (out/'pid').write_text(str(proc.pid))
        try:meta['exit']=proc.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            proc.kill();proc.wait()
            meta['timeout']=True
        f=out/'Case.LMSMotionInfo'
        log=f.read_text('gbk',errors='replace') if f.exists() else ''
        last=re.findall(r'Current time\s*=\s*(\S+)',log)
        meta.update(stop='Execution halted by stop element "Stop.1"' in log,final_s=float(last[-1]) if last else None,
            sparse=log.count('Warning from Sparse matrix'),hookwarn=log.count('curve element "LZG/Spline Curve.1"'),warn1494=log.count('[1494]'),
            finished=('Final integrator statistics' in log and 'ERRCOD' not in log and 'Run aborted' not in log and meta.get('exit')==0))
    except Exception as ex:
        meta.update(error=repr(ex),finished=False)
    meta['elapsed']=round(time.time()-t,1)
    (out/'job.json').write_text(json.dumps(meta,indent=2))
    return meta
def main():
    n,attempt,timeout=map(int,sys.argv[1:4])
    work=set(sys.argv[4:])
    with cf.ThreadPoolExecutor(n) as pool:
        pending={}
        while True:
            for task in list(pending):
                if task.done():
                    r=task.result();print('done',r['id'],r['finished'],r.get('final_s'),r.get('sparse'),r.get('error',''),flush=True)
                    del pending[task]
            sources=sorted((base/'Grid').rglob('*.LMSMotionSolverInput'))
            todo=[f for f in sources if (not work or f.parent.name in work) and not (base/'Cases'/f.parent.name/f'pass{attempt}').exists() and f.parent.name not in pending.values()]
            if not todo and not pending and (len(sources)>=192 or work):break
            if len(pending)<n and todo and memory()>450:
                f=todo[0]
                if f.stat().st_size>1300000 and time.time()-f.stat().st_mtime>1:
                    print('run',f.parent.name,round(memory()),flush=True)
                    pending[pool.submit(runjob,f,attempt,timeout)]=f.parent.name
                    time.sleep(.45)
                    continue
            time.sleep(2)
if __name__=='__main__':main()

