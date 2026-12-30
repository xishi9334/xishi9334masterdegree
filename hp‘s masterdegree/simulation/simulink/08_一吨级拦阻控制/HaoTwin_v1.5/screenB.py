import numpy as np
ref=np.genfromtxt('benchmark.csv',delimiter=',',names=True)
dt=.0005;N=8500;Ts=.002;h=1.8;J=2500;cy=1400;cr=3500;m=1000
def gains(scale,ang,sw,wd):
 F=np.diag([30,5,ang*10,10])*sw
 Ks=[]
 Q=np.diag([1,.1,ang,1])
 for x,v,T in zip(*(ref[k][::-4] for k in ['x_m','v_mps','tension_N'])):
  l=np.hypot(x,5);k=2*T*x*x/l**3;f=2*T*x/l;d=1000*10/l
  A=np.array([[0,1,0,0],[-k/m,-cy/m,(k*h+cy*v)/m,0],[0,0,0,1],[h*k/J,0,-h*(h*k+f)/J,-cr/J]])
  B=np.array([[0],[d/m],[0],[-h*d/J]])
  A=np.eye(4)+Ts*A;B=B*Ts
  K=(B.T@F@A)/(Ts*scale+B.T@F@B)
  F=Q*Ts+A.T@F@(A-B@K)
  Ks.append(K[0])
 return np.array(Ks)[::-1]*wd
G=np.array([gains(*a) for a in [(1,50,1,0),(.1,50,1,1),(.03,20,1,1),(.01,40,2,1),(.035,80,1,1),(.015,10,1,1),(.006,20,10,1)]])
ic=np.array([[.5,0],[1,0],[0,4],[1,4],[1,-4],[1.5,6],[1.5,-6],[0,2],[.5,-2],[.5,2]])
nc=len(ic);n=nc*len(G)
y0,psi=np.tile(ic,(len(G),1)).T;psi=np.deg2rad(psi)
s=np.zeros((12,n));s[1]=40;s[2]=y0;s[4]=psi
Y=np.array([5,-5])[:,None];l0=abs(Y-y0+h*np.sin(psi))
def val(s):
 x,v,y,vy,p,r=s[:6];co=np.cos(p);si=np.sin(p);xx=x+h*(np.cos(psi)-co);dy=Y-y+h*si;l=np.hypot(xx,dy);nx=-xx/l;ny=dy/l
 u=-nx*(v+h*r*si)-ny*(vy-h*r*co)
 e=l-l0-s[6:8];om=s[8:10];M=s[10:];T=np.where(e>0,np.maximum(40000*e+250*(u-om*.1),0),0)
 fx=(nx*T).sum(axis=0);fy=(ny*T).sum(axis=0)
 W=-np.clip(cy*(vy*co-v*si),-4400,4400)
 a=np.empty_like(s);a[0]=v;a[1]=(fx-si*W)/m;a[2]=vy;a[3]=(fy+co*W)/m;a[4]=r;a[5]=(h*(si*fx-co*fy)-cr*r)/J;a[6:8]=.1*om
 dw=(.1*T-M/.95-om*.1)/.15;a[8:10]=np.where((om<=0)&(dw<0),0,dw)
 a[10:]=(cmd-M)/.03
 return a,T
I=D=prev=cmd=0;end=np.zeros_like(s);peak=np.zeros(n);Yp=peak.copy();Pp=peak.copy()
for j in range(N):
 a,T=val(s)
 if j%4==0:
  ref0=ref['tension_N'][min(7040,j)];ff=max(0,ref['oldJB_required_brake_Nm'][min(j+90,7040)])
  d=-1000*(G[:,min(j//4,1760),:][:,None,:]*s[2:6].T.reshape(-1,nc,4)).sum(axis=2).reshape(-1)
  d=np.clip(d,-3100,3100)*min(max(0,(j*dt-.04)/.12),1)
  d=np.array([d,-d]);err=ref0+d-T;D=(.02*D+T-prev)/.022;prev=T
  raw=ff+.095*d+.002*err+I-.00035*D;cmd=np.clip(raw,0,800);I+=.002*.25*err*((raw<800)|(err<0))*((raw>0)|(err>0))
  a[10:]=(cmd-s[10:])/.03
 peak=np.maximum(peak,T.max(axis=0));Yp=np.maximum(Yp,abs(s[2]));Pp=np.maximum(Pp,abs(s[4]))
 s+=dt*val(s+.5*dt*a)[0]*(s[1]>0);s[8:10]=np.maximum(0,s[8:10])
for i in range(len(G)):
 k=slice(i*nc,(i+1)*nc)
 print(i,np.round(s[2,k],3),np.round(np.rad2deg(s[4,k]),2),np.round([np.mean(abs(s[2,k])),np.mean(abs(np.rad2deg(s[4,k]))),max(Yp[k]),max(np.rad2deg(Pp[k])),max(peak[k]),max(abs(s[3,k]))],3))

