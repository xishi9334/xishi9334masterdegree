import math,struct
def energy(p,d):
 s=(p/'Case.LMSMotionSolverInput').read_bytes().splitlines()
 bodies={int(x.split()[1][5:]):[float(s[j+5][i:i+20]) for i in range(0,80,20)] for j,x in enumerate(s) if x.startswith(b'BODY     EBODY')}
 assert all(i in bodies for i in range(1,126))
 def state(a):
  plane=cable=pot=rot=unc=0.
  for i in range(1,126):
   if i in (1,3,20):continue
   j=40*i-20
   e=.5*bodies[i][0]*sum(w*w for w in a[j+7:j+10])
   if i<25:plane+=e
   else:cable+=e
   pot+=9.80665*bodies[i][0]*a[j+2]
   w,x,y,z=a[j+3:j+7];dw,dx,dy,dz=a[j+10:j+14]
   wx,wy,wz=2*(w*dx-x*dw-y*dz+z*dy),2*(w*dy-y*dw-z*dx+x*dz),2*(w*dz-z*dw-x*dy+y*dx)
   I,J,K=bodies[i][1:]
   rot+=.5*(I*wx*wx+J*wy*wy+K*wz*wz)
   unc+=max(abs(wx*wy),abs(wy*wz),abs(wz*wx))*cross[i]
  return plane,cable,pot,rot,unc
 cross={int(x.split()[1][5:]):sum(abs(float(s[j+6][i:i+20])) for i in (0,20,40)) for j,x in enumerate(s) if x.startswith(b'BODY     EBODY')}
 with (p/'Case.LMSMotionResults').open('rb') as f:
  n=d['frames'];f.seek(-70000*n,2)
  a=struct.unpack('<17500f',f.read(70000));f.seek(-70000,2)
  z=struct.unpack('<17500f',f.read(70000))
  e,c,u,r0,q0=state(a);ef,cf,uf,r1,q1=state(z)
  avail=e+c-ef-cf+u-uf+r0-r1
  d.update(rot0=r0,rot1=r1,crossBound=q0+q1)
  d.update(T0=e,T1=ef,C0=c,C1=cf,deltaU=uf-u,available=avail,unassigned=avail-d['work_J'],residual=(avail-d['work_J'])/avail)
  f.seek(-70000*n,2);prev=None;w2=0.;maxY=-1e9;maxX=0.;minY=1e9
  for j in range(n):
   buf=f.read(70000)
   for k in (260,460,660):
    x,y=struct.unpack_from('<ff',buf,4*k);maxY=max(y,maxY);minY=min(y,minY);maxX=max(maxX,abs(x))
   if j%2==0 or j==n-1:
    fl,l=struct.unpack_from('<ff',buf,17362*4);fr,r=struct.unpack_from('<ff',buf,17376*4)
    if prev:w2+=.5*((fl+pl)*(l-xl)+(fr+pr)*(r-xr))
    prev=True;pl,pr,xl,xr=fl,fr,l,r
  d.update(maxY=maxY,minY=minY,maxX=maxX,coarseWork=w2,quadPct=100*abs(w2-d['work_J'])/avail)
  assert math.isfinite(avail) and avail>0
