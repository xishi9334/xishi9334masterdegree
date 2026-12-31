const $=id=>document.getElementById(id),all=window.lessons,L=all.length,fmt=n=>String(n).padStart(2,'0'),dlg=document.querySelector('dialog')
let completed=new Set(),n=1
try{completed=new Set(JSON.parse(localStorage.getItem('maxwellD22')||'[]'))}catch{}
function nav(){
 let prev='',html=''
 all.forEach((r,j)=>{
 if(!r.join(' ').toLowerCase().includes($('filter').value.toLowerCase().trim()))return
 if(prev!==r[0])html+='<b>'+r[0]+'</b>'
 prev=r[0]
 html+='<a href="#'+(j+1)+'" '+(j+1===n?'aria-current="step"':'')+'><i>'+(completed.has(j+1)?'✓':fmt(j+1))+'</i>'+r[1]+'</a>'
 })
 document.querySelector('nav').innerHTML=html||'没有匹配的步骤'
 $('count').textContent=completed.size+' / '+L+' 已完成'
 $('done').textContent=completed.has(n)?'✓ 已完成':'标为完成'
}
function show(){
 n=Math.max(1,Math.min(L,parseInt(location.hash.slice(1))||1))
 const [group,title,desc,pics,steps,params,q,answer]=all[n-1]
 document.title=fmt(n)+' · '+title+' | Maxwell 3D'
 $('progress').value=n;$('badge').textContent='STEP '+fmt(n)+' / '+L+'　·　'+group
 $('title').textContent=title;$('intro').textContent=desc
 $('jump').innerHTML='<a href="#2">新建设计</a><a href="#14">网格加密</a><a href="#18">读转矩</a><a href="#22">三维查表</a><a href="example.zip" download>下载示例数据</a>'
 $('lab').innerHTML=n===L?'<p><a href="map/index.html">全屏打开实验 ↗</a></p><iframe title="查表实验室" src="map/index.html"></iframe>':''
 $('shots').innerHTML=pics.split('|').map((s,k)=>{
 let [name,...words]=s.split(' '),caption=words.join(' ')
 return '<figure><button title="点击查看原始分辨率"><img src="shots/'+name+'.png" alt="'+caption+'"></button><figcaption><b>'+fmt(n)+' · '+(k+1)+'</b>'+caption+'　↗ 放大</figcaption></figure>'
 }).join('')
 $('steps').innerHTML=steps.split('|').map(s=>'<li>'+s+'</li>').join('')
 $('params').innerHTML=params.split(';').map(s=>'<tr>'+s.split('|').map(t=>'<td>'+t+'</td>').join('')+'</tr>').join('')
 $('question').textContent='自查　'+q;$('answer').textContent=answer
 document.querySelector('.quiz').open=false
 $('links').innerHTML='<a href="steel1008.csv" download>B-H 数据</a><a href="map/nodes.csv" download>转矩节点</a><a href="map/checks.csv" download>周期与功率复核</a><a href="map/index.html">查表实验室 ↗</a>'
 $('prev').href=n>1?'#'+(n-1):'../index.html#maxwell';$('prev').textContent=n>1?'← 上一步':'← 首页'
 $('next').href=n<L?'#'+(n+1):'map/index.html';$('next').textContent=n<L?'下一步 →':'查表 →'
 $('catalog').open=innerWidth>850;nav()
 const cur=document.querySelector('nav a[aria-current]');if(cur&&innerWidth>850)cur.scrollIntoView({block:'nearest'})
 window.scrollTo(0,0)
}
$('shots').onclick=e=>{let img=e.target.closest('button')?.querySelector('img');if(!img)return
 let full=dlg.querySelector('img');full.src=img.src;full.alt=img.alt;dlg.showModal();dlg.scrollTo(0,0)}
dlg.onclick=e=>{if(e.target===dlg)dlg.close()}
$('done').onclick=()=>{if(completed.has(n))completed.delete(n);else completed.add(n)
 try{localStorage.setItem('maxwellD22',JSON.stringify([...completed]))}catch{}nav()}
$('filter').oninput=nav;window.onhashchange=show
document.addEventListener('keydown',e=>{
 if(e.target.tagName==='INPUT'||dlg.open||e.ctrlKey||e.altKey)return
 if(e.key==='ArrowLeft'&&n>1)location.hash=n-1
 if(e.key==='ArrowRight'&&n<L)location.hash=n+1
})
show()
