from Sweep import *
from MeasurePower import measure
from WheelWork import tyres
import numpy as np
def change(f,i,p):
 d=prepare(f,i,p)
 x=p/'Case.LMSMotionSolverInput'
 raw=x.read_bytes()
 assert raw.count(b'BANDED    ')==1
 alt=raw.replace(b'BANDED    ',b'ITERATIVE ')
 x.write_bytes(alt)
 d.update(base_hash=d['deck_sha'],deck_sha=hashlib.sha256(alt).hexdigest())
 return d
def alternative(k):
 target=folder/(k+'.json')
 if target.exists():return
 f,i=inputs(k,100);p=b.base/'Cases'/f.parent.name/f'pass{i}'
 try:
  d=b.runjob(f,i,1100)
  if not d.get('finished'):raise RuntimeError(d)
  d.update(m.extract.read(p/'job.json'));m.geometry(p,d,p);m.metrics(p,d)
  d.pop('series',None);d.pop('solver_path',None)
  d.update(measure(p))
  path=p/'Case.LMSMotionResults'
  a=np.memmap(path,mode='r',offset=path.stat().st_size-70000*d['frames'],dtype='<f4',shape=(d['frames'],17500))
  d.update(tyres(a,(p/'Case.LMSMotionSolverInput').read_bytes()))
  d['balance_pct']=100*(d['unallocated']-d['tire'])/d['budget']
  d['maxY']=float(np.max(a[:,[261,461,661]]));d['minY']=float(np.min(a[:,[261,461,661]]));d['maxX']=float(np.max(abs(a[:,[260,460,660]])))
  del a
  d.update(code=k,warnings=dict(collections.Counter(re.findall(r'\[(\d{4})\]',(p/'Case.LMSMotionInfo').read_text('gbk',errors='replace')))))
  target.write_text(json.dumps(d,allow_nan=False))
  print(k,d['verified'],d['sparse'],round(d['balance_pct'],3),flush=True)
  assert p.resolve().is_relative_to(b.base.resolve()) and b.base.name.startswith('Alternate_')
  m.shutil.rmtree(p)
 except Exception:
  print(k,traceback.format_exc(),flush=True)
if __name__=='__main__':
 folder=Path('Alternatives');folder.mkdir(exist_ok=True)
 b.base=m.extract.base=Path(tempfile.mkdtemp(prefix='Alternate_',dir=folder))
 b.prepare=change
 with cf.ThreadPoolExecutor(int(sys.argv[1])) as pool:list(pool.map(alternative,sorted(profiles)))
 print('complete',flush=True)
