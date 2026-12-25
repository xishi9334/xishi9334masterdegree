from pathlib import Path
import sys,os,time,math,struct,csv,hashlib,json,tempfile,collections,re,concurrent.futures as cf,traceback,threading
r=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(r/'Tools'))
import dynamics as m
b=m.b
out=Path(__file__).resolve().parent/'MatrixRuns'
b.subprocess.Popen=m.rt.P
profiles={x['code']:int(x['profile']) for x in csv.DictReader((r/'Reports/Dynamics/Convergence.csv').open(encoding='utf-8-sig'))}
assert len(profiles)==144
def prepare(f,i,p):
 a=m.setup(f,i,p)
 path=p/'Case.LMSMotionSolverInput'
 s=path.read_bytes().splitlines()
 count=0
 for j,x in enumerate(s):
  if x.startswith(b'CONTACT  GCONT_SPHR_EXTR') and s[j+3].startswith(b'LINE_ARC_CURVE2 '):
   assert float(s[j+11][:20])==-90 and float(s[j+11][20:40])==90
   s[j+11]=b'-2.000000000000E+002'+b.num(200)+s[j+11][40:];count+=1
   assert len(s[j+11])==80 and [float(s[j+11][k:k+20]) for k in (0,20)]==[-200,200]
 assert count==10 and len(s[6517])==80
 raw=b'\r\n'.join(s)+b'\r\n';path.write_bytes(raw)
 a.update(deck_sha=hashlib.sha256(raw).hexdigest(),bounds=count)
 return a
b.prepare=prepare
def inputs(k,h):
 name=m.rows[k]['id']
 f=r/'Grid/SM_Results/AnalysisCase.5'/name/('AnalysisCase.5.'+name+'.LMSMotionSolverInput')
 assert hashlib.sha256(f.read_bytes()).hexdigest()==m.rows[k]['source_sha']
 return f,121000000+profiles[k]*1000+h
def run(item):
 k,h=item
 target=out/(k+'_'+str(h)+'.json')
 if target.exists():return
 f,i=inputs(k,h);p=b.base/'Cases'/f.parent.name/f'pass{i}'
 while b.memory()<1200:time.sleep(2)
 try:
  d=b.runjob(f,i,1100)
  log=p/'Case.LMSMotionInfo'
  txt=log.read_text('gbk',errors='replace') if log.exists() else ''
  d.update(warnings=dict(collections.Counter(re.findall(r'\[(\d{4})\]',txt))),code=k)
  if d['finished']:
   d.update(m.extract.read(p/'job.json'));m.geometry(p,d,p);m.metrics(p,d)
   d.pop('series',None);d.pop('solver_path',None);d.update(code=k)
   from Budget import energy
   energy(p,d)
  else:d.update(verified=False,tail=txt[-600:])
  target.with_suffix('.tmp').write_text(json.dumps(d,allow_nan=False));target.with_suffix('.tmp').replace(target)
  print(k,h,d.get('verified'),d.get('elapsed'),d.get('sparse'),flush=True)
  if k=='1111' and h==100:
   for ext in ['Info','SolverInput']: (out/('Sample.LMSMotion'+ext)).write_bytes((p/('Case.LMSMotion'+ext)).read_bytes())
  if p.resolve().is_relative_to(b.base.resolve()) and b.base.name.startswith('BatchMotion_'):m.shutil.rmtree(p)
 except Exception:
  print(k,h,traceback.format_exc(),flush=True)
  (out/(k+'_'+str(h)+'.err')).write_text(traceback.format_exc())
if __name__=='__main__':
 out.mkdir(exist_ok=True)
 b.base=m.extract.base=Path(tempfile.mkdtemp(prefix='BatchMotion_',dir=out))
 print(b.base,flush=True)
 keys=sorted(profiles) if sys.argv[2]=='all' else sys.argv[2].split(',')
 jobs=[(k,h) for h in map(int,sys.argv[3:]) for k in keys]
 with cf.ThreadPoolExecutor(int(sys.argv[1])) as pool:list(pool.map(run,jobs))
 print('complete',flush=True)
