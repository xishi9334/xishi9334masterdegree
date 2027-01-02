from metrics import *
labels=dict(zip(stages,'Motion基准 原Simulink 原转矩回放 统一质量 再统一惯量 再统一挂索初态 四项统一 去掉预紧力 四项·半步长 去除卷筒黏阻 半跨15m 半跨17m 半跨17m且无黏阻 双改·半步长'.split()))
def data(c,k):
 a=read(path(c,k));e=gate(a,1)
 return np.vstack((a[a[:,0]<e[0]],e))
D={c:{k:data(c,k) for k in stages} for c in cases}
R={c:{k:scores(read(path(c,k)),read(path(c,'motion'))) for k in stages} for c in cases}
def avg(k,i):return np.mean([abs(R[c][k][i]) for c in cases])
main=['old','matched','guide','guideNoB']
def table(headers,rows,hi=()):
 return '<div class="scroll"><table><thead><tr>'+''.join('<th>'+h+'</th>' for h in headers.split())+'</tr></thead><tbody>'+''.join(('<tr class="hi">' if row[0] in hi else '<tr>')+''.join('<td>'+str(a)+'</td>' for a in row)+'</tr>' for row in rows)+'</tbody></table></div>'
def chart(c,j,title):
 colors=['#112e45','#91a0ac','#d06124','#008676']
 traces=[];yall=[]
 for k,color in zip(['motion','old','matched','guideNoB'],colors):
  a=D[c][k];t=a[:,0];y=a[:,j]
  if j==1:
   t=t[t<=D[c]['motion'][-1,0]];y=y[:len(t)]-np.interp(t,D[c]['motion'][:,0],D[c]['motion'][:,1])
  traces.append((t,y,color));yall.extend([0,y.min(),y.max()])
 lo,hi=min(yall),max(yall);lo,hi=lo-.05*(hi-lo),hi+.05*(hi-lo)
 X=lambda t:57+440*t/4
 Y=lambda v:192-150*(v-lo)/(hi-lo)
 out='<svg viewBox="0 0 530 230" role="img" aria-label="'+title+'"><text x="10" y="20" font-weight="bold">'+title+'</text>'
 for v in np.linspace(lo,hi,5):
  out+=f'<path stroke="#dde6e9" d="M57 {Y(v)}h440"/><text x="49" text-anchor="end" y="{Y(v)+4}">{v:.1f}</text>'
 for t in range(5):out+=f'<text text-anchor="middle" x="{X(t)}" y="213">{t} s</text>'
 for i,(t,y,color) in enumerate(traces):
  ix=np.unique(np.r_[np.arange(0,len(t),max(1,len(t)//600)),len(t)-1])
  points=' '.join(f'{X(t[q]):.2f},{Y(y[q]):.2f}' for q in ix)
  out+=f'<polyline fill="none" stroke="{color}" stroke-width="{3.8 if i==0 else 2.2}" stroke-dasharray="{"5 4" if i==1 else "none"}" points="{points}"/>'
 return out+'</svg>'
html="""<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>拦阻模型对照 · Motion M12 / Simulink</title>
<style>*{box-sizing:border-box}body{background:#eef3f5;color:#132f46;font:15px/1.7 "Microsoft Yahei",sans-serif;margin:auto;max-width:1150px;padding:20px}header,section{background:white;border-radius:12px;padding:24px;margin-bottom:18px}header{background:#102f47;color:white}h1,h2,p{margin:4px 0 12px}h1{font-size:clamp(22px,4vw,32px)}h2{font-size:20px}small{color:#9ce3d8;letter-spacing:2px}table{border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums;white-space:nowrap}th,td{text-align:right;padding:8px;border-bottom:1px solid #dee7ea}tr>*:first-child{text-align:left}th{background:#f3f6f8;font-size:13px}.hi{color:#006d61;background:#e7f7f3;font-weight:bold}.scroll{overflow:auto;margin-bottom:12px}input{position:absolute;opacity:0}label{cursor:pointer;display:inline-block;padding:8px 16px;background:white;border-radius:7px;margin:3px 3px 10px 0}input:checked+label{background:#006f66;color:white}input:focus-visible+label{outline:2px solid orange}.panel{display:none}#a2114:checked~#p2114,#a2311:checked~#p2311,#a2411:checked~#p2411{display:block}.charts{display:grid;grid-template-columns:repeat(2,1fr);gap:10px}svg{width:100%;font-size:13px;fill:#354d60}span{white-space:nowrap;margin-right:14px;font-weight:bold}a{color:#006b62}p{max-width:76em}@media(max-width:760px){.charts{grid-template-columns:1fr}body{padding:8px}section{padding:12px}}@media print{.panel{display:block;break-before:page}label{display:none}body{padding:0;font-size:11px}th,td{padding:4px}header{color:black}}</style>
<header><small>MOTION M12　/　SIMULINK v1.13　 ·　3 组工况</small><h1>统一制动力后，拦阻距离还差多少？</h1><p>以 Motion 为参照，统一质量、偏航惯量、挂索初态和制动力后，55 → 1 m/s 段的平均距离误差由 12.91% 降至 5.29%。进一步对齐导向点间距并关闭额外卷筒黏阻，误差降到 0.49%，横向与偏航仍需校核。</p></header>
<section><h2>同速段与挂索全程</h2><p>三组等权。距离和时间取相对误差绝对值的平均，速度取各组均方根误差的平均。全程从挂索前一帧起算，到纵向速度首次降至 1 m/s。原模型沿用自己的起始状态。</p>"""
html+=table('试验 同速距离 同速时间 同速速度RMSE(m/s) 全程距离 全程时间 末端横差(m) 末端角差(°)',[[labels[k]]+[f'{avg(k,f):.3f}' if f=='speed_rmse' else f'{avg(k,f):.2f}'+('%' if 'pct' in f else '') for f in ['distance_pct','duration_pct','speed_rmse','hook_distance_pct','hook_time_pct','end_dy_m','end_dyaw_deg']] for k in main],[labels['matched']])
html+='</section>'+''.join(f'<input type="radio" id="a{c}" name="case" {"checked" if j==0 else ""}><label for="a{c}">{c}　起始 {j and (2*j+2) or 0}°</label>' for j,c in enumerate(cases))
for c in cases:
 m=D[c]['motion'][0]
 html+=f'<section id="p{c}" class="panel"><h2>{c}　挂索时的实际状态</h2><p>纵速 {m[4]:.3f} m/s　横速 {m[5]:+.3f} m/s　横移 {m[2]:+.3f} m　偏航 {m[3]:+.3f}°　偏航角速度 {m[6]:+.3f}°/s</p>'
 html+='<span style="color:#112e45">━ Motion</span><span style="color:#697a88">┄ 原 Simulink</span><span style="color:#d06124">━ 四项统一</span><span style="color:#008676">━ 加改半跨与黏阻</span><div class="charts">'
 html+=''.join(chart(c,i,s) for i,s in [(4,'纵向速度 / m·s⁻¹'),(1,'同一时刻纵向位置差 / m'),(2,'横向位置 / m'),(3,'偏航角 / °')])+'</div><p>图中时间从各自挂索起点算起。位置差取 Simulink 减 Motion。下表的距离和时间只统计 55 → 1 m/s，末端横向位置与航向取各自 1 m/s 时刻。</p>'
 html+=table('配置 距离(m) 距离差 时间(s) 时间差 速度RMSE(m/s) 末端横移(m) 末端偏航(°)',[[labels[k],f"{r['distance_m']:.3f}",f"{r['distance_pct']:+.2f}%",f"{r['duration_s']:.4f}",f"{r['duration_pct']:+.2f}%",f"{r['speed_rmse']:.3f}",f"{r['end_y_m']:+.3f}",f"{r['end_yaw_deg']:+.3f}"] for k,r in R[c].items()],[labels['matched'],labels['guideNoB']])
 html+=f'<a href="inputs/{c}.csv">Motion 输入</a>　<a href="runs/{c}_matched.csv">四项统一时程</a>　<a href="runs/{c}_guideNoB.csv">半跨与黏阻诊断时程</a></section>'
html+='''<section><h2>剩余误差集中在哪里</h2><p><b>挂索初期</b>　从挂索到 55 m/s，Motion 平均走了 21.85 m，四项统一后只走了 14.06 m。将导向点半跨从 5 m 改到 17 m 后，恢复到 21.63 m。索方向改变会影响早期纵向分力，同时也会改变链段质量。</p><p><b>高速放索</b>　Simulink 在输入制动力之外还计算卷筒黏阻。关闭这一项有助于检查耗能差异。实际装置的阻尼系数仍需测量，不能凭距离吻合直接取零。</p><p><b>横向运动</b>　改变半跨和黏阻后，三组末端横向位置仍差 1.15～1.65 m。优先核对左右钩端力、轮胎侧力与偏航力矩，再评价主动纠偏。</p><p>这是独立求解与离线开环回放。图中无实测数据。仅曲线绘制抽稀，统计使用导出原始采样点。分支说明、步长检查和输入末端处理见说明文件。</p><a href="README.md">研究记录与复算方法</a>　<a href="comparison.csv">完整误差表</a>　<a href="audit.csv">数值核查</a>　<a href="speed_bins.csv">分速度段结果</a></section></html>'''
(root/'index.html').write_text(html,encoding='utf-8')
