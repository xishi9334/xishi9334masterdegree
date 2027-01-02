from pathlib import Path # 解析文件目录。
import csv, math # 导入几何运算。
import numpy as np # 使用数组计算。
from scipy.integrate import solve_ivp # 导入自适应积分器。
from scipy.optimize import brentq # 用括区间法匹配停距。
def solve(J,K,C,R,M,dt): # 定义独立的左右对称工况求解器。
 def rhs(t,z): # 计算状态导数。
  x,v,s,w,F,G=z # 解包纵向运动、卷筒和张力滤波状态。
  l=math.hypot(x,5);c=x/l # 求斜索长度及纵向投影。
  T=max(0,K*(l-5-s)+C*(c*v-.1*w)) # 非负弹簧阻尼张力。
  q=min(1,t/R);u=M*q*q*(3-2*q) # 计算平滑前馈。
  rate=(F-G)/.008;gain=1+min(max(rate,0)/80000,1) # 按测得加载率增加反馈增益。
  B=min(675,max(0,u-gain*(.009*(F-u/.095)+.00026*rate))) # 计算单侧制动轴反馈命令并限幅。
  a=(.1*T-B/.95-.1*w)/J # 按力矩平衡求角加速度。
  return v,-2*T*c/1000,.1*w,max(0,a) if w<=0 else a,(T-F)/.006,(F-G)/.008 # 同时积分机体、卷筒和两级滤波。
 def stop(t,z):return z[1] # 用纵向速度零点定义停车。
 stop.terminal=True # 首次停车时终止。
 sol=solve_ivp(rhs,[0,4.4],[0,40,0,0,0,0],events=stop,max_step=dt,rtol=2e-8,atol=1e-10) # 从40米每秒开始积分。
 assert sol.status==1 # 检查是否已停车。
 t=sol.t;x,v,s,w,F,G=sol.y;l=np.hypot(x,5);c=x/l # 由轨迹重建几何量。
 T=np.maximum(0,K*(l-5-s)+C*(c*v-.1*w)) # 重建单侧张力。
 g=2*T*c/9810 # 两侧合力除以重力。
 return [x[-1],t[-1],max(T),max(g),max(g[t<=.1]),max(g[t<=.2]),max(T[t<=.1]),t[np.argmax(T)],t[np.argmax(g)]] # 返回停距、停车时间和峰值统计。
import pandas as pd # 从搜索表读取候选。
here=Path(__file__).resolve().parent # 独立定位计算目录。
df=pd.read_csv(here/'grid.csv') # 按原网格下标复现方案。
A=df.loc[[df.score.idxmin(),df['T'].idxmin(),df.g.idxmin(),df.T100.idxmin()]].copy() # 折中、张力、过载与初期张力优先。
cases=[[.15,40000,250,.4],*A[['J','K','C','R']].values.tolist(),[.075,28000,300,.4],[.15,40000,250,.30]] # 追加仅机械和仅缓升时间对照。
rows=[] # 储存高精度独立验算。
for j,p in enumerate(cases,1): # 逐组重新求解前馈。
 m=600.75 if j==1 else round(brentq(lambda M:solve(*p,M,.004)[0]-70.20,550,650,xtol=.0001),2) # 基准保持原值。
 rows.append([j,*p,m,*solve(*p,m,.0005)]) # 限制最大步长0.5毫秒。
r=pd.DataFrame(rows,columns='id J K C R M x t peakT peakG g100 g200 tension100 tT tG'.split()) # 记录国际单位。
r.to_csv(here/'check.csv',index=False);print(r.to_string()) # 保存独立结果。
r.iloc[:,:6].to_csv(here.parent/'02_模型与参数'/'matrix.csv',index=False) # 生成Simulink工况。
