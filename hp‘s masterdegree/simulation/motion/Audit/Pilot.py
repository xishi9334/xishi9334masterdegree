import Sweep as q
from Sweep import *
def pilot(f,i,p):
 a=q.prepare(f,i,p)
 deck=p/'Case.LMSMotionSolverInput'
 s=deck.read_bytes().splitlines()
 v=p.name[4:]
 if v in ('1','2'):
  s[6516]=s[6516].replace(b'BANDED    ',b'HARWELL   ' if v=='1' else b'ITERATIVE ')
 if v=='3':
  s[6517]=s[6517][:40]+b.num(.0001)+s[6517][60:]
 if v=='4':
  lines=f.read_bytes().splitlines()
  orig={x.split()[1]:lines[j+5] for j,x in enumerate(lines) if x.startswith(b'BODY     EBODY')}
  for j,x in enumerate(s):
   if x.startswith(b'BODY     EBODY') and 25<=int(x.split()[1][5:])<=125:s[j+5]=orig[x.split()[1]]
 if v=='5':
  s[6517]=s[6517][:20]+b.num(.0001)+s[6517][40:]
 assert all(len(x)==80 for x in s)
 deck.write_bytes(b'\r\n'.join(s)+b'\r\n')
 a.update(deck_sha=hashlib.sha256(deck.read_bytes()).hexdigest())
 return a
