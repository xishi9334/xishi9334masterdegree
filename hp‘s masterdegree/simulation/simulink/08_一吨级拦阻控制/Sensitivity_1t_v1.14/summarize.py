"""Rebuild the 1 t sensitivity tables and offline viewer. Requires numpy and pandas."""
from pathlib import Path
import pandas as pd
import numpy as np
import json, os
os.chdir(Path(__file__).resolve().parent)
def read(g):
    return pd.read_csv(g+'.csv')
def output(d,name):
    d.to_csv(name+'.csv',index=False,encoding='utf-8-sig')
groups=[s+str(i) for s in ['grid','check'] for i in range(1,5)]+['seeds']
a=pd.concat([read(g) for g in groups],ignore_index=True).copy()
a['Tlim_kN']=a.tLimit/1000
a['peak_kN_all']=a.maxInternal_N/1000
a['R2_kNs']=a.R2/1000
a['wave2_kN']=a.wave2_N/1000
a['ay']=a.y_m.abs()
a['apsi']=a.yaw_deg.abs()
a['safety']=a.apply(lambda r:'、'.join(k for k,b in [('未停',r.crossed),('张力',r.forceOK),('行程',r.xOK),('滑移',r.slipOK)] if not b) or '通过',axis=1)
assert (a.mass==1000).all() and (a.safety.eq('通过')==a.feasible).all()
assert (a.peakCmd_Nm<=a.Mlimit+1e-6).all() and (a.maxM<=a.Mlimit+.001).all()
g=a[a.group.str.startswith('grid')].sort_values(['v0','xLimit','Tlim_kN','Mlimit'])
core=g[g.Mlimit.isin([800,1200,1600])&(g.xLimit>=80)]
q=a[a.group.str.startswith('check')].copy()
assert len(g)==66 and len(core)==54 and len(q)==32
assert len(core.groupby(['v0','Mlimit','Tlim_kN','xLimit']))==54
output(a,'all_runs')
cols='v0 Mlimit Tlim_kN xLimit hit100_kN R10 wave2_kN R2_kNs peak_kN_all x_m t_s S y_m yaw_deg long_g lat_g near_pct maxM maxRPM maxP maxP05 maxE safety'.split()
cn=g[cols].copy()
cn.columns='速度_mps 单侧上限_Nm 张力上限_kN 行程上限_m 首峰_kN 初段变化率_Nps 再加载峰值_kN 再加载变化率_kNps 全段峰值_kN 行程_m 时间_s 带载滑移_m 末横移_m 末偏航_deg 峰值纵向_g 峰值横向_g 任侧指令达95%时间占比 单侧峰值力矩_Nm 峰值转速_rpm 单侧峰功率_kW 最高半秒均功率_kW 单侧最大能量_kJ 约束'.split()
output(cn,'主扫描')
fac=['Mlimit','Tlim_kN','xLimit']
outcomes=['hit100_kN','R10','wave2_kN','R2_kNs','x_m','ay','apsi','long_g','S','maxP','maxE']
effects=[];shares=[]
for v,d in core.groupby('v0'):
    for k in fac:
        for level,z in d.groupby(k):
            effects.append(dict(v=v,factor=k,level=level,n=len(z),passed=z.feasible.sum(),**z[outcomes].mean().to_dict()))
    for m in outcomes:
        u=d[m];total=((u-u.mean())**2).sum()
        if np.ptp(u.to_numpy())<1e-6:continue
        w={k:100*((d.groupby(k)[m].transform('mean')-u.mean())**2).sum()/total for k in fac}
        shares.append(dict(v=v,metric=m,**w,interaction=100-sum(w.values())))
output(pd.DataFrame(effects),'marginal_means')
output(pd.DataFrame(shares),'variance_shares')
checks=[];pairs=[];bins=[];points=[];runs={}
for group,b in q.groupby('group'):
    full=b[b.policy=='buffer'].reset_index(drop=True)
    replay=b[b.policy=='replay'].reset_index(drop=True)
    d=full.iloc[0]
    o=g[(g.v0==d.v0)&(g.Mlimit==d.Mlimit)&(g.tLimit==d.tLimit)&(g.xLimit==d.xLimit)].iloc[0]
    assert abs(o.y_m-d.y_m)<1e-5 and abs(o.x_m-d.x_m)<1e-5
    c=read(group+'_curves')
    zz=read(group+'_zoom')
    for i,r in full.iterrows():
        u=replay.iloc[i]
        assert (r.id+1==u.id and r.offset_m==u.offset_m and r.yaw0_deg==u.yaw0_deg)
        pairs.append([group,r.v0,r.Mlimit,r.offset_m,r.yaw0_deg,r.x_m,u.x_m,r.ay,u.ay,u.ay-r.ay,r.apsi,u.apsi,r.safety,u.safety])
        z=c[c.id==r.id];h=zz[zz.id==r.id].iloc[::3]
        assert abs(z.y_m.iloc[-1]-r.y_m)<.0001
        runs[group+str(i)]=dict(tr=np.column_stack((z.t_s,z.x_m,z.y_m,z.psi_deg,z.ML_Nm,z.MR_Nm,z.omegaL*z.ML_Nm/1000,z.omegaR*z.MR_Nm/1000,z.vx_mps)).round(4).tolist(),
          h=np.column_stack((h.t_s*1000,np.maximum(h.TL_N,h.TR_N)/1000)).round(5).tolist(),a=[r.hit100_kN,r.R2_kNs,r.x_m,r.ay,u.ay,r.apsi,r.maxP,r.maxE,r.maxRPM,r.S],ok=r.safety)
        for side in 'LR':
            om=z['omega'+side];M=z['M'+side+'_Nm']
            points.append(pd.DataFrame(dict(case=group,side=side,id=r.id,t=z.t_s,rpm=om*30/np.pi,torque=M,power=M*om/1000)))
    checks.append(dict(case=group,v=d.v0,M=d.Mlimit,T=d.Tlim_kN,D=d.xLimit,passed=full.feasible.sum(),replayPass=replay.feasible.sum(),
      first=full.hit100_kN.max(),peak=full.peak_kN_all.max(),second=full.wave2_kN.mean(),rate=full.R2_kNs.mean(),rateMax=full.R2_kNs.max(),
      distance=full.x_m.mean(),longest=full.x_m.max(),long_g=full.long_g.max(),slip=full.S.max(),near=full.near_pct.mean(),
      y=full.ay.mean(),y0=replay.ay.mean(),gain=100*(1-full.ay.mean()/replay.ay.mean()),yaw=full.apsi.mean(),yaw0=replay.apsi.mean(),
      torque=full.maxM.max(),rpm=full.maxRPM.max(),kW=full.maxP.max(),kW05=full.maxP05.max(),E=full.maxE.max(),slew=full.maxSlew.max(),t=full.t_s.max()))
pairs=pd.DataFrame(pairs,columns='方案 速度 力矩 偏心 偏航 差动行程 回放行程 差动末横偏 回放末横偏 减少量 差动末偏航 回放末偏航 差动约束 回放约束'.split())
output(pairs,'差动回放')
checks=pd.DataFrame(checks);output(checks,'candidates')
p=pd.concat(points,ignore_index=True)
p['rpm_bin']=np.floor(p.rpm.clip(lower=0)/500)*500
for (k,rpm),z in p.groupby(['case','rpm_bin']):
    t=z.loc[z.power.idxmax()]
    bins.append([k,rpm,rpm+500,z.torque.max(),t.power,t.rpm,t.torque])
output(pd.DataFrame(bins,columns='方案 起始转速rpm 终止转速rpm 峰值转矩Nm 峰值功率kW 峰功率时转速rpm 峰功率时转矩Nm'.split()),'转速分段')
# Force, power and speed are synchronous. The interval is an 8 ms sample for duty cycle inputs.
assert len(a)==103 and a.crossed.sum()==103
for g0 in ['check1','check2','check3','check4']:
    ds=read(g0+'_curves')
    exports=[]
    for ix in [1,3,5,7]:
        z=ds[ds.id==ix]
        for side in 'LR':
            om=z['omega'+side];mt=z['M'+side+'_Nm']
            exports.append(pd.DataFrame(dict(id=ix,side=side,t_s=z.t_s,cmd_Nm=z['cmd'+side+'_Nm'],M_Nm=mt,rpm=om*30/np.pi,kW=mt*om/1000)))
    output(pd.concat(exports,ignore_index=True),g0+'_load')
print(checks.round(3).to_string(index=False))
print(pd.DataFrame(shares).query("metric in ['x_m','R2_kNs','ay','long_g','apsi']").round(1).to_string(index=False))
print('max error %',a.energyErr_pct.max(),'full stops',a.crossed.sum(),'target',a.target.sum())
if Path('viewer.html').is_file():
    doc=Path('viewer.html').read_text(encoding='utf-8-sig')
    data={'g':g[cols].round(5).to_dict('records'),'r':runs}
    Path('compare.html').write_text(doc.replace('DATAHERE',json.dumps(data,separators=(',',':'),ensure_ascii=False,allow_nan=False)),encoding='utf-8')
