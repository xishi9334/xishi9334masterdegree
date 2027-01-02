from pathlib import Path
import numpy as np,csv
root=Path(__file__).resolve().parent
def read(p):return np.loadtxt(root/p,delimiter=',',skiprows=1)
def gate(a,v):
 i=np.flatnonzero((a[:-1,4]>v)&(a[1:,4]<=v))[0]
 return a[i]+(a[i+1]-a[i])*(v-a[i,4])/(a[i+1,4]-a[i,4])
def scores(a,m):
 b,e=gate(a,55),gate(a,1)
 u,w=gate(m,55),gate(m,1)
 S=e[1]-b[1];T=e[0]-b[0];M=w[1]-u[1];H=w[0]-u[0]
 def compare(x,y):
  end=min(e[0]-x,w[0]-y)
  t=np.unique(np.clip(np.r_[a[:,0]-x,m[:,0]-y],0,end))
  def rms(j):
   z=np.interp(t+x,a[:,0],a[:,j])-np.interp(t+y,m[:,0],m[:,j])
   return np.sqrt(np.sum(np.diff(t)*(z[:-1]**2+z[:-1]*z[1:]+z[1:]**2)/3)/end)
  return [rms(j) for j in (4,2,3)]
 V,Y,A=compare(b[0],u[0]);V0,Y0,A0=compare(0,0)
 return dict(distance_m=S,duration_s=T,diff_m=S-M,diff_s=T-H,distance_pct=100*(S/M-1),duration_pct=100*(T/H-1),speed_rmse=V,y_rmse_m=Y,yaw_rmse_deg=A,end_y_m=e[2],end_yaw_deg=e[3],end_dy_m=e[2]-w[2],end_dyaw_deg=e[3]-w[3],hook_m=e[1],hook_s=e[0],hook_distance_pct=100*(e[1]/w[1]-1),hook_time_pct=100*(e[0]/w[0]-1),hook_speed_rmse=V0,hook_y_rmse=Y0,hook_yaw_rmse=A0,overrun_s=max(0,e[0]-w[0]),early_m=b[1],early_s=b[0])
def write(name,rows):
 with (root/name).open('w',newline='',encoding='utf-8-sig') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
cases=['2114','2311','2411']
stages=['motion','old','replay','mass','inertia','state','matched','noPreload','halfStep','noB','span','guide','guideNoB','check']
def path(c,k):
 if k in ('old','motion'):return root/'inputs'/(c+('_old' if k=='old' else '')+'.csv')
 return root/'runs'/(c+'_'+k+'.csv')
if __name__=='__main__':
 rows=[]; bins=[]
 for c in cases:
  m=read(path(c,'motion'))
  for k in stages:
   if not path(c,k).exists():continue
   a=read(path(c,k));res=scores(a,m)
   rows.append(dict(code=c,stage=k,**res))
   if k in ['motion','matched','guide','noB','guideNoB']:
    for h,l in [(55,45),(45,30),(30,15),(15,1)]:
     b,e=gate(a,h),gate(a,l);s=e[1]-b[1]
     bins.append(dict(code=c,stage=k,high=h,low=l,dx=s,dt=e[0]-b[0],equiv_kN=1174.98004443*(h*h-l*l)/2/s/1000))
   print(c,k,*[round(res[n],4) for n in ['distance_m','duration_s','distance_pct','duration_pct','speed_rmse','end_dy_m','end_dyaw_deg','hook_distance_pct','overrun_s']])
 write('comparison.csv',rows);write('speed_bins.csv',bins)
