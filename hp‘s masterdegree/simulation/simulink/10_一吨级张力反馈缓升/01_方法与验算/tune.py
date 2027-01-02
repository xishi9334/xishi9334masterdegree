import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import brentq
def run(M,par,step=.003):
 tr,kp,kd,lag,slope=par
 def rhs(t,z,obs=False):
  x,v,s,w,F,G=z
  l=np.hypot(x,5);c=x/l
  T=np.maximum(0,40000*(l-5-s)+250*(c*v-.1*w))
  q=np.minimum(1,t/tr);r=q*q*(3-2*q)
  u=M*r*(1+slope*t)
  rate=(F-G)/lag; gain=1+np.minimum(np.maximum(rate,0)/80000,1); B=np.clip(u-gain*(kp*(F-u/.095)+kd*rate),0,675)
  a=(.1*T-B/.95-.1*w)/.15
  if obs:return T,2*T*c/9810,B,u
  return v,-2*T*c/1000,.1*w,max(0,a) if w<=0 else a,(T-F)/.006,(F-G)/lag
 def stop(t,z):return z[1]
 stop.terminal=True
 a=solve_ivp(rhs,[0,4],[0,40,0,0,0,0],events=stop,max_step=step,rtol=2e-6,atol=1e-8)
 t=a.t;T,g,B,u=rhs(t,a.y,True)
 return [a.y[0,-1],t[-1],max(T),max(g),max(g[t<=.1]),max(g[t<=.2]),max(B),max(abs(np.diff(B)/np.diff(t))),t[np.argmax(g)],max(T[t>.1])]
def tune(par):
 m=brentq(lambda m:run(m,par)[0]-70.2,495,660,xtol=.001)
 return [*par,round(m,2),*run(round(m,2),par,.0005)]

