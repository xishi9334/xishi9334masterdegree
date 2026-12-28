"""Independent Maxwell 3D jobs. Existing completed cases are reusable."""
from pathlib import Path
import json,subprocess,sys,csv,os,time,concurrent.futures
root=Path(__file__).resolve().parent
def available(tag):
    for d in sorted(root.glob(tag+'_20*'),reverse=True):
        if all((d/('AD5090_'+key+'.csv')).is_file() for key in ('Current','Torque','Speed','Loss')) and 'Normal completion of simulation' in (d/'batch.log').read_text(errors='ignore'):return d
def make():
    jobs=[]
    for rpm,t,dt in [(1500,40,.3125),(1900,32,.16),(1000,45,.375),(300,100,1.25)]:
        for I in (24,16,8):
            for gap in (1.,.85):
                tag=f'G{round(100*gap)}I{I}N{rpm}'
                if I==24 and gap==.85 and rpm!=300:continue
                jobs.append((tag,I,gap,rpm,t,dt,False))
    jobs.insert(0,('DC24',24,.85,1500,40,.3125,True))
    for tag,I,gap,rpm,t,dt,dc in jobs:
        p=dict(sector=True,coil_height=134,disc=27,bore=60,rpm=[rpm],core=35,shoe=39,stage_ms=t,turns=350,sigma=3500000,amps=I,voltage=dc,WorkingFace=10,GapFaces=10,cores=1,groups={tag:[['AD5090',gap,rpm,15,dt]]})
        (root/(tag+'.json')).write_text(json.dumps(p,indent=2))
    return [j[0] for j in jobs]
def work(tag):
    if available(tag):return True
    print(time.ctime(),'start',tag,flush=True)
    with (root/(tag+'.log')).open('w') as f:
        r=subprocess.run([sys.executable,'-B',str(root/'solve.py'),tag],cwd=root,stdout=f,stderr=f)
    good=bool(available(tag))
    print(time.ctime(),'finish',tag,r.returncode,good,flush=True)
    return good
if __name__=='__main__':
    jobs=make()
    if len(sys.argv)>1:jobs=[j for j in jobs if j in sys.argv[1:]]
    with concurrent.futures.ThreadPoolExecutor(max_workers=5) as pool:
        results=[pool.submit(work,j) for j in jobs]
        status=[r.result() for r in results]
    sys.exit(0 if all(status) else 1)
