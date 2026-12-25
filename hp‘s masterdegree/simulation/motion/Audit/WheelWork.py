import numpy as np
def tyres(z,deck):
 bodies=[int(x.split()[2][4:]) for x in deck.splitlines() if x.startswith(b'TIRE     BTIRE_COMPLEX')]
 assert bodies==[7,17,12]
 t=z[:,0].astype(float)
 power=np.zeros(len(t));out={}
 for idx,body in enumerate(bodies):
  j=body*40-20;k=9560+40*idx
  w=z[:,j+24:j+27].astype(float)
  q=z[:,j+3:j+7].astype(float);dq=z[:,j+10:j+14].astype(float)
  assert np.allclose(w,2*(q[:,0:1]*dq[:,1:]-dq[:,0:1]*q[:,1:]+np.cross(q[:,1:],dq[:,1:])),atol=.002)
  for l in (k,k+3):
   assert np.allclose(np.linalg.norm(z[:,l:l+3],axis=1),np.linalg.norm(z[:,l+18:l+21],axis=1),atol=.01)
  rate=-np.sum(z[:,j+7:j+10].astype(float)*z[:,k+18:k+21]+w*z[:,k+21:k+24],axis=1)
  out['tire'+str(body)]=np.trapz(rate,t)
  power+=rate
 out['tire']=np.trapz(power,t)
 ix=np.unique(np.r_[0:len(t):2,len(t)-1])
 out['tireQuad']=abs(out['tire']-np.trapz(power[ix],t[ix]))
 return out
