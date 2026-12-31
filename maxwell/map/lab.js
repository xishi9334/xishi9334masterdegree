const $=k=>document.getElementById(k), {gap_mm:G,branch_A:I,rpm:N,Nm:M,checks,voltage}=window.brake
const settings=[['支路电流',0,24,.1,16,'A'],['转速',0,1900,1,1500,'rpm'],['单侧气隙',.85,1,.001,.85,'mm'],['铜温估计',-20,150,1,20,'°C']]
$('sliders').innerHTML=settings.map(([name,min,max,step,v],k)=>'<label>'+name+'<output id="v'+k+'"></output><input type="range" min="'+min+'" max="'+max+'" step="'+step+'" value="'+v+'" id="r'+k+'"></label>').join('')
const sliders=settings.map((_,k)=>$('r'+k))
function weights(a,x){
 if(!(x>=a[0]&&x<=a.at(-1)))throw RangeError()
 if(a.includes(x))return [[a.indexOf(x),1]]
 let j=a.findIndex(y=>y>x),w=(x-a[j-1])/(a[j]-a[j-1])
 return [[j-1,1-w],[j,w]]
}
function calc(g,i,n,src){
 let m=0
 for(const [u,a] of weights(G,g))for(const [v,b] of weights(I,i))for(const [w,c] of weights(N,n)){
 let z=M[u][v][w];m+=a*b*c*z
 if(src)src.push([G[u],I[v],N[w],z.toFixed(3),(a*b*c).toFixed(5),checks.find(d=>d.gap_mm===G[u]&&d.branch_A===I[v]&&d.rpm===N[w])?.case||'理想零值'])
 }
 return m
}
function table(h,rows){return '<table><thead><tr>'+h.map(x=>'<th>'+x+'</th>').join('')+'</tr></thead><tbody>'+rows.map(row=>'<tr>'+row.map(x=>'<td>'+x+'</td>').join('')+'</tr>').join('')+'</tbody></table>'}
function render(){
 const [i,n,g,t]=sliders.map((s,k)=>{let x=+s.value;$('v'+k).textContent=x+' '+settings[k][5];return x})
 const src=[],m=calc(g,i,n,src),R=1+.00393*(t-20),d=R*i/24
 $('res').innerHTML='<strong>'+m.toFixed(2)+'</strong> N·m<br>'+(!i||!n?'理想零值':src.length===1?'Maxwell 节点':'插值估算')+' · 机械功率 '+(m*n*Math.PI/30000).toFixed(2)+' kW'
 $('dc').innerHTML='总电流 '+(4*i).toFixed(1)+' A · 铜耗 '+(4*i*i*R).toFixed(0)+' W<br>电阻压降 '+(R*i).toFixed(2)+' V · 等效占空比 '+(d*100).toFixed(1)+'%<br>电阻估算上限 '+(24/R).toFixed(2)+' A / 支路'
 $('warn').textContent=d>1?'超过 24 V 电阻压降上限。仅显示理想恒流转矩。':d>=.9999?'电阻压降已用尽供电余量。':'未计感应电压及驱动压降，实际可达电流待验证。'
 $('source').innerHTML=table(['mm','A','rpm','N·m','权重','来源'],src)
 $('mat').innerHTML=table(['A / rpm',...N],I.map(a=>[a,...N.map(b=>'<button data-i="'+a+'" data-n="'+b+'">'+calc(g,a,b).toFixed(2)+'</button>')]))
 $('st').textContent=g.toFixed(3)+' mm　·　单台制动转矩'
 const pt=(a,b,z=0)=>[68+b/1900*370+a/24*132,280+b/1900*65-a/24*88-z*.174]
 let svg=''
 function line(p,q,color='#afc6c8'){svg+='<line x1="'+p[0]+'" y1="'+p[1]+'" x2="'+q[0]+'" y2="'+q[1]+'" stroke="'+color+'"/>'}
 function label([x,y],s,dx=0,dy=0){svg+='<text x="'+(x+dx)+'" y="'+(y+dy)+'" text-anchor="middle" fill="#174251" font-size="15">'+s+'</text>'}
 for(let z of [0,300,600,900]){line(pt(0,0,z),pt(24,0,z));label(pt(0,0,z),z,-25,5)}
 line(pt(0,0),pt(0,0,900));label([48,96],'N·m')
 for(let a of I){line(pt(a,0),pt(a,1900));label(pt(a,1900),a,16,8)}
 for(let b of N){line(pt(0,b),pt(24,b));label(pt(0,b),b,-5,22)}
 label([245,368],'转速 / rpm');label([533,353],'支路 / A')
 for(let y=I.length-1;y>0;y--)for(let x=1;x<N.length;x++){
 let dots=[[y,x],[y,x-1],[y-1,x-1],[y-1,x]].map(([a,b])=>pt(I[a],N[b],calc(g,I[a],N[b])))
 svg+='<polygon points="'+dots.join(' ')+'" fill="'+['','#b6e3d8','#60bda9','#14817d'][y]+'" stroke="#145660" fill-opacity=".86"/>'
 }
 let p=pt(i,n,m);line(pt(i,n),p,'#d75719')
 svg+='<circle cx="'+p[0]+'" cy="'+p[1]+'" r="7" stroke="white" stroke-width="2" fill="#ed6c23"/>'
 $('surf').innerHTML=svg
}
$('voltage').innerHTML='<div class="scroll">'+table(['时长 ms','末周期总电流 A','末值 A','末周期 N·m','周期变化 %'],voltage.map(d=>[d.end_ms,...[d.I_mean_A,d.I_end_A,d.Nm,d.delta_pct].map(x=>x.toFixed(2))]))+'</div>'
$('checks').innerHTML=table(['mm','A','rpm','N·m','周期变化 %','功率差 %'],checks.map(d=>[d.gap_mm,d.branch_A,d.rpm,...[d.Nm,d.delta_pct,d.balance_pct].map(x=>x.toFixed(2))]))
$('reset').onclick=()=>{sliders.forEach((s,k)=>s.value=settings[k][4]);render()}
$('mat').onclick=e=>{if(e.target.tagName==='BUTTON'){sliders[0].value=e.target.dataset.i;sliders[1].value=e.target.dataset.n;render()}}
sliders.forEach(s=>s.oninput=render);render()
