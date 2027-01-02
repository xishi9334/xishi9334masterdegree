from pathlib import Path
import csv, math
import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import brentq
def solve(J,K,C,M,dt):
 def rhs(t,z):
  x,v,s,w,F,G=z
  l=math.hypot(x,5);c=x/l
  T=max(0,K*(l-5-s)+C*(c*v-.1*w))
  q=min(1,t/.4);u=M*q*q*(3-2*q)
  rate=(F-G)/.008;gain=1+min(max(rate,0)/80000,1)
  B=min(675,max(0,u-gain*(.009*(F-u/.095)+.00026*rate)))
  a=(.1*T-B/.95-.1*w)/J
  return v,-2*T*c/1000,.1*w,max(0,a) if w<=0 else a,(T-F)/.006,(F-G)/.008
 def stop(t,z):return z[1]
 stop.terminal=True
 sol=solve_ivp(rhs,[0,4.4],[0,40,0,0,0,0],events=stop,max_step=dt,rtol=2e-8,atol=1e-10)
 assert sol.status==1
 t=sol.t;x,v,s,w,F,G=sol.y;l=np.hypot(x,5);c=x/l
 T=np.maximum(0,K*(l-5-s)+C*(c*v-.1*w))
 g=2*T*c/9810
 return [x[-1],t[-1],max(T),max(g),max(g[t<=.1]),max(g[t<=.2]),max(T[t<=.1]),t[np.argmax(T)],t[np.argmax(g)]]
def cases():
 base=[.15,40000,250]
 yield 'base',1,base
 for i,key in enumerate('JKC'):
  for a in [.5,.75,1.25,1.5]:
   p=base.copy();p[i]*=a;yield key,a,p
if __name__=='__main__':
 out=Path(__file__).parent
 with (out/'matrix.csv').open('w',newline='') as f,(out/'independent.csv').open('w',newline='') as g:
  w=csv.writer(f);a=csv.writer(g);w.writerow('id factor scale J K C M'.split())
  labels='x t peakT peakG g100 g200 tension100 tT tG'.split()
  a.writerow(['id']+['fixed_'+k for k in labels]+labels)
  for j,(key,scale,p) in enumerate(cases(),1):
   fixed=solve(*p,600.75,.0005)
   m=round(brentq(lambda M:solve(*p,M,.004)[0]-70.20,560,650,xtol=.0001),2) if j>1 else 600.75
   w.writerow([j,key,scale,*p,m]);f.flush()
   adjusted=solve(*p,m,.00025);a.writerow([j,*fixed,*adjusted]);g.flush()
   print(j,key,scale,m,round(fixed[0],4),np.round(adjusted,4),flush=True)
