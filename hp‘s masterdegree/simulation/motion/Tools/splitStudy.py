from dynamics import *
from assess import read
if __name__=='__main__':
    jobs=[]
    for d in read(dest/'Convergence.csv'):
        if float(d['extra'])!=5.3:continue
        if d['code'] in ('1113','3113') and any(not (dest/'Pilot'/str(221225000+int(h))/(d['code']+'.json')).exists() for h in sys.argv[2:]):continue
        phase=int(d['profile'] or '265')
        assert d['complete']=='True' or d['code']=='3433'
        for h in map(int,sys.argv[2:]):
            jobs.append((d['code'],221000000+phase*1000+h))
    assert len(jobs)>=34*len(sys.argv[2:])
    with tempfile.TemporaryDirectory(prefix='VLstudy_') as temp:
        b.base=extract.base=Path(temp)
        with cf.ThreadPoolExecutor(int(sys.argv[1])) as pool:list(pool.map(run,jobs))
