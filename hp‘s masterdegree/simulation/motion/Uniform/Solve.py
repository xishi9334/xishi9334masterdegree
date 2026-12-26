from pathlib import Path
import sys
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent/'Audit'))
from Sweep import *
from MeasurePower import measure
from WheelWork import tyres
import numpy as np
old=prepare
original=m.check_split
def custom(f,i,p):
 mode=i//1000000
 if mode<300:return old(f,i,p)
 assert mode==361
 lim=15
 slope=.005
 d=old(f,121000000+i%1000000,p)
 path=p/'Case.LMSMotionSolverInput';s=path.read_bytes().splitlines()
 R='dist_m(HIEROBJECT124,HIEROBJECT632)';L='dist_m(HIEROBJECT625,HIEROBJECT631)'
 for j,sign,x in [(7651,'-',R),(7098,'+',L)]:
  expr=f'test(({R}>2.05),(1{sign}test(({R}>{lim}),({R}-{lim})*{slope},0))*SPLINE_CURVE1({x}),0)'.encode()
  if mode>=361:expr=expr.replace(f'({R}-{lim})*{slope}'.encode(),f'test(({R}>{lim+10}),{10*slope},({R}-{lim})*{slope})'.encode())
  rows=[expr[t:t+79]+b'\\' for t in range(0,len(expr)-79,79)]+[expr[(len(expr)-1)//79*79:].ljust(80)]
  assert len(rows) in (3,4) and s[j-2][49:50]==b'2'
  s[j-2]=s[j-2][:49]+str(len(rows)).encode()+s[j-2][50:]
  s[j:j+2]=rows
 raw=b'\r\n'.join(s)+b'\r\n';path.write_bytes(raw)
 d.update(attempt=i,deck_sha=hashlib.sha256(raw).hexdigest(),bias=0,lim=lim,slope=slope)
 return d
def check(p,d):
 if 'lim' not in d:return original(p,d)
 s=(p/'Case.LMSMotionSolverInput').read_bytes().splitlines()
 j=next(i for i,x in enumerate(s) if x.startswith(b'CURVE    ESPLINE_CURVE1 '))
 v=[float(a[k:k+20]) for a in s[j+4:j+504] for k in range(0,80,20)]
 z=np.loadtxt(p/'channels.csv',delimiter=',',skiprows=1)
 u=z[:,8];bias=np.maximum(0,u-d['lim'])*d['slope']
 if d['attempt']//1000000>=361:bias=np.minimum(bias,10*d['slope'])
 d['maxBias']=float(max(bias));assert max(bias)<.5
 d['force_check_N']=float(max(np.max(abs(z[:,i]-np.where(u>2.05,np.interp(z[:,i+1],v[::2],v[1::2])*(1+sign*bias),0))) for i,sign in [(5,1),(7,-1)]))

def resolve(k,h):
 f,i=inputs(k,h)
 mode=121
 if k[-1]=='3':
  mode=361 if k[:2]=='12' else 221
 return f,(1000+mode)*1000000+i%1000000

def build(f,i,p):
 variant,ctrl=divmod(i//1000000,1000)
 assert variant==1 and ctrl in (121,221,361)
 d=custom(f,ctrl*1000000+i%1000000,p)
 deck=p/'Case.LMSMotionSolverInput'
 raw=deck.read_bytes()
 assert raw.count(b'BANDED    ')==1 and raw.splitlines()[6516].endswith(b'BANDED    ')
 raw=raw.replace(b'BANDED    ',b'ITERATIVE ')
 deck.write_bytes(raw)
 d.update(attempt=i,deck_sha=hashlib.sha256(raw).hexdigest())
 return d

def run(k,h):
 ref=next((v for v in csv.DictReader((here/'Runs.csv').open(encoding='utf-8-sig')) if v['code']==k and int(v['step_us'])==h),None)
 if ref is None:raise ValueError('Select a code and a validated maximum step from Runs.csv')
 f,i=resolve(k,h)
 b.prepare=build
 if sys.argv[3:]==['MATRIX']:
  if h!=200:raise ValueError('MATRIX uses 200 us')
  candidate=next((v for v in csv.DictReader((here/'Matrix.csv').open(encoding='utf-8-sig')) if v['code']==k and v['switch']=='True'),None)
  if candidate:
   ref=candidate
   i-=1000000000
   b.prepare=custom
 print('DYNAMIC', 'ITERATIVE' if b.prepare==build else 'BANDED')
 b.base=m.extract.base=Path(tempfile.mkdtemp(prefix='Run_'+k+'_',dir=here))
 p=b.base/'Cases'/f.parent.name/f'pass{i}'
 print(p,flush=True)
 d=b.runjob(f,i,1100)
 if not d.get('finished'):raise RuntimeError(d)
 d.update(m.extract.read(p/'job.json'))
 if 'bias' in d:check(p,d)
 m.geometry(p,d,p)
 m.metrics(p,d)
 d.pop('series',None)
 d.update(measure(p))
 path=p/'Case.LMSMotionResults'
 a=np.memmap(path,mode='r',offset=path.stat().st_size-70000*d['frames'],dtype='<f4',shape=(d['frames'],17500))
 d.update(tyres(a,(p/'Case.LMSMotionSolverInput').read_bytes()))
 d['balance_pct']=100*(d['unallocated']-d['tire'])/d['budget']
 d['same_input']=d['deck_sha']==ref['deck_sha']
 d['drift_difference_m']=d['drift_m']-float(ref['drift_m'])
 (p/'Check.json').write_text(json.dumps(d,indent=2,allow_nan=False))
 for key in ('same_input','verified','drift_m','drift_difference_m','travel_m','final_s','yaw_end','peak_N','left_peak_N','right_peak_N','balance_pct','sparse'):
  if key in d:print(key,d[key])
 if not d['same_input'] or not d['verified']:raise RuntimeError('Inspect Check.json')
if __name__=='__main__':run(sys.argv[1],int(sys.argv[2]))
