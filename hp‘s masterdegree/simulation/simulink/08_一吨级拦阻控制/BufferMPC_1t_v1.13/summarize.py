from pathlib import Path
import numpy as np
import pandas as pd
import os,json
os.chdir(Path(__file__).resolve().parent)
groups=[p+str(v) for p in ['v','c','s'] for v in [40,50,60]]+['h50','h60']
A=[]
data={}
for g in groups:
    a=pd.read_csv(g+'.csv').copy()
    assert (a.mass==1000).all() and (a.v0==int(g[1:])).all()
    a['full']=a.policy!='free'
    A.append(a)
    if g.startswith('h'):continue
    E=pd.read_csv(g+'_zoom.csv')
    C=pd.read_csv(g+'_curves.csv')
    for _,r in a.iterrows():
        z=E[E.id==r.id].iloc[::2];c=C[C.id==r.id]
        assert abs(r.y_m-c.y_m.iloc[-1])<1e-6 and abs(c.vx_mps.iloc[0]-r.v0)<1e-6
        j=f'{r.offset_m:g}_{r.yaw0_deg:g}'
        sel=data.setdefault(j,{}).setdefault(str(int(r.v0)),{})
        err=[l for l,q in [('未停',r.crossed),('张力',r.forceOK),('距离',r.xOK),('滑移',r.slipOK)] if not q]
        assert not r.full or r.feasible==(not err)
        sel[r.policy]={'a':[r.hit100_N/1000,r.R10/1000,r.wave2_N/1000,r.R2/1000,r.maxInternal_N/1000,r.x_m,r.S,r.y_m,r.yaw_deg,r.t_s,0 if pd.isna(r.v80) else r.v80],
          'status':'、'.join(err) if err else '通过',
          'z':np.column_stack((z.t_s*1000,np.maximum(z.TL_N,z.TR_N)/1000,z.rise_Nps.fillna(0)/1000)).round(5).tolist(),
          'c':np.column_stack((c.x_m,c.vx_mps,c.y_m)).round(5).tolist() if r.full else []}
a=pd.concat(A,ignore_index=True)
assert len(a)==47
a.to_csv('results.csv',index=False,encoding='utf-8-sig')
d=a[a.group.str.startswith('v') & a.full]
summ=d.groupby(['v0','policy'])[['hit100_N','R10','wave2_N','R2','maxInternal_N','x_m','t_s','y_m','yaw_deg','v80','long_g','S','feasible']].mean()
summ.to_csv('means.csv',encoding='utf-8-sig')
cols=['v0','offset_m','yaw0_deg','policy','hit100_N','R10','R2','x_m','t_s','v80','long_g','S','y_m','yaw_deg','forceOK','xOK','slipOK','feasible']
out=a[a.full & ~a.group.str.startswith('h')][cols].sort_values(['v0','offset_m','yaw0_deg','policy']).copy()
out.columns='速度_mps 初始偏心_m 初始偏航_deg 方案 首峰_N 初段上升率_Nps 再加载上升率_Nps 行程_m 时间_s 80米处余速_mps 峰值纵向过载_g 累计滑移_m 末横偏_m 末偏航_deg 张力合格 距离合格 滑移合格 三项均合格'.split()
out.to_csv('工况对照.csv',encoding='utf-8-sig',index=False)
for v in [40,50,60]:
    o=summ.loc[(v,'old')];b=summ.loc[(v,'buffer')]
    print(v,((b/o-1)*100)[['hit100_N','R2','wave2_N','long_g']].round(3).to_dict())

    q=a[a.group=='v'+str(v)]
    assert np.allclose(q[q.policy=='buffer'].hit100_N,q[q.policy=='free'].hit100_N)
    if v>40:
        f=a[a.group=='h'+str(v)].iloc[0];r=q[q.policy=='buffer'].iloc[0]
        print('half step',[(k,round(abs(f[k]-r[k]),6)) for k in ['hit100_N','R10','x_m','y_m']])
print(a[a.group.str.startswith('s')][['v0','hit100_N','x_m','y_m','yaw_deg']])
print('max balance residual %',a.energyErr_pct.max())
Path('compare.html').write_text(Path('viewer.html').read_text(encoding='utf-8-sig').replace('DATAHERE',json.dumps(data,separators=(',',':'),allow_nan=False)),encoding='utf-8')
