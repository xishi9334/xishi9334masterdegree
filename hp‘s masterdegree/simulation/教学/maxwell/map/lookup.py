"""One retarder. Magnitude in N m. Python 3.10+. No extrapolation."""
import json,math,itertools
from pathlib import Path
def table():return json.loads(Path(__file__).with_name('table.json').read_text())
def bracket(axis,x):
    if not axis[0]<=x<=axis[-1]:raise ValueError(f'{x} outside [{axis[0]}, {axis[-1]}]')
    if x in axis:return [(axis.index(x),1)]
    j=next(j for j,v in enumerate(axis) if v>x);w=(x-axis[j-1])/(axis[j]-axis[j-1])
    return [(j-1,1-w),(j,w)]
def lookup(branch_A,rpm,gap_mm,temperature_C=20):
    t=table()
    if not math.isfinite(temperature_C) or not -40<=temperature_C<=180:raise ValueError('temperature outside resistance estimate range')
    duty=branch_A*(1+.00393*(temperature_C-20))/24
    m=0
    for (g,a),(i,b),(n,c) in itertools.product(*(bracket(t[k],v) for k,v in zip(t['order'],(gap_mm,branch_A,rpm)))):
        m+=a*b*c*t['Nm'][g][i][n]
    return dict(Nm=m,shaft_kW=m*rpm*math.pi/30000,dc_duty=duty,copper_W=4*branch_A*duty*24,resistive_margin_V=24*(1-duty),dc_limit_exceeded=duty>1)
if __name__=='__main__':
    import argparse
    p=argparse.ArgumentParser()
    for k in ['branch_A','rpm','gap_mm']:p.add_argument(k,type=float)
    p.add_argument('--temperature_C',type=float,default=20)
    print(json.dumps(lookup(**vars(p.parse_args())),indent=2))
