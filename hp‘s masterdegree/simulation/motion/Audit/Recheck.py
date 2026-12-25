"""Motion 13.3. Launch from Audit. Outputs to a fresh folder, leaving all model inputs unchanged."""
from pathlib import Path
import sys,tempfile,os
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here))
os.environ['MOTION_ROOT']=str(here.parent)
from Sweep import *
import numpy as np
from MeasurePower import measure
from WheelWork import tyres
def run_one(k,h):
 refined=sys.argv[3:]==['REFINED']
 assert k in profiles and (h in (100,150,200) or refined and h==50)
 other=len(sys.argv)>3 and not refined
 if refined:
  import ExtraExtract,ExtraPower
  from Extra import update
  b.prepare=update
  m.extract=ExtraExtract
 if other:
  assert sys.argv[3:] == ['ITERATIVE'] and h==100
  from Alternative import change
  b.prepare=change
 f,i=inputs(k,h)
 b.base=m.extract.base=Path(tempfile.mkdtemp(prefix='Check_'+k+'_',dir=here))
 p=b.base/'Cases'/f.parent.name/f'pass{i}'
 print(p,flush=True)
 d=b.runjob(f,i,1100)
 if not d.get('finished'):raise RuntimeError(d)
 d.update(m.extract.read(p/'job.json'));m.geometry(p,d,p);m.metrics(p,d)
 d.pop('series',None)
 d.update(ExtraPower.measure(p) if refined else measure(p))
 path=p/'Case.LMSMotionResults'
 a=np.memmap(path,mode='r',offset=path.stat().st_size-70000*d['frames'],dtype='<f4',shape=(d['frames'],17500))
 d.update(tyres(a,(p/'Case.LMSMotionSolverInput').read_bytes()))
 d['balance_pct']=100*(d['unallocated']-d['tire'])/d['budget']
 name='Refined.csv' if refined else 'Alternative.csv' if other else 'Runs.csv'
 ref=next(v for v in csv.DictReader((here/name).open(encoding='utf-8-sig')) if v['code']==k and (other or int(v['step_us'])==h))
 d['same_input']=d['deck_sha']==ref['deck_sha']
 d['distance_change_m']=d['travel_m']-float(ref['travel_m'])
 (p/'Check.json').write_text(json.dumps(d,indent=2,allow_nan=False))
 for a in ('same_input','verified','sparse','final_s','travel_m','distance_change_m','drift_m','rawPct','balance_pct'):print(a,d[a])
 if not d['same_input'] or not d['verified']:raise RuntimeError('Review Check.json and Case.LMSMotionInfo')
if __name__=='__main__':run_one(sys.argv[1],int(sys.argv[2]))
