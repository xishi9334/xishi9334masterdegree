"""Run with Python 3 and pandas in the delivery directory after running run_swing."""
import pandas as pd, json
from pathlib import Path
ref=Path('../Friction_v1.9')
if (ref/'main.csv').exists():
    old=[];curves=[]
    for group in ('main','guard'):
        a=pd.read_csv(ref/(group+'.csv'))
        a=a[a.muHook==.15].copy()
        a['policy']=a.active.map({0:'off',1:'on'}) if group=='main' else 'guard'
        c=pd.read_csv(ref/(group+'_curves.csv'))
        c=c[c.id.isin(a.id)].copy()
        if group=='guard':a.id+=200;c.id+=200
        old.append(a);curves.append(c)
    a=pd.concat(old,ignore_index=True)
    a['kind']='v1.9';a['hookMax_deg']=0;a['hit100_N']=a.hit100_kN*1000;a['peak_N']=a.peak_kN*1000
    a.to_csv('source19.csv',index=False)
    pd.concat(curves,ignore_index=True).to_csv('curves19.csv',index=False)
a=pd.read_csv('source19.csv')
m=pd.read_csv('main.csv')
assert len(m)==48 and len(a)==24
fields=['offset_m','yaw0_deg','policy','kind','id','t_s','x_m','y_m','yaw_deg','peakAbsY_m','peakYaw_deg','hookMax_deg','lat_g','hit100_N','peak_N','slipPath_m','payoutMax_m','slack_s','vy_mps','yawRate_dps','crossed']
d=pd.concat([a[fields],m[m.kind=='full'][fields]],ignore_index=True)
d['absY']=d.y_m.abs();d['absPsi']=d.yaw_deg.abs()
d['passTrial']=(d.absY<=.1)&(d.absPsi<=1)&(d.crossed==1)
d['improve_m']=d.groupby(['kind','offset_m','yaw0_deg']).absY.transform('first')-d.absY
d['improve_pct']=100*d.improve_m/(d.absY+d.improve_m)
d.to_csv('compare.csv',index=False,float_format='%.9g')
g=d.groupby(['kind','policy']).agg(n=('id','size'),absY=('absY','mean'),maxY=('absY','max'),meanPeakY=('peakAbsY_m','mean'),absYaw=('absPsi','mean'),meanX=('x_m','mean'),latPeak=('lat_g','max'),meanLat=('lat_g','mean'),meanHit=('hit100_N','mean'),maxT=('peak_N','max'),meanSlip=('slipPath_m','mean'),maxSlip=('slipPath_m','max'),maxHook=('hookMax_deg','max'),passN=('passTrial','sum'),betterN=('improve_m',lambda x:sum(x>0)))
print(g.round(4).to_string())
g.to_csv('means.csv',float_format='%.9g')
r=a.merge(m[m.kind=='old'],on=['offset_m','yaw0_deg','policy'],suffixes=('_archive','_rerun'))
for k in ['y_m','yaw_deg','x_m','peak_N','slipPath_m']:r['error_'+k]=r[k+'_rerun']-r[k+'_archive']
r.filter(regex='^error_|^offset_m$|^yaw0_deg$|^policy$').to_csv('regression.csv',index=False)
print(r.filter(regex='^error_').abs().max())
R=d.to_dict('records')
for group,path in [('v1.9','curves19.csv'),('full','curves.csv')]:
    tab=pd.read_csv(path);tr={}
    for i,c in tab.groupby('id'):
        if group=='v1.9':
            c=c.copy();c['beta_deg']=0;c['mu']=.15;c['drumL_N']=c.TL_N;c['drumR_N']=c.TR_N
        tr[i]=c[['t_s','y_m','psi_deg','beta_deg','TL_N','TR_N','slip_m','mu','drumL_N','drumR_N']].round(6).values.tolist()
    for row in R:
        if row['kind']==group:row['curve']=tr[row['id']]
p=Path('page.html')
if p.exists():
    Path('compare.html').write_text(p.read_text(encoding='utf-8-sig').replace('__DATA__',json.dumps(R,separators=(',',':'),allow_nan=False)),encoding='utf-8')

