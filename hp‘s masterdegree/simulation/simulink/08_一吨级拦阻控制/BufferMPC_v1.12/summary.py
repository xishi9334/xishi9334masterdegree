from pathlib import Path
import os,json
import numpy as np
import pandas as pd
os.chdir(Path(__file__).resolve().parent)
folder=Path('../ContactMPC_v1.11')
G='base new trade replay ablation scale verify'.split()
A=[];data={}
for g in G:
    a=pd.read_csv(g+'.csv').copy()
    a['case']=g+'-'+a.id.astype(str)
    a['full_run']=a.policy!='free'
    a['absYaw']=a.yaw_deg.abs()
    a['absY']=a.y_m.abs()
    A.append(a)
    if g=='verify':continue
    zoom=pd.read_csv(g+'_zoom.csv')
    curve=pd.read_csv(g+'_curves.csv')
    for i,r in a.iterrows():
        z=zoom.loc[zoom.id==r.id].iloc[::2]
        c=curve[curve.id==r.id]
        assert len(c)>0 and abs(c.y_m.iloc[-1]-r.y_m)<1e-6
        ix=np.unique(np.r_[np.arange(0,len(c),2),len(c)-1])
        c=c.iloc[ix]
        key=r.policy+'_'+str(r.offset_m)+'_'+str(int(r.yaw0_deg))
        assert key not in data
        data[key]=dict(a=[float(r[k]) for k in ['hit100_N','R10','wave2_N','R2','maxInternal_N','x_m','y_m','yaw_deg','S']],ok=int(r.feasible),
            early=np.column_stack((z.t_s*1000,np.maximum(z.TL_N,z.TR_N),z.rise_Nps.fillna(0),z.cmdL_Nm,z.cmdR_Nm)).round(5).tolist(),
            whole=np.column_stack((c.t_s,c.y_m,c.psi_deg,c.vx_mps,c.cmdL_Nm-c.cmdR_Nm)).round(5).tolist())
a=pd.concat(A,ignore_index=True)
assert len(a)==49
a.to_csv('results.csv',index=False,encoding='utf-8-sig')
d=a[~a.group.isin(['verify','scale'])].copy()
assert (d.groupby('policy').size()==4).all()
M=d[d.full_run].groupby('policy')[['hit100_N','R1','R5','R10','wave2_N','R2','Rrms','Rall','impulse100_Ns','maxInternal_N','x_m','absY','absYaw','S','t_s','lat_g','feasible']].mean()
M.to_csv('means.csv',encoding='utf-8-sig')
m=M.loc['buffer'];n=M.loc['old']
print('percent',((m/n-1)*100).round(3).to_dict())
v=a[a.group=='verify'].set_index('policy')
q=d[(d.offset_m==.375)&(d.yaw0_deg==6)].set_index('policy').loc[v.index]
print('step differences',(v-q if False else (v[['hit100_N','R10','R2','y_m']]-q[['hit100_N','R10','R2','y_m']])).abs().max().to_dict())
print('unmet',a[a.full_run & (a.feasible==0)].case.tolist())
assert np.allclose(d[d.policy=='free'].hit100_N,d[d.policy=='buffer'].hit100_N)
if (folder/'all_results.csv').exists():
    b=pd.read_csv(folder/'all_results.csv')
    f=d[d.policy.isin(['old','oldpos','guard'])].copy()
    for i,r in f.iterrows():
        y=b[(b.offset_m==r.offset_m)&(b.yaw0_deg==r.yaw0_deg)&(b.group.isin(['main','search','refine']))]
        y=y[y.policy=='guard'] if r.policy=='guard' else y[(y.policy=='coupled')&(y.seed==r.seed-1000000)]
        assert len(y)==1
        for k in ['hit100_N','x_m','y_m','yaw_deg','maxInternal_N']:assert abs(r[k]-y.iloc[0][k])<1e-6
    print('12 previous cases checked')
Path('compare.html').write_text(Path('viewer.html').read_text(encoding='utf-8-sig').replace('DATAHERE',json.dumps(data,separators=(',',':'),allow_nan=False)),encoding='utf-8')
