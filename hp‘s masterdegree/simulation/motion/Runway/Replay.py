from pathlib import Path
import sys,subprocess,os
vl=Path(r'D:\Program Files\LMS\LMS Virtual.Lab 13.3\VirtualLab')
bin=vl/'DynMotionSolver/execute/intel64'
env=dict(os.environ,VLMOTIONSLV=str(vl/'DynMotionSolver'),TIC_IGNORE_EXTINIT='1',PLATFORM='intel64',TWMode='VL')
env['PATH']=str(bin)+';'+str(vl/'win_b64/code/bin')+';'+env['PATH']
os.chdir(Path(__file__).resolve().parent)
base=Path('Baseline.LMSMotionSolverInput').read_bytes()
for name in sys.argv[1:]:
 out=Path(name)
 assert name in ('Base','Long','Fine','Flat')
 out.mkdir(exist_ok=False)
 lines=base.splitlines()
 if name!='Base':
  n=0
  for i,l in enumerate(lines):
   if l.startswith(b'CONTACT  GCONT_SPHR_EXTR') and lines[i+3].startswith(b'LINE_ARC_CURVE2 '):
    assert float(lines[i+11][:20])==-90 and float(lines[i+11][20:40])==90
    lines[i+11]=b'-2.000000000000E+0022.0000000000000E+002'+lines[i+11][40:];n+=1
  print('bounds',n,flush=True)
  assert n
  assert lines[7680].startswith(b'CURVE    ESPLINE_CURVE2 ') and float(lines[7687][:20])==50
  if name=='Flat':lines[7687]=b'2.1000000000000E+002'+lines[7687][20:]
  if name=='Flat':lines[7684]=b'-2.100000000000E+002'+lines[7684][20:]
  if name=='Fine':lines[6516]=b'1.0000000000000E-004'+lines[6516][20:]
 data=b'\r\n'.join(lines)+b'\r\n'
 assert len(data)==len(base)
 (out/'Case.LMSMotionSolverInput').write_bytes(data)
 with (out/'Console.txt').open('wb') as log:subprocess.run([str(bin/'motionslv.exe'),'Case.LMSMotionSolverInput'],cwd=out,env=env,stdout=log,stderr=subprocess.STDOUT,timeout=300,check=True)
 txt=(out/'Case.LMSMotionInfo').read_bytes()
 print(name,b'Final integrator statistics' in txt,b'Execution halted by stop element "Stop.1"' in txt,txt.count(b'Warning from Sparse'),flush=True)

