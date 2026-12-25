"""Validate Motion results using the matching 13.3 layout for this model only."""
from pathlib import Path
import re,struct,json,math,hashlib,bisect,csv,sys,collections
base=Path(__file__).resolve().parent.parent
fields='t_s x_m y_m z_m Vy_mps Llz_N Ldis_m Rlz_N Rdis_m hook_raw_mm spring_N cableY_m'.split()
def read(f):
    job=json.loads(f.read_text())
    p=f.parent
    raw=(p/'Case.LMSMotionSolverInput').read_bytes()
    assert hashlib.sha256(raw).hexdigest()==job['deck_sha']
    info=(p/'Case.LMSMotionInfo').read_text('gbk',errors='replace')
    s=raw.decode('gbk',errors='replace').splitlines()
    mm={x.split()[1]:s[i+2].strip() for i,x in enumerate(s) if x.startswith('NAMEMAP ')}
    assert mm['BODY4']=='Jishen' and mm['BODY75']=='LZS/cable1_051'
    assert [mm['EXPRESSION'+str(i)] for i in (1,3,4,17,18,49,50)]==['Jishen_Vy','LlzForce','LlzsDis','RlzForce','RlzsDis','LZG/bufferdis2','LZG/tanhuangli']
    ix=next(i for i,x in enumerate(s) if x.startswith('CURVE    ESPLINE_CURVE1 '))
    vals=[float(x[j:j+20]) for x in s[ix+4:ix+504] for j in range(0,80,20)]
    X,F=vals[::2],vals[1::2]
    def approx(x):
        j=bisect.bisect_right(X,x)
        if not 0<j<len(X):return None
        return F[j-1]+(F[j]-F[j-1])*(x-X[j-1])/(X[j]-X[j-1])
    binfile=p/'Case.LMSMotionResults'
    assert 'Final integrator statistics' in info and not re.search('ERRCOD|Run aborted',info)
    rows=[];err=0;bad=0
    with binfile.open('rb') as h:
        b=h.read(136)
        blocks,marker,n=struct.unpack_from('<iii',b,124)
        assert marker==-1 and b[104:111]==b'DYNAMIC' and 1<=n<=5020
        start=binfile.stat().st_size-70000*n
        assert start==7760+80*blocks
        h.seek(start)
        for i in range(n):
            buf=h.read(70000)
            row=[struct.unpack_from('<f',buf,4*j)[0] for j in [0,140,141,142,17360,17362,17363,17376,17377,17408,17409,2941]]
            row[9]*=1000
            assert all(map(math.isfinite,row)) and (not rows or row[0]>rows[-1][0])
            assert abs(row[4]-struct.unpack_from('<f',buf,148*4)[0])<.01
            assert abs(math.hypot(*struct.unpack_from('<4f',buf,143*4))-1)<.002
            for j in (5,7):
                expected=approx(row[j+1]) if row[8]>2.05 else 0
                if expected is None:bad+=1
                elif abs(row[8]-2.05)>1e-5:err=max(err,abs(row[j]-expected))
            rows.append(row)
    a,z=rows[0],rows[-1]
    assert abs(z[0]-job['final_s'])<2e-5
    if job['stop']:
        assert abs(float(re.search('Triggering value +?= +?(\\S+)',info)[1])-z[4])<.001
    else:assert abs(z[0]-5)<.001
    active=next((i for i,x in enumerate(rows) if x[5]>1 and x[7]>1),None)
    moving=job['speed_kmh']>0
    status=('zero' if not moving else 'no_load' if active is None else 'stop' if job['stop'] and z[4]<=1.01 and z[11]-a[11]>10 else 'horizon' if not job['stop'] else 'review')
    sparse_times=[float(x) for x in re.findall(r'\[1027\][^\[]*?Current simulation time\s*=\s*([^\s]+)',info)]
    assert abs(a[1]+job['icX_m'])<.01
    high=[x for x in rows if x[9]>=91.5]
    check=dict(status=status,frames=n,start_mps=a[4],end_mps=z[4],travel_m=z[2]-a[2],
        onset_s=rows[active][0] if active is not None else None,loaded_travel_m=z[2]-rows[active][2] if active is not None else None,
        max_abs_x_m=max(abs(x[1]) for x in rows),delta_x_m=z[1]-a[1],x0_m=a[1],end_x_m=z[1],
        cable_travel_m=z[11]-a[11],left_peak_N=max(x[5] for x in rows),right_peak_N=max(x[7] for x in rows),
        imbalance_peak_N=max(abs(x[5]-x[7]) for x in rows),max_hook_mm=max(x[9] for x in rows),hook_peak_N=max(x[10] for x in rows),
        capped_frames=len(high),cap_error_N=max([abs(x[10]-2500) for x in high] or [0]),
        force_check_N=err,brake_table_out=bad,sparse_before_1s=sum(t<1 for t in sparse_times),sparse_1to3s=sum(1<=t<3 for t in sparse_times),
        sparse_after_3s=sum(t>=3 for t in sparse_times),sparse_last=max(sparse_times,default=None),solver_path=str(p.relative_to(base).as_posix()))
    job.update(check)
    with (p/'channels.csv').open('w',newline='') as h:
        w=csv.writer(h);w.writerow(fields);w.writerows(rows)
    (p/'audit.json').write_text(json.dumps(job,indent=2))
    return job
def refresh():
    outcomes={}
    errors=[]
    for f in sorted((base/'Cases').rglob('job.json')):
        try:
            d=json.loads(f.read_text())
            if not d.get('finished'):continue
            cache=f.with_name('audit.json')
            if not cache.exists() or cache.stat().st_mtime<Path(__file__).stat().st_mtime:
                j=read(f)
            else:j=json.loads(cache.read_text())
            outcomes.setdefault(j['id'],j)
        except Exception as exc:
            import traceback
            errors.append((str(f),repr(exc),traceback.format_exc()[-350:]))
    (base/'audit_errors.json').write_text(json.dumps(errors,indent=1))
    print('outcomes',len(outcomes),collections.Counter(x['status'] for x in outcomes.values()),'errors',len(errors),errors[:2])
    if outcomes:
        with (base/'metrics.csv').open('w',newline='',encoding='utf-8-sig') as h:
            w=csv.DictWriter(h,fieldnames=list(next(iter(outcomes.values()))));w.writeheader();w.writerows(outcomes.values())
    return outcomes
if __name__=='__main__':refresh()

