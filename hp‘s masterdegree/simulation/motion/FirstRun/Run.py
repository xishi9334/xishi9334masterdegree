from pathlib import Path
import os,sys,hashlib,subprocess,shutil,struct,re,math,csv
base=Path(__file__).resolve().parent
def run():
 vl=Path(os.environ.get('VL_HOME',r'D:\Program Files\LMS\LMS Virtual.Lab 13.3\VirtualLab'))
 bin=vl/'DynMotionSolver/execute/intel64'
 env=dict(os.environ,VLMOTIONSLV=str(vl/'DynMotionSolver'),TIC_IGNORE_EXTINIT='1',PLATFORM='intel64',TWMode='VL')
 env['PATH']=str(bin)+';'+str(vl/'win_b64/code/bin')+';'+env['PATH']
 deck=base/'Case.LMSMotionSolverInput'
 if hashlib.sha256(deck.read_bytes()).hexdigest()!='add9c23116c85dd0ee6203336724ac704ec11b97c9d28780c023ad721855d254':raise ValueError('Input changed')
 out=base/'Output'
 out.mkdir(exist_ok=True)
 if out.resolve()!=out:raise ValueError('Use a local Output directory')
 with (out/'Summary.txt').open('w') as h:h.write('RUNNING or incomplete')
 shutil.copyfile(deck,out/deck.name)
 print('[1/3] Running Motion 13.3 | 1111',flush=True)
 with (out/'Console.txt').open('wb') as log:
  subprocess.run([str(bin/'motionslv.exe'),deck.name],cwd=out,env=env,stdout=log,stderr=subprocess.STDOUT,check=True,timeout=600)
 print('[2/3] Checking Stop.1 and full trajectory')
 log=(out/'Case.LMSMotionInfo').read_bytes()
 if b'Final integrator statistics' not in log or b'ERRCOD' in log or b'Execution halted by stop element "Stop.1"' not in log:raise ValueError('Missing stop event')
 rows=[]
 with (out/'Case.LMSMotionResults').open('rb') as f:
  blocks,marker,n=struct.unpack_from('<iii',f.read(136),124)
  start=7760+80*blocks
  if marker!=-1 or n<2 or f.seek(0,2)!=start+70000*n:raise ValueError('Unexpected output format')
  f.seek(start)
  for i in range(n):
   data=f.read(70000)
   row=[struct.unpack_from('<f',data,4*j)[0] for j in [0,141,140,17360,17362,17376]]
   if not all(map(math.isfinite,row)) or (rows and row[0]<=rows[-1][0]):raise ValueError('Bad frame')
   rows.append(row)
 t,y,x,vy,_,_=rows[-1]
 travel=y-rows[0][1]
 on=next(row[0] for row in rows if min(row[4:])>1)
 l,r=[max(row[j] for row in rows) for j in (4,5)]
 with (out/'Trace.csv').open('w',newline='') as f:
  w=csv.writer(f);w.writerow(['time_s','Y_m','X_m','Vy_mps','left_N','right_N']);w.writerows(rows)
 if not(0<=vy<=1.01 and abs(t-4.306967)<.01 and abs(on-.612)<.005 and abs(travel-143.411)<.5 and abs(l-9786.8)<50 and abs(r-9684.6)<50):raise ValueError('Outside reference range')
 msg='PASS 1111\nframes=%d\nload_s=%.6f\nstop_s=%.6f\ntravel_m=%.4f\nfinal_mps=%.4f\nleft_N=%.2f\nright_N=%.2f\nsparse=%d'%(n,on,t,travel,vy,l,r,log.count(b'[1027]'))
 (out/'Summary.txt').write_text(msg)
 print('[3/3] '+msg)
if __name__=='__main__':run()
