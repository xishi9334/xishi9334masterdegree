"""Reduce exported Maxwell transient reports. Python 3.10+, standard library."""
import math,json,csv,re,bisect,itertools,sys
from pathlib import Path
base=Path(__file__).resolve().parent
out=base/'map'
out.mkdir(exist_ok=True)
G=[.85,1.0]; I=[0,8,16,24]; N=[0,300,1000,1500,1900]
def save(file,rows):
    with (out/file).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]))
        w.writeheader();w.writerows(rows)
def read(d,k):
    with (d/f'AD5090_{k}.csv').open(encoding='utf-8-sig') as f:
        reader=csv.reader(f);head=next(reader)
        scale={'ns':1e-6,'us':.001,'ms':1,'s':1000,'rpm':1,'mA':.001,'A':1,'kA':1000,'NewtonMeter':1,'mNewtonMeter':.001,'N*m':1,'W':1,'mW':.001,'kW':1000,'V':1,'mV':.001,'kV':1000}
        factors=[scale[re.search(r'\[([^\]]+)\]',s)[1]] for s in head]
        rows=[[float(x)*m for x,m in zip(r,factors,strict=True)] for r in reader if r]
    assert all(math.isfinite(x) for r in rows for x in r)
    return list(zip(*rows))
def window(x,y,l,r):
    def at(v):
        j=max(1,min(len(x)-1,bisect.bisect_left(x,v)))
        return y[j-1]+(y[j]-y[j-1])*(v-x[j-1])/(x[j]-x[j-1])
    pts=[(l,at(l))]+[(u,v) for u,v in zip(x,y) if l<u<r]+[(r,at(r))]
    return sum((b-a)*(v+w)*.5 for (a,v),(b,w) in zip(pts,pts[1:]))/(r-l)
def process(d):
    p=json.loads((d/'params.json').read_text(encoding='utf-8-sig'))
    assert p['sector'] and p['WorkingFace']==p['GapFaces']==10 and p['turns']==350 and p['sigma']==3500000
    _,gap,n,mesh,dt=p['cases'][0];dc=p['voltage']
    t,a,b=read(d,'Torque')
    x,i=read(d,'Current');u,r,s=read(d,'Speed');v,loss=read(d,'Loss')
    assert t==x==u==v and max(abs(h-n) for h in r+s)<1e-4
    T=15000/n;end=t[-1]
    assert abs(end-p['stage_ms'])<1e-4 and end>=2*T-1e-6 and max(abs(j-k-dt) for j,k in zip(t[1:],t))<1e-4
    def avg(y,cycle=0):return window(t,y,end-(cycle+1)*T,end-cycle*T)
    torque=[-j-k for j,k in zip(a,b)]
    m=avg(torque);prev=avg(torque,1);power=m*n*math.pi/30
    assert m>0
    if not dc:assert max(abs(h-p['amps']) for h in i)<1e-4
    row=dict(gap_mm=gap,branch_A=avg(i)/4 if dc else p['amps'],rpm=n,Nm=m,kind='voltage' if dc else 'current',case=d.name,
             dt_ms=dt,start_ms=end-T,end_ms=end,prev_Nm=prev,delta_pct=100*(m-prev)/prev,disc0_Nm=-avg(a),disc1_Nm=-avg(b),
             shaft_kW=power/1000,solid_kW=avg(loss)/1000,balance_pct=100*(avg(loss)/power-1),
             I_min_A=min(i),I_max_A=max(i),I_end_A=i[-1],I_mean_A=avg(i),I_prev_A=avg(i,1))
    if dc:save('voltage_trace.csv',[dict(ms=h,total_A=c,branch_A=c/4,Nm=k,loss_W=l) for h,c,k,l in zip(t,i,torque,loss)])
    return row
def main():
    cases={};volts=[]
    for d in sorted(base.glob('*_20*')):
        if not (d/'AD5090_Speed.csv').exists() or 'Normal completion of simulation' not in (d/'batch.log').read_text(errors='ignore'):continue
        row=process(d)
        if d.name.startswith("Holdout_"):save("holdout.csv",[row])
        elif row["kind"]=="voltage":volts.append(row)
        else:cases[row['gap_mm'],row['branch_A'],row['rpm']]=row
    if volts:save('voltage.csv',volts)
    rows=[cases[k] for k in sorted(cases)]
    if rows:save('checks.csv',rows)
    print('Complete current nodes',len(rows),'of 24, voltage cases',len(volts))
    if len(rows)!=24:return
    grid={k:v['Nm'] for k,v in cases.items()}
    data=[]
    for g,i,n in itertools.product(G,I,N):
        k=g,i,n
        if not i or not n:grid[k]=0.
        data.append(dict(gap_mm=g,branch_A=i,rpm=n,Nm=grid[k],origin=cases[k]['case'] if k in cases else 'analytical_zero',total_A=4*i,dc_duty20=i/24,Cu_W20=4*i*i))
    save('nodes.csv',data)
    for g in G:save(f'g{int(100*g)}.csv',[{'branch_A':i,**{str(n):grid[g,i,n] for n in N}} for i in I])
    obj=dict(gap_mm=G,branch_A=I,rpm=N,Nm=[[[grid[g,i,n] for n in N] for i in I] for g in G],order=['gap_mm','branch_A','rpm'],checks=rows,voltage=volts)
    (out/'table.json').write_text(json.dumps(obj,indent=2))
    (out/'table.js').write_text('window.brake='+json.dumps(obj)+';\n')
if __name__=='__main__':main()
