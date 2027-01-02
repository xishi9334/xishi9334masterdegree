from pathlib import Path
import numpy as np,pandas as pd,matplotlib.pyplot as plt
folder=Path(__file__).resolve().parent
res=next(folder.glob('09*/03*')) if list(folder.glob('09*/03*')) else folder.parent/'03_结果与对照'
scan=pd.read_csv(folder/'scan.csv')
metrics=[];datas=[]
for i in range(1,9):
 d=pd.read_csv(res/f'case{i}.csv');datas.append(d)
 x=d.x.iloc[-1];stop=d.t.iloc[-1];gt=d.loc[d.g.idxmax()];pt=d.loc[d.TL.idxmax()]
 start=d[d.t<=.1];early=d[d.t<=.2];late=d[d.t>.2]
 ref=scan.iloc[[0,11,12,7,8,0,11,12][i-1]]
 assert abs(d.ML.max()-ref.plateau_Nm)<1e-4
 assert abs(d.TL-d.TR).max()<.001 and abs(d.ML-d.MR).max()<1e-5
 err=max(abs(np.array([x,stop,pt.TL,gt.g])/np.array([ref.x_m,ref.t_s,ref.peakT_N,ref.peakG])-1))
 assert err<.001,err
 metrics.append([i,d.ML.max(),x,stop,gt.g,gt.t,pt.TL/1000,d.TR.max()/1000,pt.t,start.g.max(),early.g.max(),start.TL.max()/1000,late.TL.max()/1000,d.TL.iloc[-1]/1000,abs(d.TL-d.TR).max(),np.trapz(d.decel*d.vx,d.t),err*100])
df=pd.DataFrame(metrics,columns='编号 每侧平台Nm 距离m 时间s 过载峰g 过载峰时刻s 左峰kN 右峰kN 张力峰时刻s 前100ms峰g 前200ms峰g 前100ms张力峰kN 200ms后峰kN 停前单侧kN 左右最大差N 动能减少kJ 独立解最大偏差百分比'.split())
print(df.round(6).to_string(index=False))
df.to_csv(res/'八次仿真指标.csv',index=False,encoding='utf-8-sig',float_format='%.9f')
plt.rcParams.update({'font.family':'Microsoft YaHei','axes.unicode_minus':False,'font.size':11})
fig,axes=plt.subplots(2,2,figsize=(13,7.8),layout='constrained')
colors=['#394b65','#ca5926','#007c75']
for ax,(key,lim,label) in zip(axes.flat,[('ML',.6,'单侧制动轴力矩 / N·m'),('TL',.6,'左右张力（重合）/ kN'),('g',.6,'挂索初期纵向过载 / g'),('g',3.6,'全程纵向过载 / g')]):
 for n,(d,c,l) in enumerate(zip(datas[:3],colors,['恒力矩','线性缓升','S 形缓升'])):
  y=d[key]/(1000 if key=='TL' else 1)
  ax.plot(d.t,y,c=c,lw=2,label=l)
  if key!='ML' and lim<1:
   k=y.idxmax();ax.scatter(d.t[k],y[k],color=c,zorder=4)
 ax.axvline(.4,ls='--',color='#8399a3',lw=1)
 ax.set_xlim(0,lim);ax.grid(alpha=.18);ax.set_ylim(bottom=0);ax.set_xlabel('挂索后时间 / s');ax.set_title(label,loc='left')
axes[0,0].legend(loc='lower right');fig.suptitle('1 t · 40 m/s   |   同距离下的挂索冲击与全程载荷（虚线为 0.40 s）',fontsize=16)
fig.savefig(res/'冲击与全程峰值.png',dpi=150)

