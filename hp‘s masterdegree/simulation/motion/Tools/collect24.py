from full24 import *
import statistics,zipfile,io,collections
review=root/'Review'
folder=review/'Full'
def table(p):return {d['code']:d for d in csv.DictReader(p.open(encoding='utf-8-sig'))}
def save(p,ds):
    with p.open('w',encoding='utf-8-sig',newline='') as h:
        w=csv.DictWriter(h,fieldnames=list(dict.fromkeys(k for d in ds for k in d)))
        w.writeheader();w.writerows(ds)
def checked(k,d):
    p=folder/k/str(d['attempt'])
    payload={f.name[:-3]:gzip.decompress(f.read_bytes()) for f in p.glob('*.gz')}
    raw=payload['Case.LMSMotionSolverInput']
    assert hashlib.sha256(raw).hexdigest()==d['deck_sha']
    log=payload['Case.LMSMotionInfo']
    assert b'ERRCOD' not in log and b'Final integrator statistics' in log and b'Execution halted by stop element "Stop.1"' in log
    ref=(root/rows[k]['solver_path']/'Case.LMSMotionSolverInput').read_bytes().splitlines()
    a=raw.splitlines()
    assert len(a)==len(ref)
    for n in range(638,658,2):
        j=next(j for j,x in enumerate(a) if x.startswith(f'HIEROBJ  EHIEROBJECT{n} '.encode()))+5
        assert abs(float(ref[j][40:60])-float(a[j][40:60])-offset(d['attempt'],float(ref[j][40:60])))<1e-10
        ref[j]=ref[j][:40]+a[j][40:60]+ref[j][60:]
    assert float(a[6517][:20])==d['step_s'] and float(a[6517][40:60])==.001
    ref[6517]=a[6517][:20]+ref[6517][20:40]+a[6517][40:60]+ref[6517][60:]
    assert a==ref and d['verified'] and d['status']=='stop' and d['stop'] and d['exit']==0
    trace=list(csv.DictReader(io.StringIO(payload['trace.csv'].decode())))
    assert d['frames']==len(trace) and all(float(u['t_s'])<float(v['t_s']) for u,v in zip(trace,trace[1:]))
    assert 0<=float(trace[-1]['Vy_mps'])<=1.01 and abs(d['final_s']-float(trace[-1]['t_s']))<1e-5
    post=[x for x in trace if float(x['t_s'])>=d['onset_s']-1e-6]
    assert post and max(float(x['near_m']) for x in post)<.5 and max(float(x['gap_m']) for x in post)<.5
    d.update(tire9505=log.count(b'[9505]'),road1496=log.count(b'[1496]'),solver_path='Review/Full/'+k+'.zip')
    payload['summary.json']=json.dumps(d,indent=1).encode()
    target=folder/(k+'.zip')
    with zipfile.ZipFile(target.with_suffix('.tmp'),'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
        for name,buf in payload.items():z.writestr(name,buf)
    with zipfile.ZipFile(target.with_suffix('.tmp')) as z:
        assert all(z.read(name)==buf for name,buf in payload.items())
    target.with_suffix('.tmp').replace(target)
    return d
def collect():
    allruns=[json.loads(f.read_text()) for f in sorted(folder.glob('*/*/summary.json'))]
    for x in allruns:x.setdefault('pitch_mm',pitch(x['attempt'])*1000)
    bycase={k:{x['attempt']:x for x in allruns if x['code']==k and x.get('verified')} for k in codes}
    pools={k[:2]+k[3] for k in codes}
    chosen={}
    for g in sorted(pools):
        ids=[k for k in codes if k[:2]+k[3]==g]
        assert len(ids)==3
        common=set.intersection(*(set(bycase[k]) for k in ids))
        print(g,common,flush=True)
        if not common:continue
        index=min(common,key=lambda i:(i!=225250,i!=150200,i!=75100,i!=350200,i))
        for k in ids:chosen[k]=checked(k,dict(bycase[k][index]))
    print('verified',len(chosen))
    if len(chosen)!=24:return
    assert len({x['deck_sha'] for x in chosen.values()})==24
    tests=[]
    for x in allruns:
        d={k:x.get(k) for k in 'code attempt step_s shift_mm pitch_mm final_s status verified onset_s end_mps first_gap gap_end near_max sparse hookwarn exit timeout deck_sha'.split()}
        if not d['status']:d['status']='timeout' if d['timeout'] else 'error'
        d['selected']=x['attempt']==chosen[x['code']]['attempt']
        tests.append(d)
    save(folder/'trials.csv',tests)
    save(folder/'verified.csv',list(chosen.values()))
    initial=table(review/'baseline.csv')
    result=[]
    for k,x in chosen.items():
        before=initial[k]
        result.append(dict(code=k,initial=rows[k]['status'],speed_kmh=x['speed_kmh'],yaw_deg=x['yaw_deg'],LZSR_mm=x['LZSR_mm'],extra_m=x['extra_m'],
            before_end_mps=before['vy_end'],before_gap_m=before['gap_end'],before_gap_start_s=before['first_persistent_gap_s'],before_right_max_m=before['right_dist_max'],
            shift_mm=x['shift_mm'],pitch_mm=x['pitch_mm'],max_step_ms=x['step_s']*1000,onset_s=x['onset_s'],stop_s=x['final_s'],travel_m=x['travel_m'],loaded_travel_m=x['loaded_travel_m'],end_mps=x['end_mps'],
            max_nearest_m=x['near_max'],end_gap_m=x['gap_end'],left_peak_N=x['left_peak_N'],right_peak_N=x['right_peak_N'],imbalance_N=x['imbalance_peak_N'],sparse=x['sparse'],hookwarn=x['hookwarn'],tire9505=x['tire9505'],file=x['solver_path']))
    save(folder/'compare.csv',result)
    earlier=table(review/'selected.csv')
    out=[]
    for k,v in rows.items():
        d=chosen.get(k,earlier.get(k,v))
        entry={n:d.get(n) for n in 'code speed_kmh yaw_deg LZSR_mm extra_m icX_m status step_s final_s onset_s travel_m loaded_travel_m end_mps max_abs_x_m left_peak_N right_peak_N imbalance_peak_N max_hook_mm sparse hookwarn deck_sha'.split()}
        entry.update(source='full24' if k in chosen else 'review21' if k in earlier else 'initial',before=v['status'],shift_mm=d.get('shift_mm',float(d.get('shift_m',0))*1000),
            pitch_mm=d.get('pitch_mm',30),path=('Review/' if k in earlier else '')+d['solver_path'])
        out.append(entry)
    assert collections.Counter(x['status'] for x in out)=={'stop':144,'zero':48}
    save(root/'Reports/current192.csv',out)
    print('latest',collections.Counter(x['source'] for x in out))
if __name__=='__main__':collect()
