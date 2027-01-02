from pathlib import Path
import numpy as np, pandas as pd,json
here=Path(__file__).resolve().parent
root=next(here.glob('11_*')) if list(here.glob('11_*')) else here.parent
res=root/'03_结果与对照'
a=pd.read_csv(root/'02_模型与参数/matrix.csv')
o=pd.read_csv(here/'independent.csv')
D={};metrics=[]
for i,m in enumerate([*range(1,14),5,9,10],1):
 p=a.iloc[m-1];path=res/f'case{i}.csv'
 if not path.exists():break
 d=pd.read_csv(path);t=d.t.to_numpy();T=d.TL.to_numpy()/1000;g=d.g.to_numpy()
 u=t<=.1;idx=np.argmax(T);ig=np.argmax(g);dt=np.arange(0,.09501,.0001)
 ts,ix=np.unique(t,return_index=True)
 slope=max((np.interp(dt+.005,ts,T[ix])-np.interp(dt,ts,T[ix]))/.005)
 R=d.TR/1000
 vals=[d.x.iloc[-1],t[-1],max(T[u]),max(g[u]),slope,max(T),max(R),t[idx]*1000,max(g)]
 vec=[*vals,t[ig],max(T[~u]),max(g[t<=.2]),max(d.ML),abs(d.TL-d.TR).max(),np.trapz(d.decel*d.vx,t)]
 metrics.append(vec)
 print(i,*(round(z,4) for z in vec[:12]))
 if i>13:continue
 pts=np.searchsorted(t,np.arange(0,t[-1],.001));pts=np.unique(np.r_[pts,idx,ig,len(t)-1])
 D[i]=dict(p=[round(p.J,5),p.K/1000,p.C],m=[round(x,3) for x in vals],d=np.column_stack((t,T,R,g))[pts].round(6).tolist())
if len(metrics)>=13:
 (root/'交互对比.html').write_text((here/'viewer.html').read_text(encoding='utf-8-sig').replace('__DATA__',json.dumps(D,separators=(',',':'))),encoding='utf8')
if len(metrics)!=16:quit()
B=np.asarray(metrics)
assert np.all(abs(B[:,0]-70.2)<.01) and max(B[:,13])<1e-4 and np.max(abs(B[:,14]-800))<.01
labels=['停距m','时间s','初期单侧峰kN','初期过载g','加载率kN每秒','左峰kN','右峰kN','索力峰ms','最大过载g','过载峰s','100ms后峰kN','200ms峰g','轴力矩峰Nm','左右差N','动能减少kJ']
base=B[0];S=[]
for j,k in enumerate(['卷筒惯量','绳索刚度','绳索阻尼']):
 ids=[1+j*4,2+j*4,0,3+j*4,4+j*4];y=B[ids]
 for l in [1,2,3,4,5,8]:
  S.append([k,labels[l],(y[3,l]-y[1,l])/(.5*base[l]),np.ptp(y[:,l])/base[l]*100])
pd.DataFrame(S,columns=['参数','指标','基准正负25%中心差分弹性','五档极差占基准百分比']).to_csv(res/'敏感性系数.csv',encoding='utf-8-sig',index=False,float_format='%.6f')
print('half step',abs(B[13:]-B[[4,8,9]]).max(0))
ref=o[['x','t','tension100','g100','peakT','peakG']].to_numpy()
ref[:,[2,4]]/=1000
print('relative %',100*abs(B[:13,[0,1,2,3,5,8]]/ref-1).max(0))
print('fixed',o.fixed_x.min(),o.fixed_x.max(),'diff',abs(o.fixed_peakT-o.peakT).max(),abs(o.fixed_peakG-o.peakG).max())
if (res/'summary.csv').exists():
 M=pd.read_csv(res/'summary.csv');assert len(M)==16
 np.testing.assert_allclose(M.iloc[:,[6,7,8,9,10,11,12,14]].to_numpy(),B[:,[0,1,2,3,4,5,6,8]],rtol=1e-6)
 print('MATLAB summary validated')

