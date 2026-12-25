from pathlib import Path
import struct,re,json,math,csv,hashlib
import os
os.chdir(Path(__file__).resolve().parent)
def read(name):
 f=Path('Study/Models/analysis1/AnalysisCase.5') if name=='CAD' else Path(name,'Case')
 p=lambda ext: Path(str(f)+'.LMSMotion'+ext)
 info=p('Info').read_text('gbk',errors='replace')
 assert 'Final integrator statistics' in info and 'Execution halted by stop element "Stop.1"' in info
 s=p('SolverInput').read_bytes().splitlines()
 masses={int(l.split()[1][5:]):float(s[j+5][:20]) for j,l in enumerate(s) if l.startswith(b'BODY     EBODY')}
 mass=sum(masses[i] for i in range(2,25) if i not in (3,20))
 with p('Results').open('rb') as h:
  b,m,n=struct.unpack_from('<iii',h.read(136),124)
  assert m==-1 and p('Results').stat().st_size==7760+80*b+70000*n
  h.seek(-n*70000,2)
  data=[]
  for i in range(n):
   raw=h.read(70000)
   row=[struct.unpack_from('<f',raw,k*4)[0] for k in [0,140,141,147,148,17362,17363,17376,17377,261,461,661,17364,17378,17372,260,460,660]]
   assert all(map(math.isfinite,row)) and (not i or row[0]>data[-1][0])
   data.append(row)
 a,z=data[0],data[-1]
 work=sum(.5*((x[5]+y[5])*(y[6]-x[6])+(x[7]+y[7])*(y[8]-x[8])) for x,y in zip(data,data[1:]))
 ke=mass*(a[3]**2+a[4]**2)/2
 after=[v for v in data if min(v[9:12])>90]
 first=next(v for v in data if v[11]>90)
 ans=dict(case=name,frames=n,t=float(re.findall('Current time + = *([0-9.]+)',info)[-1]),mass=mass,Y0=a[2],Y=z[2],travel=z[2]-a[2],noseMax=max(v[11] for v in data),cross=first[0],crossVy=first[4],speed0=a[4],speed=z[4],peakX=max(abs(q)for v in data for q in v[15:]),minCompressionAfter=min(min(v[12:15]) for v in after),maxCompressionAfter=max(max(v[12:15]) for v in after),brakeWork=work,kinetic=ke,ratio=work/ke,sparse=info.count('Warning from Sparse'),peakL=max(v[5] for v in data),peakR=max(v[7] for v in data),maxY=max(max(v[9:12])for v in data))
 return {k:round(v,7) if isinstance(v,float) else v for k,v in ans.items()}
if __name__=='__main__':
 results=[]
 for key in ['Base','Long','Fine','Flat']:
  try:results.append(read(key));print(results[-1])
  except (FileNotFoundError,AssertionError):print('pending',key)
 with open('ReplayResults.csv','w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=list(results[0]));w.writeheader();w.writerows(results)
