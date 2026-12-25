from pathlib import Path
import numpy as np,hashlib,json,struct,time,sys,traceback,os
def measure(p):
 f=p/'Case.LMSMotionResults'
 raw=(p/'Case.LMSMotionSolverInput').read_bytes();s=raw.splitlines()
 with f.open('rb') as h:
  blocks,flag,n=struct.unpack_from('<iii',h.read(136),124)
 start=7760+80*blocks
 assert flag==-1 and 1<n<=10020 and f.stat().st_size==start+70000*n
 a=np.memmap(f,mode='r',offset=start,dtype='<f4',shape=(n,17500))
 t=a[:,0].astype(float)
 assert t[0]==0 and np.all(np.diff(t)>0)
 z=a[[0,-1],:].astype(float)
 # Local result blocks for this validated release and cable discretization only.
 masses={int(x.split()[1][5:]):float(s[j+5][:20]) for j,x in enumerate(s) if x.startswith(b'BODY     EBODY')}
 assert len(masses)==127
 K=z[:,59:5100:40].sum(1)
 U=9.80665*(z[:,22:5100:40]@np.array([masses[i] for i in range(1,128)]))
 avail=K[0]-K[1]+U[0]-U[1]
 assert avail>0
 linkError=max(float(np.max(abs(a[:,i]-a[:,j]))) for i,j in [(12480,17376),(12500,17362)])
 assert np.allclose(z[:,1]+K,z[:,2],rtol=1e-5,atol=1.)
 assert all(np.all(a[:,k]==500) for k in (12520,12540))
 def work(i):
  return sum(np.trapz(a[::i,j].astype(float),a[::i,j+1].astype(float)) for j in (17362,17376))
 brake=work(1)
 preload=500*sum(z[1,j]-z[0,j] for j in [17363,17377])
 # Compare 100 actual axial force channels against the input spring and dashpot law.
 i0=next(j for j,x in enumerate(s) if x.startswith(b'TSDA     ETSDA6 '))
 ts=[s[j+8] for j,x in enumerate(s) if x.startswith(b'TSDA     ETSDA') and int(x.split()[1][5:])>=6]
 assert len(ts)==100 and all([float(x[k:k+20]) for k in range(0,80,20)]==[1300000.,.3,3600.,0.] for x in ts)
 dx=a[:,5380:7380:20].astype(float)
 v=a[:,5381:7380:20].astype(float)
 F=a[:,5382:7380:20].astype(float)
 error=float(np.max(abs(F-1.3e6*dx-3600*v)))
 spring=650000*np.sum(dx[-1]**2-dx[0]**2)
 damper=3600*np.trapz((v*v).sum(1),t)
 axial=np.trapz((v*F).sum(1),t)
 # Bushing work sign checked against equal and opposite body moments.
 bp=np.zeros(n)
 for j in range(3):
  ma=a[:,12583+j:16583:40].astype(float);mb=a[:,12589+j:16589:40].astype(float)
  assert np.max(abs(ma+mb))<.01
  bp-=np.sum(ma*(a[:,1004+j:5004:40]-a[:,1044+j:5044:40]),1)
 bush=np.trapz(bp,t)
 rem=avail-brake-preload-spring-damper-bush
 check=dict(E0=z[0,2],E1=z[1,2],PE0=z[0,1],PE1=z[1,1],linkError=linkError,nativeOtherPE=z[1,1]-z[0,1]-(U[1]-U[0])-spring)
 after=np.min(a[:,[261,461,661]],axis=1)>90
 return dict(**check,hash=hashlib.sha256(raw).hexdigest(),n=n,K0=K[0],K1=K[1],dU=U[1]-U[0],budget=avail,brake=brake,preload=preload,spring=spring,damper=damper,axial= axial,lawError=error,bush=bush,unallocated=rem,unallocatedPct=rem*100/avail,rawPct=100*(avail-brake)/avail,bushQuad=abs(bush-np.trapz(bp[::2],t[::2])),minLoadAfter=float(np.min(a[after][:,[9562,9602,9642]].sum(1))) if after.any() else None)
