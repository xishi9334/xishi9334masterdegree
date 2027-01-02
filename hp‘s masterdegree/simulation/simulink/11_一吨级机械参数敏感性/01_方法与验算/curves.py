from pathlib import Path
import pandas as pd,matplotlib.pyplot as plt
folder=Path(__file__).resolve().parent
root=next(folder.glob('11_*')) if list(folder.glob('11_*')) else folder.parent
res=root/'03_结果与对照'
plt.rcParams.update({'font.family':'Microsoft YaHei','axes.unicode_minus':False,'font.size':10})
fig,axs=plt.subplots(3,3,figsize=(15,10),layout='constrained')
for col,(title,ids,vals) in enumerate([('单侧卷筒惯量 / kg·m²',[2,1,5],[.075,.15,.225]),('单侧索刚度 / (kN/m)',[6,1,9],[20,40,60]),('单侧索阻尼 / (N·s/m)',[10,1,13],[125,250,375])]):
 for j in range(3):
  ax=axs[j,col]
  for i,val,c in zip(ids,vals,['#1773b1','#07836d','#c34f2f']):
   d=pd.read_csv(res/f'case{i}.csv')
   Y=d.TL/1000 if j<2 else d.g
   ax.plot(d.t,Y,label=str(val),color=c,lw=1.8)
   k=Y.idxmax()
   if j>0:ax.scatter(d.t[k],Y[k],color=c,zorder=3,s=24)
  ax.grid(alpha=.19);ax.set_xlim(0,[.1,.55,1.1][j]);ax.set_ylim(0,[11.2,11.2,1.46][j])
  if j==0:ax.set_title(title,fontsize=13);ax.legend(ncol=3,frameon=False,loc='upper left')
  if col==0:ax.set_ylabel(['前100 ms · 单侧张力 / kN','前550 ms · 单侧张力 / kN','纵向制动过载 / g'][j])
  if j>0:ax.axvline(.4,ls='--',lw=.9,color='#7c929e')
  if j==2:ax.set_xlabel('挂索后时间 / s')
fig.suptitle('第 11 阶段　|　低值、基准、高值对照　·　圆点为全程峰值，虚线为 0.40 s',fontsize=15)
fig.savefig(res/'挂索冲击时序.png',dpi=155)
