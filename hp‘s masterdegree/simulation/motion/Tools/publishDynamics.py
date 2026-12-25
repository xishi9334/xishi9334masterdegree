from assess import *
from statistics import median
def compact(d):
    o=dict(s=status(d))
    if not d:return o
    o['w']=d.get('sparse')
    if not d.get('series'):return o
    if d['stop']:o['t']=d['final_s']
    o.update(y=d['travel_m'],x=d['max_abs_x_m'],dx=d['drift_m'],yaw=d['yaw_end'],l=d['left_peak_N']/1000,r=d['right_peak_N']/1000,work=d['work_ratio']*100)
    v=d['series']
    o['q']=[[round(t*1000),round((x-d['x0_m'])*1000),round(vy*1000),round(h*1000),round(l),round(rr),round(vx*1000)] for t,x,y,vx,vy,h,l,rr in v[:-1:2]+v[-1:]]
    return o
def writepage(file,anchor,tag,content):
    page=file.read_text('utf8')
    start='<!-- '+tag+' -->';stop='<!-- /'+tag+' -->'
    block=start+content+stop
    if start in page:page=page[:page.index(start)]+block+page[page.index(stop)+len(stop):]
    else:
        i=page.index(anchor)
        page=page[:i]+block+page[i:]
    file.with_suffix('.tmp').write_text(page,'utf8')
    file.with_suffix('.tmp').replace(file)
def publish():
    obj,cases,data=summarize()
    overview={}
    for row in cases:
        k=row['code']
        group={str(p):[compact(data.get((k,index(p,h)))) for h in steps] for p in phases if any((k,index(p,h)) in data for h in steps) or p==150}
        overview[k]=dict(**{n:row[n] for n in 'speed yaw lzsr extra old_abs old_drift old_sparse primary_complete complete stable screen sensitive distance_decreases'.split() if n in row},chosen=row['profile'] if row['complete'] else 150,groups=group)
    trials={(d['code'],d['attempt']):d for path,d in obj.items() if path.startswith('Pilot/')}
    comparisons=[]
    for v in cases:
        if v['extra']!=5.3 or not v['complete']:continue
        k=v['code']
        g=[trials.get((k,index(v['profile'],h)+100000000)) for h in steps]
        overview[k]['groups']['bias']=[compact(d) for d in g]
        row=dict(code=k,profile=v['profile'],yaw_deg=v['yaw'],speed_kmh=v['speed'],lzsr_mm=v['lzsr'],base_drift_m=v['drift_m'],base_travel_m=v['travel_m'],base_imbalance_N=data[k,v['attempt']]['imbalance_peak_N'],**{'split_'+str(h):status(d) for d,h in zip(g,steps)})
        row['complete']=all(status(x)=='stop' for x in g)
        if row['complete']:
            row.update(compare(g))
            last=g[-1]
            flags=sorted(set(t for d in g for t in assess(d).split('|') if t!='screened'))
            row['screen']='|'.join(flags) or 'screened'
            row.update(split_drift_m=last['drift_m'],change_m=last['drift_m']-v['drift_m'],split_max_abs_x_m=last['max_abs_x_m'],split_travel_m=last['travel_m'],split_imbalance_N=last['imbalance_peak_N'],work_ratio=last['work_ratio'],sparse=last['sparse'],left_peak_N=last['left_peak_N'],right_peak_N=last['right_peak_N'],near_max=last['near_max'])
            note=f"""同一采样设置下，0.10 ms 档最大相对横移由 {v['drift_m']:.3f} m 变为 {last['drift_m']:.3f} m，左右力差峰值由 {row['base_imbalance_N']:.0f} N 变为 {last['imbalance_peak_N']:.0f} N。"""
            note+=('三档差异较小。' if row['stable'] else '三档差异超过限值。')+('通过物理初筛。' if not flags else '仍需物理复核。')
        else:note='制动力分配对照未取得完整三档停车结果。请查看各档状态。'
        comparisons.append(row)
        overview[k]['note']=note
    if comparisons:save('Split.csv',comparisons)
    paired=[x for x in comparisons if x['complete']]
    splittext=''
    if paired:
        m=lambda name:median(x[name] for x in paired)
        splittext=f"""<p>另对额外偏心 5.3 m 的 36 组做左右制动力分配试验。固定各组入选的接触设置，沿用相同三档步长。{len(paired)} 组在试验分配下完成三档停车，{sum(d['stable'] for d in paired)} 组步长差异较小，{sum(d['stable'] and d['screen']=='screened' for d in paired)} 组同时通过两项筛查。</p>
<p>在这些完整对照中，最细档有 {sum(d['change_m']<0 for d in paired)} 组横移下降，相对横移中位数从 {m('base_drift_m'):.2f} m 变为 {m('split_drift_m'):.2f} m，左右力差峰值中位数从 {m('base_imbalance_N'):.0f} N 变为 {m('split_imbalance_N'):.0f} N。两者需要一起权衡。左增 5% 后最大绝对横坐标仍有 {max(d['split_max_abs_x_m'] for d in paired):.2f} m，其中包含初始偏心。<a href="../Reports/Dynamics/Split.csv">逐组检查分配结果</a></p>"""
    if len(comparisons)==36 and all(x['split_100']!='pending' and x['split_150']!='pending' and x['split_200']!='pending' for x in comparisons):
        splittext+='<p>对照中未取得完整三档的编号为 '+ '、'.join(x['code'] for x in comparisons if not x['complete'])+'。1213、1223、1233 三档均超时，3313、3323、3333 在 0.15 ms 档超时，3413、3423、3433 在 0.20 ms 档超时。这九组仍使用原分配作为参考，保留横移复核标记。</p>'
    ready=[v for v in cases if v['complete']]
    stable=sum(x['stable'] for x in ready)
    both=sum(x['stable'] and x['screen']=='screened' for x in ready)
    main=sum(v['primary_complete'] for v in ready)
    n=sum((k,index(150,h)) in data for k in old for h in steps)
    ok=sum(status(data.get((k,index(150,h))))=='stop' for k in old for h in steps)
    text=f'首选采样位置已得到 {n}/432 次试算记录，其中 {ok} 次达到停车与挂接筛查要求。首选位置三档均通过的有 {main} 组，改用其他固定位置后补齐 {len(ready)-main} 组。'
    if ready:
        fewer=sum(x['sparse']<x['old_sparse'] for x in ready)
        lower=sum(x['drift_m']<x['old_drift'] for x in ready)
        text+=f'在完整的 {len(ready)} 组中，{sum(x["distance_decreases"] for x in ready)} 组的停车距离差值随两次细化而减小。用最细档对照各自的原批次，{fewer} 组稀疏警告减少，{lower} 组相对横移减小。'
    numbers=f'<b>完整三档　{len(ready)} / 144</b><b>步长差异较小　{stable}</b><b>同时通过物理初筛　{both}</b><b>三档不全　{144-len(ready)}</b>'
    ui=(Path(__file__).with_name('dynamics.html')).read_text('utf8')
    ui=ui.replace('@@DATA@@',dump(overview)).replace('@@COUNTS@@',numbers).replace('@@STATUS@@',text)
    writepage(r/'Batch.html','<section id="txt">','dynamics',ui)
    writepage(r/'Batch.html','<a href="#grid">','dynlink','<a href="#dynamics">三档步长复核</a>　')
    writepage(r/'Review/START.html','<a href="#replay">','matrixlink','<a href="#matrix">矩阵与横移</a>　')
    stats=''
    if ready:
        med=lambda x,key:median(v[key] for v in x)
        stats='<div style="overflow:auto"><table><thead><tr><th>偏航</th><th>完整组数</th><th>原横移 m</th><th>新横移 m</th><th>原警告次数</th><th>新警告次数</th><th>新最大绝对横坐标 m</th></tr></thead><tbody>'
        for yaw in (0,2,4,6):
            x=[v for v in ready if v['yaw']==yaw]
            if not x:continue
            stats+=f"<tr><td>{yaw}°</td><td>{len(x)}/36</td><td>{med(x,'old_drift'):.2f}</td><td>{med(x,'drift_m'):.2f}</td><td>{med(x,'old_sparse'):g}</td><td>{med(x,'sparse'):g}</td><td>{max(v['max_abs_x_m'] for v in x):.2f}</td></tr>"
        stats+='</tbody></table></div>'
        worst=max(ready,key=lambda v:v['drift_m'])
        example=min(ready,key=lambda v:v['drift_m']-v['old_drift'])
        stats+=f"""<p>横移取相对各自初始位置的最大绝对变化。除末列取最大值外，横移与警告均取配对样本的中位数。新数据用 0.10 ms 档。{example['code']} 的相对横移从 {example['old_drift']:.2f} 降至 {example['drift_m']:.2f} m。新结果中相对横移最大的 {worst['code']} 仍有 {worst['drift_m']:.2f} m，末帧横速 {worst['vx_end']:.2f} m/s。新设置同时改变了入场条件、惯量与数值设置，无法把差值单独归因于其中一项。</p>"""
        fines=[data[(v['code'],v['attempt'])] for v in ready]
        stats+=f"""<p>这些算例中有 {sum(d['sparse']>0 for d in fines)} 组仍出现 [1027]，{sum(d['warnings'].get('9505',0)>0 for d in fines)} 组出现轮胎 [9505]。加载后钩体至最近索段质心的最大距离为 {max(v['near_max'] for v in ready):.3f} m。功比范围为 {100*min(v['work_ratio'] for v in ready):.1f}% 至 {100*max(v['work_ratio'] for v in ready):.1f}%。原始钩行程最高 {max(v['max_hook_mm'] for v in ready):.2f} mm，气弹簧超出 91.5 mm 的部分仍用限幅近似。</p>"""
    if ready:
        counts=collections.Counter(x['profile'] for x in ready)
        stats+='<p>三档完整工况按采样设置分布如下。'+ '，'.join(str(p)+' 号 '+str(counts[p])+' 组' for p in phases if counts[p])+'。复算时直接回车可用入选编号。</p>'
        stats+='<div style="overflow:auto"><table><thead><tr><th>额外偏心 m</th><th>完整组数</th><th>相对横移中位数 m</th><th>相对横移最大值 m</th><th>力差峰值中位数 N</th><th>三档任一横移超过 3 m</th></tr></thead><tbody>'
        for offset in [0,1.8,3.6,5.3]:
            a=[v for v in ready if v['extra']==offset]
            if not a:continue
            force=median(data[(v['code'],v['attempt'])]['imbalance_peak_N'] for v in a)
            stats+=f"""<tr><td>{offset}</td><td>{len(a)}/36</td><td>{med(a,'drift_m'):.2f}</td><td>{max(v['drift_m'] for v in a):.2f}</td><td>{force:.1f}</td><td>{sum('drift' in v['screen'] for v in a)}</td></tr>"""
        stats+='</tbody></table></div><p>看 1113 的 0.10 ms 曲线。入场时 X 约 −5.45 m，约 1 s 时先向跑道中心移动，随后向外偏。约 2 s 时横速为 −2.35 m/s，偏航接近 6.7°。对照 1114 可见，改为沿跑道入场后，大偏心仍会出现外偏。左右制动力差、钢索方向与轮胎侧向作用需要联合检查。</p>'
    pilots={(v['code'],v['attempt']):v for path,v in obj.items() if path.startswith('Pilot/')}
    def tablerow(k,i,scheme):
        d=pilots.get((k,i),data.get((k,i)))
        if d is None:return ''
        if not d.get('verified'):
            reason={'timeout':'超时','horizon':'到时未停车','no_load':'未加载'}.get(status(d),'未通过几何或求解复核')
            return f'<tr><td>{k}</td><td>{scheme}</td><td>{i%1000/1000:g}</td><td colspan="5">{reason}</td></tr>'
        return f"""<tr><td>{k}</td><td>{scheme}</td><td>{i%1000/1000:g}</td><td>{d['travel_m']:.3f}</td><td>{d['drift_m']:.3f}</td><td>{d['max_yaw']:.2f}</td><td>{d['left_peak_N']/1000:.2f}</td><td>{d['right_peak_N']/1000:.2f}</td></tr>"""
    hdr='<div style="overflow:auto"><table><thead><tr><th>编号</th><th>制动力分配</th><th>步长 ms</th><th>纵移 m</th><th>相对横移 m</th><th>最大绝对偏航 °</th><th>左峰值 kN</th><th>右峰值 kN</th></tr></thead><tbody>'
    foot='</tbody></table></div>'
    extra='<h3>第四步　用更小步长检查横移敏感性</h3><p>3313、3323、3333 采用 22.5 mm 回移。原三档的最大横移差异越过了 0.25 m 复核线。继续缩小最大步长至 0.075 和 0.050 ms，保留原三档结论。</p>'+hdr
    for k in ('3313','3323','3333'):
        for h in (200,150,100,75,50):extra+=tablerow(k,121225000+h,'原分配')
    extra+=foot
    fine=[data['3313',121225100],pilots.get(('3313',121225075)),pilots.get(('3313',121225050))]
    if all(v and v['verified'] for v in fine):
        diff=compare(fine)
        extra+=f"""<p>3313 最后三档两次细化的相对横移差分别为 {diff['coarse_mid_drift_m']:.3f} 和 {diff['mid_fine_drift_m']:.3f} m。按同一套差异限值，{'这三档差异较小' if diff['stable'] else '仍有指标超过限值'}。复算时可为这三个编号输入 75 或 50 微秒。</p>"""
    extra+='<h3>第五步　改变左右制动力分配能否抑制外偏</h3><p>在 DEXPRESSION3、DEXPRESSION17 中，原左右侧各自用放索距离查表，共用右侧 2.05 m 开关。对照时保持开关，用左右平均距离查原表得到 F，再设左侧 (1+b)F、右侧 (1−b)F。两侧合力为 2F，与原来分别查表的和可能略有差异。先看 1113 在 0.20 ms 下反向分配的后果，再看同向分配随速度和步长的变化。</p>'+hdr
    for k in ['1113','3113']:
        for h in steps:
            extra+=tablerow(k,121225000+h,'原分配')
            if h==200 and k=='1113':
                extra+=tablerow(k,191225200,'等分')
                extra+=tablerow(k,211225200,'左减 2.5%')
            extra+=tablerow(k,201225000+h,'左增 2.5%')
            extra+=tablerow(k,221225000+h,'左增 5%')
    extra+=foot+'<p>原分配的结果进入 144 组汇总。左增 2.5% 和 5% 是针对本模型偏心方向的定比例试验。它会改变左右峰值，不能直接套用到反向偏心，也没有验证执行机构上限和闭环稳定性。用 Dynamics.cmd 输入 1113 或 3113，选 225 号设置，最后输入 2.5 或 5 可复算对应试验，1213、1223、1233 可另选 2.5 或 5L，其余额外偏心为 5.3 m 的编号可输入 5，直接回车保留原分配。</p>'
    extra+='<details><summary>为什么 1213、1223、1233 仍需保留原分配</summary><p>相同回移与步长下，改用平均放索量查表并左增 5% 会出现积分停滞。左增 2.5% 虽能推进至 5 s，但未停车，加载后钩体与最近索段质心的距离超过百米。再恢复各侧独立放索量查表，左乘 1.05，右乘 0.95，对应复算选项 5L。保留这批失败试验便于判断分配方式和接触稳定性的关系。超时不代表一定发生物理脱钩。</p>'+hdr
    for k in ('1213','1223','1233'):
        for h in steps:
            for mode,txt in ((121,'原分配'),(201,'平均查表 +2.5%'),(221,'平均查表 +5%'),(231,'独立查表 +5%')):
                extra+=tablerow(k,mode*1000000+225000+h,txt)
    extra+=foot+'</details>'
    lesson=f"""<section id="matrix"><h2>复核　稀疏矩阵警告和横向运动</h2>
<p>先在 <a href="../Batch.html#dynamics">第 10 课的三档对照</a>选 1111，切换横移、偏航和左右制动力。再选 1113，把平均回移从 15 mm 切换到 22.5 mm，看看同一速度下，接触点位置怎样影响求解。</p>
<h3>第一步　定位矩阵分解失败的时刻</h3>
<p>在 Case.LMSMotionInfo 搜索 [1027] 和 Current simulation time。若时间持续前进，说明求解器重建符号分解后还能推进。若长时间停在同一时刻，就查该时刻的接触、初始装配与约束。记录中“超时”表示本次计算超过 480 秒或约 55 秒没有新增结果，不能把它直接解释成真实脱钩。</p>
<p>对 1114 试跑时，接触点平均回移 15 mm、段内间距 33 mm、步长上限 0.20 ms。只把 SYSTEM 的矩阵选项改成 FULL，警告由 56 变为 63 次。保留原 SPARSE 选项，仅把固定到地面的 Camera 质量及三主惯量的数值从 10⁻⁹ 调到 0.001（单位分别为 kg、kg·m²），[1602] 消失，警告减为 29 次，停车距离改变约 0.04 m。辅助体与机身相互独立。</p>
<h3>第二步　检查钢索段惯量和接触对象</h3>
<p>在求解输入检索 BODY25 到 BODY125。各段原三个主惯量均为 10⁻⁸ kg·m²。按质心局部 Z 轴沿索、段长 L = 0.30 m、半径暂取 r = 11.5 mm 的实心圆柱估算。保留每段原质量 m，令 Ixx = Iyy = m(3r² + L²)/12，Izz = mr²/2。编织索等效惯量需要用实物或供应商资料校核。</p>
<p>在相机已调整、沿跑道入场、回移 15 mm、间距 30 mm、最大步长 0.20 ms 的 3312 对照中，仅调整钢索惯量，警告由 67 降为 48 次，停车距离由 163.75 m 变为 163.85 m。警告数会随积分步数变化，不能单凭次数评价解的精度。</p>
<p>查 CONT_SPHR_EXTR1 至 10，这是钢索与钩体的接触，刚度和阻尼数值仍为 10⁸ 和 10⁵。第三张设计表的 LZSR 影响从 CONT_SPHR_EXTR12 开始的索地接触。先核对索段高度和路面位置，再解释三档结果接近的原因。只凭距离一致无法判断地面接触是否激活。</p>
<h3>第三步　分清初始偏移和拦阻期间的横移</h3>
<p>找机身的初始 X、Y 速度条件，原速度方向随偏航转动。对照试验把横向速度设成零，纵向速度设为给定速率，保留机头偏航。X.DIFF 仍为 0.15 + 1.727 × sin(偏航角 / 57.3) + 额外偏心，单位 m。打开结果核对第一帧，装配求解会带来小幅偏差。需要研究斜向着陆时应使用保留的原斜向工况。</p>
{stats}{extra}{splittext}
<p>双击根目录 Dynamics.cmd，输入四位编号，再选最大步长（微秒）与采样设置编号。默认使用本轮完整三档中的采样位置。求解输入、完整时程、日志和摘要会写入单独的 Replays 子目录。原 REPLAY.cmd 继续复现原入场条件。修正由求解输入脚本应用，直接在图形界面重新导出不会继承。建模标识与新增文件使用英文。</p>
<p><a href="../Reports/Dynamics/Runs.csv">全部试验</a>　<a href="../Reports/Dynamics/Convergence.csv">步长与物理筛查</a>　<a href="../Batch.html#dynamics">打开交互曲线</a></p></section>"""
    writepage(r/'Review/START.html','<section id="replay">','matrix',lesson)
    md=r/'README.md'
    before=md.read_text('utf8').split('## 动态复核')[0].rstrip()
    md.write_text(before+"""

## 动态复核

- 打开 [三档步长对照](Batch.html#dynamics)，结合 [矩阵与横移排查](Review/START.html#matrix) 阅读。原入场方向沿用 REPLAY.cmd。新试验用 Dynamics.cmd，初始速度沿跑道，机头偏航与偏心仍保留。
- Reports/Dynamics 下的 Convergence.csv 汇总 144 组，Split.csv 记录 36 组大偏心制动力分配对照。Runs.csv 包含试验成功与失败记录，Reference.csv 为原批次基准。Records.json.gz 保存压缩后的求解摘要和采样曲线。需要原生时程时按编号复算。
- 复算先输入编号，再输入步长上限（微秒），最后输入采样设置编号。默认按入选设置计算。大偏心工况的分配选项默认 0，输入 5 启用实验性左增右减。5L 表示按左右各自放索距离查表。试验分配没有做实机标定。
""",'utf8')
if __name__=='__main__':publish()

