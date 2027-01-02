"""从归档曲线提取同速段差异。Python 3.9+，仅用标准库。"""
from pathlib import Path
import argparse, csv, json, math, statistics, hashlib, bisect, collections
P=Path
home=P(__file__).resolve().parent
opts=argparse.ArgumentParser(description=__doc__)
opts.add_argument('--root', type=P, default=home.parent)
opts.add_argument('--out', type=P, default=home)
args=opts.parse_args()
root=args.root.resolve()
out=args.out.resolve()
out.mkdir(parents=True,exist_ok=True)
S=root/'simulink'/'08_一吨级拦阻控制'
M=root/'motion'
s13=S/'BufferMPC_1t_v1.13'
s14=S/'Sensitivity_1t_v1.14'
sources={}
def get(p):
    b=p.read_bytes()
    sources[p.relative_to(root).as_posix()]=hashlib.sha256(b).hexdigest()
    return b.decode('utf-8-sig')
def rows(p):
    return list(csv.DictReader(get(p).splitlines()))
def write(n,a):
    with (out/n).open('w',newline='',encoding='utf-8-sig') as f:
        w=csv.DictWriter(f,fieldnames=list(a[0]))
        w.writeheader()
        for r in a:w.writerow({k:round(v,8) if isinstance(v,float) else v for k,v in r.items()})
def interp(x,a,b,i):
    q=(x-a[i])/(b[i]-a[i])
    return [u+q*(v-u) for u,v in zip(a,b)]
def sample(a,t):
    assert a[0][0]-1e-7<=t<=a[-1][0]+1e-7,(a[0],t,a[-1])
    i=max(1,min(len(a)-1,bisect.bisect_left(a,[t])))
    return interp(t,a[i-1],a[i],0)
def gate(a,v):
    for i in range(1,len(a)):
        if a[i-1][2]>v>=a[i][2]:return interp(v,a[i-1],a[i],2)
    raise ValueError((v,a[0],a[-1]))
def band(a,v):
    b=gate(a,v)
    e=gate(a,1)
    assert b[0]<e[0] and e[1]>b[1]
    return b,e,e[0]-b[0],e[1]-b[1]
def thin(a):
    return a[::2]+([a[-1]] if len(a)%2==0 else [])
def brief(a):
    return [round(v,5) for v in a]
def integrate(s,m,a,b):
    # 在共同时间段上，按两组原始折点的并集精确积分分段线性速度误差平方。
    x,y=a
    u,w=b
    end=min(y[0]-x[0],w[0]-u[0])
    points=sorted({0.,end}|{p[0]-x[0] for p in s if 0<p[0]-x[0]<end}|{p[0]-u[0] for p in m if 0<p[0]-u[0]<end})
    err=[sample(s,t+x[0])[2]-sample(m,t+u[0])[2] for t in points]
    sq=sum((t1-t0)*(e0*e0+e0*e1+e1*e1)/3 for t0,t1,e0,e1 in zip(points,points[1:],err,err[1:]))
    return math.sqrt(sq/end),max(map(abs,err)),end
def cut(a,b,e):
    return [brief([p[0]-b[0],p[1]-b[1],p[2],p[3]-b[3],p[4]]) for p in [b]+[p for p in a if b[0]<p[0]<e[0]]+[e]]
def readsim(path,n):
    meta=rows(path/(n+'.csv'))
    curves=collections.defaultdict(list)
    for x in rows(path/(n+'_curves.csv')):
        curves[x['id']].append([float(x[k]) for k in ['t_s','x_m','vx_mps','y_m','psi_deg']])
    for r in meta:
        if r['crossed']!='1':continue
        a=curves[r['id']]
        assert abs(a[-1][1]-float(r['x_m']))<.001 and abs(a[0][2]-float(r['v0']))<1e-5
        if n.startswith('grid') and r['id']!='4':continue
        yield r,a
motions={}
for stage,folder,h in [('M11','Lateral',100),('M12','Uniform',200)]:
    t=get(M/folder/'Review.html').split('<script>')[-1].split(']=',1)[1]
    series=json.JSONDecoder().raw_decode(t)[0][2]
    recs=[x for x in rows(M/folder/'Runs.csv') if int(x['step_us'])==h]
    assert len(recs)==144
    for r in recs:
        k=r['code']
        a=[[t,y,vy,-x,yaw] for t,x,y,vx,vy,yaw,fl,fr in series[k+'_'+str(h)]]
        assert abs(a[-1][1]-a[0][1]-float(r['travel_m']))<.001
        assert abs(a[-1][2]-float(r['end_mps']))<.001 and r['status']=='stop'
        assert abs(a[0][3]+float(r['x0_m']))<.001
        motions[stage,k]=r,a
assert len(motions)==288
# M10与M11同档的控制输入沿用范围以及M11到M12同档的数值差别
def bystep(folder,h):
    return {r['code']:r for r in rows(M/folder/'Runs.csv') if abs(float(r['step_s'])-h*1e-6)<1e-10}
A=bystep('Audit',100);L=bystep('Lateral',100);L2=bystep('Lateral',200);U=bystep('Uniform',200)
def mt(x,k):
    if k=='T': return float(x['final_s'])-float(x['onset_s'])
    return float(x[k])
diag=[]
for code in sorted(U):
    if code[1] not in '134' or code[-1] not in '14' or code not in L2:continue
    d=dict(code=code)
    for tag,one,two in [('M11_M10_100us',L,A),('M12_M11_200us',U,L2),('M11_200_100us',L2,L)]:
        for var in ['loaded_travel_m','T','drift_m']:
            d[tag+'_'+var]=mt(one[code],var)-mt(two[code],var)
    diag.append(d)
write('motion_controls.csv',diag)
metrics=[]
lines={}
ctrl={}
for n in ['s60','c60','v60','h60','grid3','check2','check3','check4','s50','v50','grid1','check1']:
    path=s14 if n.startswith(('check','grid')) else s13
    for rr,s in readsim(path,n):
        version='v1.14' if path==s14 else 'v1.13'
        speed=int(rr['v0'])
        vgate=55 if speed==60 else 48
        e=float(rr['offset_m']);psi=int(rr['yaw0_deg'])
        label=n+'-'+rr['id']
        sb,se,st,sd=band(s,vgate)
        lines[label]=cut(s,sb,se)
        ctrl[label]=rr
        for sp in ([2,3] if speed==60 else [1]):
            for stage in ('M12','M11'):
                for lz in '123':
                    # 偏航完全相同，按实际机体初始横坐标绝对值最近匹配，不按目录的附加偏心配对。
                    choices=[(k,r,a) for (z,k),(r,a) in motions.items() if stage==z and k[0]==str(sp) and k[2]==lz and int(r['yaw_deg'])==psi]
                    code,mr,m=min(choices,key=lambda x:abs(abs(float(x[1]['x0_m']))-e))
                    mb,me,mtm,md=band(m,vgate)
                    onset=float(mr['onset_s']);ma=sample(m,onset)
                    assert mb[0]>onset
                    mass=float(mr['mass_kg'])
                    rmse,peak,end=integrate(s,m,(sb,se),(mb,me))
                    ms=stage+'-'+code+'-'+str(vgate)
                    lines[ms]=cut(m,mb,me)
                    sm=1000
                    sf=sm*(vgate**2-1)/2/sd/1000
                    mf=mass*(vgate**2-1)/2/md/1000
                    assert abs(sd/md-sm/mass*mf/sf)<1e-8
                    def drift(a,b,end):
                        return max([abs(p[3]-b[3]) for p in a if b[0]<=p[0]<=end[0]]+[abs(end[3]-b[3])])
                    sb2,se2,st2,sd2=band(thin(s),vgate)
                    mb2,me2,mt2,md2=band(thin(m),vgate)
                    r=dict(sim=label,version=version,policy=rr['policy'],motion=stage,code=code,lzsr_mm=int(mr['LZSR_mm']),sim_v0=s[0][2],motion_v0=m[0][2],sim_e_m=e,motion_e_m=m[0][3],initial_yaw_deg=psi,sim_kg=sm,motion_kg=mass,
                    gate_mps=vgate,sim_m=sd,motion_m=md,delta_m=sd-md,err_m_pct=100*(sd-md)/md,sim_s=st,motion_s=mtm,delta_s=st-mtm,err_s_pct=100*(st-mtm)/mtm,
                    speed_rmse_mps=rmse,peak_speed_diff_mps=peak,overlap_s=end,sim_net_kN=sf,motion_net_kN=mf,
                    sim_gate_t=sb[0],motion_gate_t=mb[0],sim_gate_y=sb[3],motion_gate_y=mb[3],sim_gate_yaw=sb[4],motion_gate_yaw=mb[4],
                    sim_drift=drift(s,sb,se),motion_drift=drift(m,mb,me),sim_end_y=se[3],motion_end_y=me[3],sim_end_yaw=se[4],motion_end_yaw=me[4],
                    sim_native_m=float(rr['x_m']),motion_total_m=float(mr['travel_m']),motion_onset_s=onset,motion_loaded_m=float(mr['loaded_travel_m']),motion_onset_v=ma[2],motion_onset_y=ma[3],motion_onset_yaw=ma[4],
                    sim_native_s=float(rr['t_s']),motion_total_s=float(mr['final_s']),motion_loaded_s=float(mr['final_s'])-onset,
                    thin_shift_m=(sd2-md2)-(sd-md),thin_shift_s=(st2-mt2)-(st-mtm),
                    sim_step_ms=float(rr['step_s'])*1000,motion_step_ms=float(mr['step_s'])*1000,sim_limit_Nm=int(rr.get('Mlimit',800)),sim_limit_kN=float(rr['tLimit'])/1000,sim_limit_m=int(rr['xLimit']),
                    sim_curve=(path/(n+'_curves.csv')).relative_to(root).as_posix(),motion_curve='motion/'+('Uniform' if stage=='M12' else 'Lateral')+'/Review.html')
                    metrics.append(r)
assert all(abs(float(ctrl[x]['x_m'])-float(ctrl[y]['x_m']))<1e-6 for x,y in [('grid3-4','v60-3'),('grid1-4','v50-3')])
for k,v in lines.items():
    assert abs(v[0][1])<1e-7 and abs(v[-1][2]-1)<1e-5 and all(a[0]<=b[0] for a,b in zip(v,v[1:]))
write('pairs.csv',metrics)
main=[x for x in metrics if x['motion']=='M12' and x['code'][0]=='2' and x['sim'] in ('s60-1','v60-6','v60-3')]
assert len(main)==9
write('main9.csv',sorted(main,key=lambda x:x['code']))
curves=[]
for r in sorted(main,key=lambda x:x['code']):
    a=lines[r['sim']]
    b=lines[r['motion']+'-'+r['code']+'-55']
    end=min(a[-1][0],b[-1][0])
    for t in [i*.04 for i in range(math.ceil(end/.04))]+[end]:
        v=sample(a,t);w=sample(b,t)
        curves.append(dict(sim=r['sim'],code=r['code'],elapsed_s=t,sim_v_mps=v[2],motion_v_mps=w[2],delta_v_mps=v[2]-w[2],
                           sim_distance_m=v[1],motion_distance_m=w[1],sim_left_delta_m=v[3],motion_left_delta_m=w[3],
                           sim_yaw_deg=v[4],motion_yaw_deg=w[4]))
write('aligned40ms.csv',curves)
def reduced(a):
    return {k:round(v,6) if isinstance(v,float) else v for k,v in a.items()}
write('source_index.csv',[dict(file=k,sha256=v) for k,v in sorted(sources.items())])
payload={'R':[reduced(x) for x in metrics],'L':lines,'D':[reduced(x) for x in diag]}
ht=home/'view.template'
if ht.exists():
    html=ht.read_text(encoding='utf-8').replace('/*DATA*/',json.dumps(payload,ensure_ascii=False,separators=(',',':'),allow_nan=False))
    (out/'index.html').write_text(html,encoding='utf-8')
print(len(metrics),'pairs',len(lines),'traces',len(diag),'controls')
for x in metrics:
    if x['lzsr_mm']==5 and x['motion']=='M12' and x['code'][0]=='2' and x['sim'] in ('s60-1','c60-2','v60-3','v60-6','v60-9','v60-12','check3-1','check2-1','h60-1'):
        print(' '.join(str(round(x[k],4)) if isinstance(x[k],float) else str(x[k]) for k in 'sim code sim_m motion_m err_m_pct sim_s motion_s err_s_pct speed_rmse_mps sim_net_kN motion_net_kN sim_drift motion_drift sim_gate_yaw motion_gate_yaw'.split()))
