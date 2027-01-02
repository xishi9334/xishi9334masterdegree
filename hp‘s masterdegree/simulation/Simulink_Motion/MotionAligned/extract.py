"""Extract M12 aircraft states and measured actuator histories, SI units."""
from pathlib import Path
import numpy as np, csv, struct, hashlib
root=Path(__file__).resolve().parent
s=next((root.parents[1]/'simulink').glob('08_*/BufferMPC_1t_v1.13'))
raw=root/'inputs'
raw.mkdir(exist_ok=True)
cases=[]
for code,base,idx in [('2114','s60',1),('2311','v60',6),('2411','v60',3)]:
 d=root/'native'/code
 p=d/'Case.LMSMotionResults'
 deck=(d/'Case.LMSMotionSolverInput').read_bytes().splitlines()
 with p.open('rb') as h:b,flag,n=struct.unpack_from('<iii',h.read(136),124)
 off=7760+80*b
 assert p.stat().st_size==off+n*70000 and flag==-1
 a=np.memmap(p,mode='r',dtype='<f4',offset=off,shape=(n,17500))
 assert np.all(np.diff(a[:,0])>0) and 0<a[-1,148]<=1 and np.all(a[:,[12520,12540]]==500)
 assert np.max(abs(a[:,[12500,12480]]-a[:,[17362,17376]]))<.2
 y=a[:,981:4982:40]
 it=np.flatnonzero(np.max(abs(y-y[0]),axis=1)>.0001)[0]-1
 bodies={int(l.split()[1][5:]):[float(deck[j+5][q:q+20]) for q in (0,20,40,60)]+[float(deck[j+6][q:q+20]) for q in (0,20,40)] for j,l in enumerate(deck) if l.startswith(b'BODY     EBODY')}
 parts=[]
 for i in sorted(set(range(2,25))-{3,20}):
  j=40*i-20
  X,Y,Z,w,x,u,z=a[it,j:j+7].astype(float)
  m,Ix,Iy,Iz,Ixy,Ixz,Iyz=bodies[i]
  v=np.array([2*(x*z-w*u),2*(u*z+w*x),1-2*(x*x+u*u)])
  A=np.array([[Ix,Ixy,Ixz],[Ixy,Iy,Iyz],[Ixz,Iyz,Iz]])
  moving=np.ptp(a[:,j+1])>100
  assert moving==(i not in (8,9,13,14,18,19))
  parts.append([i,int(moving),m,X,Y,v@A@v])
 q=np.array(parts);r=q[q[:,1]==1];M=r[:,2].sum();cg=r[:,2]@r[:,3:5]/M
 par=q[:,2]*np.sum((q[:,3:5]-cg)**2,axis=1)
 J=sum(r[:,5])+sum(par[q[:,1]==1])
 np.savetxt(raw/(code+'_parts.csv'),np.c_[q,par],delimiter=',',fmt='%.12g',header='body,moving,mass_kg,X_m,Y_m,localProjected_kgm2,parallel_kgm2',comments='')
 w,x,y,z=a[:,143:147].astype(float).T
 yaw=np.unwrap(np.arctan2(2*(w*z+x*y),1-2*(y*y+z*z)))
 dyaw=a[:,166]+(2*(w*y-x*z))*(np.cos(yaw)*a[:,164]+np.sin(yaw)*a[:,165])/np.sqrt(1-(2*(w*y-x*z))**2)
 t=a[:,0].astype(float)
 tt=np.round(t-t[it],6)
 motion=np.c_[tt,a[:,141].astype(float)-a[it,141],-a[:,140],np.degrees(yaw),a[:,148],-a[:,147],np.degrees(dyaw),a[:,12500],a[:,12480],a[:,17363],a[:,17377]]
 np.savetxt(raw/(code+'.csv'),motion[it:],fmt='%.12g',delimiter=',',comments='',header='t_s,x_m,y_m,psi_deg,vx_mps,vy_mps,r_dps,FL_N,FR_N,DL_m,DR_m')
 f=s/(base+'_curves.csv')
 old=np.genfromtxt(f,delimiter=',',skip_header=1);old=old[old[:,-1]==idx]
 np.savetxt(raw/(code+'_old.csv'),old[:,[0,1,2,3,4,5,6,11,12]],delimiter=',',fmt='%.14g',header='t_s,x_m,y_m,psi_deg,vx_mps,vy_mps,r_dps,ML_Nm,MR_Nm',comments='')
 cases.append([int(code),M,J,t[it],q[:,2].sum(),cg[0]-a[it,140],cg[1]-a[it,141],tt[-1],tt[np.flatnonzero(a[:,17362]>0)[0]],tt[np.flatnonzero(a[:,17376]>0)[0]]])
 print(cases[-1],motion[it,:7],old[-1,[0,4,11,12]])
np.savetxt(raw/'cases.csv',cases,delimiter=',',fmt='%.12g',comments='',header='code,mass_kg,Iz_kgm2,t_origin_s,oldMass_kg,cgXoffset_m,cgYoffset_m,end_s,FL_on_s,FR_on_s')

