from pathlib import Path
import numpy as np,pandas as pd,matplotlib.pyplot as plt
from tune import run
folder=Path(__file__).resolve().parent
res=next(folder.glob('10*/03*')) if list(folder.glob('10*/03*')) else folder.parent/'03_结果与对照'
metrics=[];datas=[]
for i in range(1,9):
 d=pd.read_csv(res/f'case{i}.csv');datas.append(d)
 stop=d.t.iloc[-1];pt=d.loc[d.TL.idxmax()];gp=d.loc[d.g.idxmax()]
 start=d[d.t<=.1];early=d[d.t<=.2];late=d[d.t>.2]
 assert abs(d.TL-d.TR).max()<.001 and abs(d.ML-d.MR).max()<1e-5
 assert abs(d.x.iloc[-1]-70.2)<.01
 work=np.trapz(d.decel*d.vx,d.t)
 assert abs(work-800)<.05
 if i in [4,6,7,8]:
  tr,m=(.4,600.75) if i in [4,7] else (.25,578.82)
  ref=run(m,(tr,.009,.00026,.008,0),.0002)
  test=[d.x.iloc[-1],stop,pt.TL,gp.g]
  err=max(abs(np.array(test)/ref[:4]-1))
  print('cross-check',i,err,'first positive',d.t[d.ML>.01].min(),'slope',ref[7])
  assert err<.0001
 h=.005
 t0=np.arange(0,.09501,.0001)
 def slope(y,x):return (np.interp(x+h,d.t,y)-np.interp(x,d.t,y))/h
 rise=max(slope(d.TL,t0))/1000
 slew=max(abs(slope(d.ML,np.arange(0,.6,.0001))))
 metrics.append([i,d.ML.max(),d.x.iloc[-1],stop,gp.g,gp.t,pt.TL/1000,d.TR.max()/1000,pt.t,start.g.max(),early.g.max(),start.TL.max()/1000,late.TL.max()/1000,d.TL.iloc[-1]/1000,abs(d.TL-d.TR).max(),work,rise,slew])
df=pd.DataFrame(metrics,columns='编号 实际峰值力矩Nm 距离m 时间s 过载峰g 过载峰时刻s 左峰kN 右峰kN 张力峰时刻s 前100ms峰g 前200ms峰g 前100ms张力峰kN 200ms后峰kN 停前单侧kN 左右最大差N 动能减少kJ 前100ms最大5ms张力增长率kN每秒 最大5ms力矩变化率Nm每秒'.split())
print(df.round(6).to_string(index=False))
df.to_csv(res/'八次仿真指标.csv',index=False,encoding='utf-8-sig',float_format='%.9f')
plt.rcParams.update({'font.family':'Microsoft YaHei','axes.unicode_minus':False,'font.size':11})
fig,axes=plt.subplots(2,2,figsize=(13,8),layout='constrained')
colors=['#49596c','#cf6016','#07887e','#8037af']
for ax,(key,lim,label) in zip(axes.flat,[('ML',.45,'单侧实际制动轴力矩 / N·m'),('TL',.22,'单侧张力（左右重合）/ kN'),('g',.6,'挂索初期纵向制动过载 / g'),('g',3.6,'全程纵向制动过载 / g')]):
 for n,(d,c,l) in enumerate(zip(datas[:4],colors,['恒力矩','线性缓升','S 形缓升','张力反馈'])):
  y=d[key]/(1000 if key=='TL' else 1)
  ax.plot(d.t,y,c=c,lw=2,label=l)
  if key!='ML' and ((key=='TL') or lim>1):
   k=y.idxmax();ax.scatter(d.t[k],y[k],color=c,zorder=4)
 ax.set_xlim(0,lim);ax.grid(alpha=.18);ax.set_ylim(bottom=0);ax.set_xlabel('挂索后时间 / s');ax.set_title(label,loc='left')
axes[0,0].legend(loc='lower right');fig.suptitle('1 t · 40 m/s   |   70.2 m 等距离对比（前馈缓升 0.40 s）',fontsize=16)
fig.savefig(res/'张力反馈与挂索冲击.png',dpi=150)

