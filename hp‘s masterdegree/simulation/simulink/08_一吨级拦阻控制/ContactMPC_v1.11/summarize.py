from pathlib import Path
import os, json
import pandas as pd
import numpy as np
os.chdir(Path(__file__).resolve().parent)
G='main search refine bounds scale verify edge symmetric equalrate matched_main matched_best check boundary'.split()
records={}
T=[]
for g in G:
    a=pd.read_csv(g+'.csv').copy()
    c=pd.read_csv(g+'_curves.csv')
    assert len(a)==c.id.nunique()
    a['key']=g+'-'+a.id.astype(str)
    a['S']=a[['slipState','slipPath_m']].max(axis=1)
    for i,r in a.iterrows():
        z=c[c.id==r.id]
        assert (z.t_s.diff().dropna()>0).all()
        a.loc[i,'t05']=z.loc[z.vx_mps<=.50 if r.mass==20 else z.vx_mps<=2,'t_s'].min()
        assert abs(z.y_m.iloc[-1]-r.y_m)<1e-6
        test=(r.crossed and r.S<=r.slipLimit and r.x_m<=r.xLimit and r.maxInternal_N<=r.tLimit)
        assert int(test)==r.feasible
        why='、'.join(t for t,b in zip(['未停','滑移','张力','距离'],[r.crossed,r.slipOK,r.tensionOK,r.distanceOK]) if not b)
        records[r.key]=dict(a=[r.y_m,r.peakAbsY_m,r.yaw_deg,r.x_m,r.t_s,r.S,r.maxInternal_N,r.lat_g],
            msg=why or ('通过且回中' if r.target else '通过'),ok=int(test),
            c=np.column_stack((z.t_s,z.y_m,z.psi_deg,z.vx_mps,z.cmdL_Nm-z.cmdR_Nm,np.maximum(z.TL_N,z.TR_N),z.slip_m)).round(6).tolist())
    T.append(a)
a=pd.concat(T,ignore_index=True)
a[a.group.isin(['edge','boundary'])].sort_values(['yaw0_deg','offset_m'])[['offset_m','yaw0_deg','y_m','yaw_deg','peakAbsY_m','S','maxInternal_N','x_m','t_s','feasible','target']].to_csv('boundary_grid.csv',index=False,encoding='utf-8-sig')
a.to_csv('all_results.csv',index=False,encoding='utf-8-sig')
print(len(a),'rows; not stopped',a[a.crossed==0].key.tolist(),'max energy error',a.energyErr_pct.max())
v=[[] for i in range(6)]
short=[]
for i,(e,p) in enumerate([(.375,6),(.375,4),(.25,6),(.25,4)]):
    b=a[(a.offset_m==e)&(a.yaw0_deg==p)]
    def get(g,policy='coupled'):
        return b[(b.group==g)&(b.policy==policy)].iloc[0]
    q=b[b.group.isin(['main','search','refine'])&(b.policy=='coupled')].copy()
    q['err']=abs(q.y_m)
    q=q.sort_values(['feasible','err'],ascending=[False,True])
    opt=q.iloc[0]
    assert opt.feasible and len(q)==6
    off,on,guard,base=[get('main',x) for x in ['off','on','guard','coupled']]
    sym=get('symmetric','symmetric')
    mf=get('matched_best','mean')
    assert abs(mf.srcY-opt.y_m)<1e-7
    yaw=q[q.seed==831].iloc[0]
    v[0].append([(off.key,'旧版关闭差动'),(on.key,'旧版直接差动'),(guard.key,'旧版摩擦保护'),(base.key,'耦合默认'),(opt.key,'位置择优'),(yaw.key,'偏航优先')])
    v[1].append([(r.key,'编号 %d · w=%g'%(r.seed,r.yawWeight)) for _,r in q.iterrows()])
    v[2].append([(sym.key,'等力矩独立优化'),(mf.key,'平均转矩回放'),(opt.key,'位置择优'),(base.key,'耦合默认')])
    v[3].append([(base.key,'基准 (0.10 / 50 / 20)')]+[(r.key,'(%g / %g / %g)'%(r.slipLimit,r.tLimit,r.xLimit)) for _,r in b[b.group=='bounds'].iterrows()])
    short.append(dict(e=e,psi=p,off=off.y_m,on=on.y_m,guard=guard.y_m,base=base.y_m,
        sym=sym.y_m,mean=mf.y_m,meanOK=mf.feasible,seed=opt.seed,y=opt.y_m,psiEnd=opt.yaw_deg,
        deltaGuard=guard.y_m-opt.y_m,pctGuard=100*(1-opt.y_m/guard.y_m),pctOff=100*(1-opt.y_m/off.y_m),pctSym=100*(1-opt.y_m/sym.y_m),
        peak=opt.peakAbsY_m,S=opt.S,T=opt.maxInternal_N,x=opt.x_m,t=opt.t_s,t05=opt.t05,g=opt.lat_g,yawPriorityY=yaw.y_m,yawPriorityPsi=yaw.yaw_deg))
v[4]=[[('scale-3','1.5 m +6° 旧保护'),('scale-4','1.5 m +6° 默认'),('check-3','1.5 m +6° 择优'),('scale-7','1 m +4° 旧保护'),('scale-8','1 m +4° 默认'),('check-4','1 m +4° 择优')]]
v[5]=[[('edge-'+str(i*4),'0.15 m +%d°'%(i*2)) for i in range(1,4)]]
pd.DataFrame(short).to_csv('summary.csv',encoding='utf-8-sig',index=False)
data=json.dumps({'records':records,'views':v},allow_nan=False,ensure_ascii=False,separators=(',',':'))
Path('compare.html').write_text(Path('viewer.html').read_text(encoding='utf-8-sig').replace('DATAHERE',data),encoding='utf-8')
print(pd.DataFrame(short).round(4).to_string(index=False))
