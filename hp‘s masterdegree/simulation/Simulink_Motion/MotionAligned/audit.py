from metrics import *
import hashlib
rows=[]
for c in cases:
 m=read(path(c,'motion'))
 assert abs(np.trapz(m[:,4],m[:,0])-m[-1,1])<.002
 assert abs(np.trapz(m[:,6],m[:,0])+m[0,3]-m[-1,3])<.003
 for k,check in [('matched','halfStep'),('guideNoB','check')]:
  a=read(path(c,k));b=read(path(c,check))
  assert max(abs(a[0,:7]-m[0,:7]))<1e-8
  n=min(len(m),len(a))-1
  err=np.max(abs(a[:n,7:9]/.095-500-m[:n,7:9]))
  assert err<1e-6,err
  sa=scores(a,m);sb=scores(b,m)
  t=gate(m,1)[0]
  delta=sa['distance_m']-sb['distance_m']
  ds=sa['duration_s']-sb['duration_s']
  assert abs(delta)<.01 and abs(ds)<.001
  def band(x):return (gate(x,2)-gate(x,55))[:2]
  assert gate(a,2)[0]<t
  v=(band(a)/band(m)-1)*100
  rows.append(dict(code=c,stage=k,maxForceResidual_N=err,halfStepDiff_m=delta,halfStepDiff_s=ds,peakTorque_Nm=np.max(a[:n,7:9]),extensionAfterMotionFile_ms=max(0,1000*(gate(a,1)[0]-m[-1,0])),distance55to2_pct=v[1],time55to2_pct=v[0]))
write('audit.csv',rows)
for r in rows: print(r)
