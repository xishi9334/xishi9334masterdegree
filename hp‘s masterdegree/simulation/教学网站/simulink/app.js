const $=id=>document.getElementById(id),esc=x=>String(x??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;'),num=x=>typeof x=='number'?Number(x.toPrecision(8)):JSON.stringify(x),pad=n=>('0'+n).slice(-2),link=(h,l,c='tag')=>`<a class="${c}" href="#${h}">${l}</a>`,pic=(p,l='点击查看原图')=>`<figure><img loading="lazy" src="${esc(p)}" alt="${esc(l)}"><small>${l} · 可放大</small></figure>`,fold=(l,s)=>`<details><summary>${l}</summary>${s}</details>`,doc=h=>`<div class="doc">${h}</div>`
const tasks=['','恒流如何变成停车距离？','PI 加上微分后，哪个信号先变？','左右张力如何修正偏航？','同为 20 kg，闭环与恒流差在哪？','六种控制方法如何公平比较？','一吨级模型还缺哪些实测约束？']
const idea=['','打开左电流，沿增益、张力、合力追到两个积分器。','对照两个控制子系统，寻找微分支路和滤波分母。','从几何和传感器走到张力分配，再沿两侧执行器返回机体。','固定初值，分别检查 PI 与 PID 的张力峰值、停车距离和电流限幅。','进入进阶控制器，核对 P、C、采样周期及方法编号，再读六方法曲线。','对照初始动能 200 kJ 与停车距离 100 m，估算平均总阻力 2 kN。等效转矩仍需实测。']
const all=D.flatMap((d,i)=>Object.entries(d.B).map(([k,b])=>({i,k,b,s:[b.cn,b.name,b.type,manual[b.type].split('｜')[0],k,'SID '+k,JSON.stringify(b.p)].join(' ').toLowerCase()})))
let done=[];try{done=JSON.parse(localStorage.getItem('slx-study')||'[]')}catch{}
function progress(){$('count').textContent=`已学 ${done.length} / ${all.length} 块 · 进度保存在当前浏览器`}
function mark(id){done=done.includes(id)?done.filter(v=>v!=id):[...done,id];try{localStorage.setItem('slx-study',JSON.stringify(done))}catch{}progress()}
function block(i,k,label,c){let b=D[i].B[k];return link('b/'+i+'/'+k,label||esc(b.cn),c)}
function search(){let s=$('q').value.trim().toLowerCase(),a=all.filter(o=>o.s.includes(s));$('hits').innerHTML=s?`<small>${a.length} 个匹配 · 输入更多文字缩小范围</small>`+a.map(({i,k,b})=>block(i,k,`${esc(b.cn)}<small>${pad(D[i].n)} · ${D[i].m} / ${k}</small>`)).join(''):''}
$('q').oninput=search;$('hits').onclick=e=>{if(e.target.closest('a')){$('q').value='';$('hits').innerHTML=''}}
document.onclick=e=>{if(e.target.matches('article img')){let z=$('zoom');z.querySelector('img').src=e.target.src;z.showModal();z.scrollTo(0,0)}}
function calc(x){let a=+x*4,f=a/.1,r=2*f+2.353596;$('flow').innerHTML=['电流','单侧力矩','单侧张力','总阻力','加速度','停车距离'].map((l,i)=>block(0,[1,2,3,9,12,14][i],`${l}<b>${[+x,a,f,r,-r/20,4000/r][i].toFixed(3)}</b>${['A','N·m','N','N','m/s²','m'][i]}`,'')).join(' → ')}
function home(){return `<section class="hero"><small>第 01 课　/　15 分钟　·　点击任一数值进入对应模块</small><h1>一根绳的张力，怎样变成停车距离？</h1><p>拖动两侧共同的设定电流。先猜停车距离会变长还是变短，再看每一步的单位。</p><label>共同电流　<input aria-label="共同电流" type="range" min="0" max="1" step="0.00000005" value=".47058005" oninput="calc(this.value)"></label><div id="flow" class="flow"></div><small>20 kg · 初速 20 m/s · 理想恒流手算，滚阻 2.354 N。网页练习不改模型。</small><p></p>${block(0,1,'打开左侧设定电流 →','btn')} ${link('g/0/0','看完整模型','btn')}</section>
<h2>按问题学习</h2><div class="grid">${[1,4,2,3,5,6].map(n=>link('s/'+n,`<small>${pad(n)}　${S[n].title}</small><h3>${tasks[n]}</h3>${idea[n]}`,'card')).join('')}</div>
<h2>拿着模型找答案</h2><section>打开课程根目录中的 MATLAB，运行 <code>start_arresting_demo(1)</code>。在网站搜索 Current_Left，核对窗口标题、表达式和单位。只浏览时点取消。修改练习请另存副本。<p></p>${link('types','按 28 类窗口查找')} ${link('s/0','总览与原理报告')} ${link('cosim','联合仿真讨论')}</section>`}
function files(n){let s=S[n];return `<h2>教材与实验记录</h2>${s.docs.map(f=>fold(esc(f.name),doc(f.h))).join('')}<div class="grid">${s.pics.map(p=>`<section>${pic(p,p.slice(7,-4))}</section>`).join('')}</div><h2>逐行读程序</h2>${Object.entries(s.code).map(([f,v])=>fold(esc(f),`<pre>${esc(v.split('\n').map((l,i)=>String(i+1).padStart(4)+'  '+l).join('\n'))}</pre>`)).join('')}`}
function stage(n){return `<h1>${pad(n)}　${S[n].title}</h1><p>${idea[n]||'先读参数与信号指南，再从 01 进入模型。原版报告的范围与数值以对应阶段为准。'}</p>${n?`<code>start_arresting_demo(${n})</code>　先打开模型，再按需要运行。`:''}${D.map((d,i)=>d.n!=n?'':`<section><h3>${d.m}</h3>${Object.keys(d.G).map(k=>link('g/'+i+'/'+k,k==0?'顶层总图':esc(d.B[k].cn),k==0?'btn':'tag')).join('')}${fold('工作区默认参数与模型校验值',`<pre>SLX SHA-256　${d.sha}\n${esc(JSON.stringify({P:d.P,C:d.C},null,2))}</pre>`)}</section>`).join('')}${files(n)}`}
function group(i,k){let d=D[i],g=d.G[k];return `<h1>${k==0?'顶层总图':esc(d.B[k].cn)}</h1>${k==0?idea[d.n]:block(i,k,'查看父层接线与子系统参数')}<div class="pair"><section>${pic(g.img,'实际模型 · '+d.m)}</section><section><h3>选择模块 · ${g.ids.length} 块</h3><div style="max-height:470px;overflow:auto">${g.ids.map(id=>block(i,id,`<small>${id}　</small>${esc(d.B[id].cn)}　<small>${esc(d.B[id].name)}</small>`,'row')).join('')}</div></section></div>${g.doc?fold('阅读原版逐块讲义与方程',doc(g.doc)):filesBrief(d)}`}
function filesBrief(d){return S[d.n].docs.map(f=>fold(esc(f.name),doc(f.h))).join('')}
function wiring(i,k){let d=D[i],b=d.B[k],s='',tag=b.p.GotoTag
for(let side of [0,1]){
let rows=d.L.filter(l=>l[side?0:2]==k).sort((a,b)=>a[side?1:3]-b[side?1:3]).map(([a,u,c,v])=>block(i,side?c:a,`${side?'本块':esc(d.B[a].cn)}　出 ${u} → 入 ${v}　${side?esc(d.B[c].cn):'本块'}`))
if(b.type==(side?'Outport':'Inport')&&b.g!='0'){for(let [a,u,c,v] of d.L)if(side?a==b.g&&u==b.p.Port:c==b.g&&v==b.p.Port)rows.push(block(i,side?c:a,'父层 · '+esc(d.B[side?c:a].cn)))}
if(b.type=='SubSystem')for(let z of d.G[k].ids){let o=d.B[z];if(o.type==(side?'Outport':'Inport'))rows.push(block(i,z,'内部 '+o.p.Port+' · '+esc(o.cn)))}
if(tag&&b.type==(side?'Goto':'From'))for(let [id,o] of Object.entries(d.B))if(o.g==b.g&&o.p.GotoTag==tag&&o.type!=b.type)rows.push(block(i,id,'同标记 · '+esc(o.name)))
s+=`<div><h3>${side?'输出到哪里':'输入从哪里来'}</h3>${rows.join('')||'<small>本侧没有外部连线</small>'}</div>`}
return '<section class="pair">'+s+'</section>'}
function grid(i){let p=D[i].P;return `<section><h3>固定电流，改变转速</h3><label>电流 A　<select onchange="tableTest(${i},this.value)">${p.currentBreakpoints_A.map((x,j)=>`<option value="${j}">${x}</option>`).join('')}</select></label><div id="test"></div><small>每一列对应一个转速节点。下方功率按力矩幅值 × 角速度幅值计算，未加入温度降额。</small></section>`}
function tableTest(i,j){let p=D[i].P;$('test').innerHTML='<table><tr><th>角速度 rad/s</th><th>力矩 N·m</th><th>功率 W</th></tr>'+p.speedBreakpoints_radps.map((w,k)=>`<tr><td>${num(w)}</td><td>${num(p.brakeTorqueTable_Nm[j][k])}</td><td>${num(Math.abs(w*p.brakeTorqueTable_Nm[j][k]))}</td></tr>`).join('')+'</table>'}
function detail(i,k){
let d=D[i],b=d.B[k],t=b.type,[name,tip]=manual[t].split('｜'),cmd=`Simulink.ID.getFullName('${d.m}:${k}')`,keys=Object.keys(fields).filter(x=>x in b.p),shot=slides[t],tabs=({SubSystem:['主要','代码生成','子系统引用'],Gain:['主要','信号属性','参数属性'],Inport:['主要','信号属性','执行'],Outport:['主要','信号属性','执行'],DiscreteIntegrator:['主要','信号属性','状态属性'],'Lookup_n-D':['表和断点','算法','数据类型']})[t]||['主窗口','信号属性']
if(t=='Math')keys.unshift(...keys.splice(keys.indexOf('Operator'),1))
let rows=keys.map(x=>{
let v=b.p[x],refs=[...new Set(v.match(/[PC]\.\w+/g)||[])].map(y=>[y,d[y[0]][y.slice(2)]]).filter(a=>a[1]!==undefined)
return `<tr><td><b>${fields[x][0]}</b><br><small>${x}</small></td><td><code>${esc(v||'（空）')}</code>${refs.map(([y,val])=>`<br><small>${y} = ${esc(num(val))}</small>`).join('')}</td><td>${fields[x][1]}</td></tr>`}).join('')
let examples=shot.map((p,j)=>`<div class="shot" ${j?'hidden':''}>${pic(p,t+' · '+tabs[j])}</div>`).join('')
let code=Object.entries(S[d.n].code).filter(([f])=>[b.p.MATLABFcn,b.p.FunctionName].some(x=>x&&x.includes(f.slice(0,-2)))).map(([f,x])=>fold(f,`<pre>${esc(x)}</pre>`)).join('')
return `<small>${esc(b.name)}　/　${t}　/　SID ${k}</small><h1>${esc(b.cn)}</h1><p>${esc(b.desc)}</p>${d.G[k]?link('g/'+i+'/'+k,'进入子系统 →','btn'):''}<label><input type="checkbox" onchange="mark('${i}-${k}')" ${done.includes(i+'-'+k)?'checked':''}> 已完成核对</label>
${wiring(i,k)}<div class="pair"><section><h3>R2025b 实机窗口</h3>${shot.length>1?shot.map((_,j)=>`<button onclick="document.querySelectorAll('.shot').forEach((e,n)=>e.hidden=n!=${j})">${tabs[j]}</button>`).join(''):''}${examples}<small>同类模块示例，标题与填写值可能不同。请以本页当前实例表为准。</small></section>
<section><h3>${name}怎么用</h3><p class="${t=='Math'?'notice':''}">${tip}</p>
${t=='Scope'?'示波器选项卡控制布局与样式，测量选项卡查游标和统计。齿轮进入设置，绿色三角运行，单步按钮推进一步，方块停止，问号打开帮助，角标切换窗口布局。空图表示尚无本次波形。':'<p>在 MATLAB 打开本阶段，运行以下命令定位模块。双击普通块查看设置，子系统用右键查看模块参数。</p>'}
<pre>hilite_system(${cmd})${keys.length?`\nget_param(${cmd},'${keys[0]}')`:''}</pre>
${t=='Scope'?'':`<b>窗口按键</b><p>确定保存本次设置并关闭窗口。应用提交更改并保持窗口打开。取消或 × 放弃尚未应用的修改，已应用的值仍保留。帮助打开当前模块说明。</p><small>▼ 选择枚举值，竖三点展开当前字段的可用操作，≫ 打开数据类型助手。灰色控件取决于模式、父选项和模块上下文。</small>`}</section></div>
${t=='Lookup_n-D'?grid(i):''}<h2>当前实例 · 填写值与用途</h2><p>勾选为 on，关闭为 off。表中含条件选项的存储值，只有启用对应功能时才生效。P、C 来自模型工作区默认快照。</p>
${rows?`<section class="scroll"><table><tr><th width="26%">窗口字段</th><th width="34%">本块设置</th><th>如何理解</th></tr>${rows}</table></section>`:'本块没有可填写参数。'}
${code}${fold('条件选项与高级字段说明','<p>以下项目可由接口读取。未启用的功能或超出当前表维数的轴会隐藏，保持默认即可。</p>'+Object.keys(b.p).filter(x=>!fields[x]&&extra[x]).map(x=>'<p><b>'+extra[x][0]+'</b> · <code>'+x+' = '+esc(b.p[x]||'空')+'</code><br>'+extra[x][1]+'</p>').join(''))}
${fold('核对全部原始 DialogParameters 字段',`<pre>${esc(JSON.stringify(b.p,null,2))}</pre>`)}
${link('g/'+i+'/'+b.g,'回到所在图层')} ${link('s/'+d.n,'教材、程序和结果')}`}
function render(){
let [h,x='0',k='0']=location.hash.slice(1).split('/'),i=+x,d=D[i],n=h=='s'?i:d?.n
$('nav').innerHTML=link('home','学习首页','')+S.map((s,j)=>link('s/'+j,pad(j)+'　'+s.title,['s','b','g'].includes(h)&&n==j?'active':'')).join('')+link('types','参数窗口图鉴','')+link('cosim','联合仿真讨论','')
let content=''
if(h=='s')content=stage(i)
else if(h=='g'||h=='b')content=`<div class="crumb">${link('s/'+n,pad(n)+' '+S[n].title)} / ${link('g/'+i+'/0',d.m)} ${h=='b'?link('g/'+i+'/'+d.B[k].g,d.B[k].g=='0'?'顶层':esc(d.B[d.B[k].g].cn)):''}</div>`+(h=='g'?group(i,k):detail(i,k))
else if(h=='types')content='<h1>参数窗口图鉴</h1><p>点击实机图放大，点击名称进入该类的实际模块。搜索栏可找同类其他实例。</p><div class="grid">'+Object.entries(manual).map(([t,m])=>{let a=all.find(o=>o.b.type==t);return `<section>${block(a.i,a.k,m.split('｜')[0]+' · '+t)}${pic(slides[t][0],slides[t].length+' 张窗口图')}</section>`}).join('')+'</div>'
else if(h=='cosim')content=`<h1>联合仿真 · 方案讨论</h1><section><h3>谁负责哪一个量？</h3>Virtual.Lab Motion 计算卷筒角度、转速和机体状态，Simulink 用测量值计算电流命令，Maxwell 等效模型返回制动力矩。惯量只在机械侧积分一次。先用本课程的力矩表跑控制对比，再用电磁瞬态模型复核接索等短时段。${link('s/6','查看阶段 06')}</section><section><h3>一拍滞后会改变什么？</h3>离线同步等待只增加计算耗时。若交换时沿用上一拍数据，等效延时 Δt 会带来 360 f Δt 度的相位滞后，100 Hz 下 1 ms 对应 36°。固定控制周期 5 ms，依次比较交换周期 1、0.5、0.25 ms 下的峰值、峰值时刻、停车距离和能量收支。<div class="notice">尚未完成三软件联调。先核对 Virtual.Lab 13.3、MATLAB R2025b 和目标 AEDT 的接口兼容范围。</div><a href="https://es.mathworks.com/products/connections/product_detail/virtual-lab-motion.html">Motion 接口说明</a> ／ <a href="https://ansyshelp.ansys.com/public/Views/Secured/Electronics/v252/en/Subsystems/Maxwell/Content/Maxwell/SettingUpanExternalCircuitUsingSimulink.htm">Maxwell 接口说明</a></section>`
else content=home()
$('page').innerHTML=content;document.title=($('page').querySelector('h1')?.textContent||'学习首页')+' · 拦阻实验室'
if($('flow'))calc(.47058005);if($('test')){$('page').querySelector('select').value='1';tableTest(i,1)}progress();window.scrollTo(0,0)
}
window.onhashchange=render;render()

