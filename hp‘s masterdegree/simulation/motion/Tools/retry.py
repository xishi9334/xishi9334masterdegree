import batch192 as b, extract, time, json, sys, threading, concurrent.futures as cf
from pathlib import Path
original=b.prepare
def variant(f,i,out):
    meta=original(f,min(i,6),out)
    if i>6:
        step,tol=[(.0005,.0001),(.0003,.001),(.0005,.00001),(.00035,.001),(.00015,.0001),(.00045,.001),(.00022,.001),(.00018,.001),(.00038,.001),(.00028,.001)][i-7]
        deck=out/'Case.LMSMotionSolverInput'
        lines=deck.read_bytes().splitlines()
        j=next(j for j,x in enumerate(lines) if x.startswith(b'DYNAMIC  E'))+1
        lines[j]=b.num(step)+lines[j][20:40]+b.num(tol)+lines[j][60:]
        deck.write_bytes(b'\r\n'.join(lines)+b'\r\n')
        meta.update(attempt=i,step_s=step,deck_sha=b.hashlib.sha256(deck.read_bytes()).hexdigest())
    return meta
b.prepare=variant
P=b.subprocess.Popen
class Solver(P):
    def __init__(self,*a,**kw):
        self.out=kw['cwd']/'Case.LMSMotionResults'
        super().__init__(*a,**kw)
    def wait(self,timeout=None):
        if not timeout:return super().wait()
        start=t=time.time()
        size=0
        while time.time()-start<timeout and time.time()-t<55:
            try:return super().wait(timeout=5)
            except b.subprocess.TimeoutExpired:pass
            if self.out.exists() and self.out.stat().st_size>size:
                size=self.out.stat().st_size;t=time.time()
        raise b.subprocess.TimeoutExpired(self.args,timeout)
b.subprocess.Popen=Solver
def test(f,i):
    folder=b.base/'Cases'/f.parent.name/f'pass{i}'
    if folder.exists():return
    while b.memory()<600:time.sleep(5)
    d=b.runjob(f,i,500)
    print(d['id'],i,d.get('finished'),d.get('sparse'),d.get('error',''),flush=True)
    return d.get('finished')
def work(f):
    folder=b.base/'Cases'/f.parent.name
    for i in range(4,int(sys.argv[2])+1):
        p=folder/f'pass{i}'
        if p.is_dir():continue
        if test(f,i):break
def ready(f):
    folder=b.base/'Cases'/f.parent.name
    if not (folder/'pass3/job.json').exists():return False
    return not any(json.loads(x.read_text()).get('finished') for x in folder.glob('*/job.json') if x.stat().st_size)
if __name__=='__main__':
    files=sorted((b.base/'Grid').rglob('*.LMSMotionSolverInput'))
    if sys.argv[1]=='study':
        b.base=b.base/'Study'
        f=next(x for x in files if x.parent.name=='C1R1.C2R1.C3R1.C4R4')
        for i in [2,3,4,7,5,6]:test(f,i)
    else:
        with cf.ThreadPoolExecutor(int(sys.argv[1])) as pool:
            seen=set()
            while True:
                for f in files:
                    if f not in seen and ready(f):
                        seen.add(f);pool.submit(work,f)
                if len(sys.argv)<4 or all((b.base/'Cases'/f.parent.name/'pass1/job.json').exists() for f in files):break
                time.sleep(15)
