"""Python 3 + pandas. Run in this directory after MATLAB run_slip and run_guard."""
import pandas as pd, json
from pathlib import Path
A=pd.read_csv('main.csv');B=pd.read_csv('guard.csv');T=pd.read_csv('transfer.csv')
assert len(A)==176 and len(B)==80 and len(T)==22
A['series']=A.active.map({0:'off',1:'on'})
B['series']='guard'
D=pd.concat([A,B],ignore_index=True)
D['absY']=D.y_m.abs()
D['absYaw']=D.yaw_deg.abs()
D['passTrial']=((D.absY<=.1)&(D.absYaw<=1)&(D.crossed==1)).astype(int)
idx=['muHook','offset_m','yaw0_deg']
X=D.set_index(idx+['series']).unstack('series')
for st in ('on','guard'):
    X['gain_m',st]=X['absY','off']-X['absY',st]
    X['gain_pct',st]=100*X['gain_m',st]/X['absY','off']
C=X[['absY','absYaw','x_m','slipPath_m','gain_m','gain_pct','lat_g','peakAbsY_m','passTrial','slack_s','payoutMax_m','speedMax_mps']].copy()
C.columns=['_'.join(c) for c in C.columns]
C.reset_index().to_csv('pairs.csv',index=False,float_format='%.9g')
G=D.groupby(['muHook','series']).agg(n=('id','count'),stop=('crossed','sum'),meanAbsY_m=('absY','mean'),maxAbsY_m=('absY','max'),meanPeakY_m=('peakAbsY_m','mean'),maxPeakY_m=('peakAbsY_m','max'),meanAbsYaw_deg=('absYaw','mean'),maxAbsYaw_deg=('absYaw','max'),peakLat_g=('lat_g','max'),peakYaw_deg=('peakYaw_deg','max'),meanX_m=('x_m','mean'),maxX_m=('x_m','max'),meanSlip_m=('slipPath_m','mean'),maxSlip_m=('slipPath_m','max'),nTrial=('passTrial','sum'),maxHit100_kN=('hit100_kN','max'),maxT_kN=('peak_kN','max'),maxSpeed_mps=('speedMax_mps','max'),maxPayout_m=('payoutMax_m','max'),slackCases=('slack_s',lambda v:(v>0).sum())).reset_index()
G.to_csv('means.csv',index=False,float_format='%.9g')
keep=['offset_m','yaw0_deg','muHook','series','id','y_m','yaw_deg','peakAbsY_m','x_m','t_s','slipPath_m','slack_s','maxDiff_N','lat_g','payoutMax_m','peak_kN','speedMax_mps','vy_mps','yawRate_dps','crossed']
R=D[keep].to_dict('records')
for group in ['main','guard']:
    tab=pd.read_csv(group+'_curves.csv')
    curves={}
    for i,v in tab.groupby('id'):
        w=pd.DataFrame(dict(t=v.t_s,y=v.y_m,psi=v.psi_deg,D=v.TL_N-v.TR_N,slip=v.slip_m,M=v.ML_Nm-v.MR_Nm,cap=v.cap_N))
        curves[i]=w.round(5).values.tolist()
    for r in R:
        if (r['series']=='guard')==(group=='guard'):r['curve']=curves[r['id']]
page=Path('page.html').read_text(encoding='utf-8-sig')
Path('compare.html').write_text(page.replace('__DATA__',json.dumps([R,T.to_dict('records')],separators=(',',':'),allow_nan=False)),encoding='utf-8')
print(len(R),'cases')

