"""Conservative screening of independent Motion runs. No interpolation of missing runs."""
from pathlib import Path
import csv,collections,json,gzip,io,hashlib,zipfile,re,statistics,math,sys
r=Path(r'D:\masterdegree\simulation\motion\1T_UAV_192')
root=r/'Reports/Dynamics'
def read(f):return list(csv.DictReader(f.open(encoding='utf-8-sig')))
old={d['code']:d for d in read(r/'Reports/current192.csv') if d['status']=='stop'}
assert len(old)==144
def save(name,rows):
    f=root/name
    with f.with_suffix('.tmp').open('w',newline='',encoding='utf-8-sig') as g:
        w=csv.DictWriter(g,fieldnames=list(dict.fromkeys(k for x in rows for k in x)))
        w.writeheader();w.writerows(rows)
    f.with_suffix('.tmp').replace(f)
def dump(x):return json.dumps(x,ensure_ascii=False,allow_nan=False,separators=(',',':'))
def baseline(k,d):
    file=r/d['path']
    if file.suffix=='.zip':
        with zipfile.ZipFile(file) as z:
            rows=list(csv.DictReader(io.StringIO(z.read('trace.csv').decode())))
            col='X_m'
    else:
        rows=read(file/'channels.csv');col='x_m'
    v=[float(x[col]) for x in rows]
    assert abs(max(map(abs,v))-float(d['max_abs_x_m']))<.001,k
    return dict(old_x0=v[0],old_end=v[-1],old_drift=max(abs(x-v[0]) for x in v),old_abs=float(d['max_abs_x_m']),old_sparse=int(d['sparse']),old_travel=float(d['travel_m']),old_step_ms=float(d['step_s'])*1000)
def collectold():
    f=root/'Reference.csv'
    if not f.exists():
        save('Reference.csv',[dict(code=k,**baseline(k,d)) for k,d in old.items()])
    return {d['code']:{k:float(v) for k,v in d.items() if k!='code'} for d in read(f)}
def status(d):
    if d is None:return 'pending'
    if d.get('issue') or d.get('error'):return 'error'
    if d.get('timeout'):return 'timeout'
    if not d['finished']:return 'failed'
    if d['verified']:return 'stop'
    if d['status']=='stop':return 'check'
    return d['status']
def assess(d):
    if status(d)!='stop':return ''
    notes=[]
    if abs(d['yaw0']-d['yaw_deg'])>.05 or abs(d['vx0'])>.01 or abs(math.hypot(d['vx0'],d['vy0'])/(d['speed_kmh']/3.6)-1)>.001:notes.append('initial')
    if not .7<=d['work_ratio']<=1.05:notes.append('work')
    if d['warnings'].get('9505'):notes.append('tire')
    if abs(d['vx_end'])>.5:notes.append('vx')
    if d['drift_m']>3:notes.append('drift')
    if d['near_max']>.2:notes.append('gap')
    return '|'.join(notes) or 'screened'
def compare(a):
    coarse,mid,fine=a
    def rel(name,x,y):return abs(x[name]-y[name])*100/abs(y[name])
    def pair(x,y):
        return [rel('travel_m',x,y),rel('final_s',x,y),max(rel(k,x,y) for k in ('left_peak_N','right_peak_N')),abs(x['drift_m']-y['drift_m']),abs(x['yaw_end']-y['yaw_end']),abs(x['work_ratio']-y['work_ratio'])*100]
    limits=[1,1,2,.25,.5,2]
    u=pair(coarse,mid);v=pair(mid,fine);w=pair(coarse,fine)
    fields=['travel_pct','time_pct','force_pct','drift_m','yaw_deg','work_pp']
    c={key+'_'+n:round(val,7) for key,m in [('coarse_mid',u),('mid_fine',v),('coarse_fine',w)] for n,val in zip(fields,m)}
    c['sensitive']='|'.join(k for k,lim,x,y,z in zip(fields,limits,u,v,w) if max(x,y,z)>lim)
    c['stable']=not c['sensitive']
    c['distance_decreases']=abs(mid['travel_m']-fine['travel_m'])<abs(coarse['travel_m']-mid['travel_m'])
    c['monotone_distance']=(mid['travel_m']-fine['travel_m'])*(coarse['travel_m']-mid['travel_m'])>=0
    return c
steps=(200,150,100)
phases=(150,225,0,75,265,40,350)
def index(p,h):return 121000000+p*1000+h
def records():
    f=root/'Records.json.gz'
    if f.exists():
        with gzip.open(f,'rt') as h:obj=json.load(h)
    else:obj={}
    for t in root.rglob('*.json'):
        if not t.parent.name.isdigit():continue
        obj[t.relative_to(root).as_posix()]=json.loads(t.read_text())
    return obj
def summarize():
    obj=records()
    base=collectold()
    data={(d['code'],d['attempt']):d for name,d in obj.items() if name.startswith('Study/')}
    cases=[]
    for k,v in old.items():
        def group(p):return [data.get((k,index(p,h))) for h in steps]
        groups={p:group(p) for p in phases}
        complete=[p for p,a in groups.items() if all(status(x)=='stop' for x in a)]
        phase=complete[0] if complete else 150
        a=groups[phase]
        row=dict(code=k,speed=int(v['speed_kmh']),yaw=int(v['yaw_deg']),lzsr=int(v['LZSR_mm']),extra=float(v['extra_m']),**base[k])
        row.update(primary_complete=150 in complete,complete=bool(complete),shift=a[-1]['shift_mm'] if complete else None,pitch=a[-1]['pitch_mm'] if complete else None,profile=phase if complete else None,stable=False,screen='',**{'primary_'+str(h):status(d) for h,d in zip(steps,groups[150])})
        if complete:
            row.update(compare(a))
            flags=sorted(set(t for d in a for t in assess(d).split('|') if t!='screened'))
            row.update(screen='|'.join(flags) or 'screened')
            d=a[-1]
            row.update({key:d[key] for key in 'attempt sparse travel_m final_s near_max max_abs_x_m drift_m end_x_m vx0 vx_end yaw_end left_peak_N right_peak_N work_ratio max_hook_mm'.split()})
        cases.append(row)
    trials=[]
    for name,d in sorted(obj.items()):
        assert name.endswith('/'+d['code']+'.json')
        v={k:w for k,w in d.items() if k not in ['series','tail','warnings','q0','q_end','solver_path','pid','ic_ok','issue','error']}
        v.update(set='Study' if name.startswith('Study/') else 'Pilot',outcome=status(d),warn9505=d.get('warnings',{}).get('9505',0),warn1602=d.get('warnings',{}).get('1602',0))
        vals=re.findall(r'Current simulation time\s*=\s*(\S+)',d.get('tail',''))
        if vals:v.update(last_warning_s=vals[-1])
        trials.append(v)
    save('Runs.csv',trials)
    save('Convergence.csv',cases)
    print('runs',len(data),'main',sum((k,index(150,h)) in data for k in old for h in steps),'primary',sum(x['primary_complete'] for x in cases),'complete',sum(x['complete'] for x in cases),'stable',sum(x['stable'] for x in cases),'both',sum(x['stable'] and x['screen']=='screened' for x in cases),flush=True)
    return obj,cases,data
if __name__=='__main__':summarize()

