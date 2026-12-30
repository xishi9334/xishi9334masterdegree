import numpy as np
a=np.genfromtxt('benchmark.csv',delimiter=',',names=True)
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
K=gains(.035,80,1,1)
print(K[::100].round(3))
np.savetxt("gain.txt",np.c_[a['tension_N'][::4],np.maximum(0,a['oldJB_required_brake_Nm'][np.minimum(np.arange(0,7041,4)+90,7040)]),K])
