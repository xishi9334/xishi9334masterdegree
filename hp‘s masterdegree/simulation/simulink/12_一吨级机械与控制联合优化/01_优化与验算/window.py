import numpy as np, pandas as pd # 采用批量数组积分，保存完整搜索表。
from itertools import product # 生成含边界的全组合。
J,K,C,R=np.array(list(product([.075,.085,.095,.105,.12],np.arange(25000,40001,3000),np.arange(300,401,25),np.arange(250,501,25)/1000))).T # 单侧机械参数与缓升时间。
def run(M): # 在固定平台下计算各组合响应。
 z=np.zeros((6,len(J)));z[1]=40 # 位移、速度、放索量、角速度和两级张力滤波值。
 def rhs(t,z): # 与双侧对称工况等效的状态方程。
  x,v,s,w,F,G=z;l=np.sqrt(x*x+25);c=x/l # 绳长和纵向投影。
  T=np.maximum(0,K*(l-5-s)+C*(c*v-.1*w)) # 松索不承压。
  q=np.minimum(1,t/R);u=M*q*q*(3-2*q) # 平滑前馈。
  rate=(F-G)/.008;gain=1+np.clip(rate/80000,0,1) # 按加载率调节反馈强度。
  B=np.clip(u-gain*(.009*(F-u/.095)+.00026*rate),0,675) # 每侧制动轴限幅。
  a=(.1*T-B/.95-.1*w)/J # 卷筒角加速度。
  return np.array([v,-2*T*c/1000,.1*w,np.where(w<=0,np.maximum(0,a),a),(T-F)/.006,rate]),T # 状态导数与张力。
 early=[];g0=tp=gp=0;d=0 # 存储初期波形及峰值。
 for i in range(4100): # 前0.5秒步长0.5ms，此后1ms。
  h=.0005 if i<1000 else .001;t=i*h if i<1000 else i*h-.5 # 物理时间。
  f,T=rhs(t,z);g=-f[1]/9.81 # 过载取正。
  if i<=200:early.append(T)
  if i<=400:g0=np.maximum(g0,g) # 前100毫秒。
  tp=np.maximum(tp,T);gp=np.maximum(gp,g) # 全程最大值。
  y=z+h*rhs(t+h/2,z+h*f/2)[0];y[3]=np.maximum(y[3],0) # 中点法推进并约束角速度。
  d=np.where((z[1]>0)&(y[1]<=0),z[0]+h*z[1]**2/(2*np.maximum(z[1]-y[1],1e-10)),d) # 首次停车插值。
  z=y # 更新状态。
 assert np.all(d>0) # 确保全部停车。
 e=np.array(early)/1000 # 单位转为千牛。
 return d,e.max(0),g0,((e[10:]-e[:-10])/.005).max(0),tp/1000,gp # 前期和全程五项目标。
M=600.75+150*(R-.4) # 由历史工况估算初值。
for i in range(3): # 依据停距误差修正前馈平台。
 d,*a=run(M);print(i,d.min(),d.max(),flush=True) # 输出停距区间。
 if i<2:M=M+(d-70.2)*9.8 # 初始灵敏度约为负0.102米每牛米。
assert np.max(abs(d-70.2))<.05 # 所有候选均满足停距约束。
A=np.array(a).T # 所有指标按越低越好。
p=np.array([not np.any(np.all(A<=r,1)&np.any(A<r,1)) for r in A]) # 排除至少一项更差且其余不优的方案。
cost=((A-A.min(0))/np.ptp(A,axis=0))**2 # 按本次搜索跨度归一化。
score=np.sqrt(cost@np.array([1/9,1/9,1/9,1/3,1/3])) # 初期三指标合计占三分之一，张力和过载各占三分之一。
df=pd.DataFrame(np.array([J,K,C,R,M,d,*a,score]).T,columns='J K C R M x T100 g200 slope T g score'.split());df['pareto']=p # 保留所有筛选依据。
df.to_csv('window.csv',index=False);print(p.sum(),df.nsmallest(5,'score').to_string(),df.loc[df[['T100','g200','slope','T','g']].idxmin()].to_string()) # 导出可复算的结果。

