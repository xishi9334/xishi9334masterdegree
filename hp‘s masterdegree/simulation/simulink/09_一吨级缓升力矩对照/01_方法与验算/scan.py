from scipy.integrate import solve_ivp
from scipy.optimize import brentq
import numpy as np,csv
def solve(M,k,tau,step=.004):
 def rhs(t,z):
  x,v,s,w=z
  l=np.hypot(x,5);c=x/l
  T=max(0,40000*(l-5-s)+250*(c*v-.1*w))
  q=min(1,t/tau) if k else 1
  if k==2:q=q*q*(3-2*q)
  a=(.1*T-M*q/.95-.1*w)/.15
  return v,-2*T*c/1000,.1*w,max(0,a) if w<=0 else a
 def stop(t,z):return z[1]
 stop.terminal=True
 sol=solve_ivp(rhs,[0,4.4],[0,40,0,0],events=stop,max_step=step,rtol=1e-8,atol=1e-10)
 x,v,s,w=sol.y;l=np.hypot(x,5);c=x/l
 T=np.maximum(0,40000*(l-5-s)+250*(c*v-.1*w))
 g=2*T*c/9810
 return [k,tau,M,x[-1],sol.t[-1],max(T),sol.t[np.argmax(T)],max(g),sol.t[np.argmax(g)],max(g[sol.t<=.2]),max(w)]
if __name__=='__main__':
 with open('scan.csv','w',newline='') as f:
  w=csv.writer(f);w.writerow('mode rise_s plateau_Nm x_m t_s peakT_N timeT_s peakG timeG_s peakG_200ms omegaMax_radps'.split())
  w.writerow(solve(556.59,0,1,.00025))
  for tau in [.1,.15,.2,.25,.3,.4,.5,.6,.8]:
   for k in [1,2]:
    m=brentq(lambda M:solve(M,k,tau)[3]-70.2,530,780,xtol=.0002)
    w.writerow(solve(round(m,2),k,tau,.001));f.flush()
