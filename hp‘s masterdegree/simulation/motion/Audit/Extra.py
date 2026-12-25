from Alternative import *
import ExtraExtract,ExtraPower
def update(f,i,p):
 d=prepare(f,i,p)
 if i%1000==200:
  path=p/'Case.LMSMotionSolverInput';s=path.read_bytes().splitlines()
  assert float(s[6506][60:])==.001
  s[6506]=s[6506][:60]+b.num(.0005)
  raw=b'\r\n'.join(s)+b'\r\n';path.write_bytes(raw)
  d.update(deck_sha=hashlib.sha256(raw).hexdigest())
 return d
