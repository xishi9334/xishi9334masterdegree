from assess import *
import tempfile
from dynamics import setup,rows
def audit():
    obj,cases,data=summarize()
    count=0
    with tempfile.TemporaryDirectory(prefix='VLaudit_') as folder:
        p=Path(folder)
        for v in cases:
            k=v['code']
            for h in steps:assert (k,index(150,h)) in data
            assert v['complete'],k
            name=rows[k]['id']
            src=r/'Grid/SM_Results/AnalysisCase.5'/name/('AnalysisCase.5.'+name+'.LMSMotionSolverInput')
            ref=None
            for h in steps:
                a=index(v['profile'],h)
                d=data[k,a]
                q=setup(src,a,p)
                assert q['source_sha']==d['source_sha']==rows[k]['source_sha'] and q['deck_sha']==d['deck_sha']
                deck=(p/'Case.LMSMotionSolverInput').read_bytes().splitlines()
                assert float(deck[6517][:20])==h/1e6 and float(deck[6506][60:])==.001
                deck[6517]=deck[6517][20:]
                if ref:assert deck==ref
                else:ref=deck
                assert d['exit']==0 and d['verified'] and d['stop'] and d['finished']
                assert d['sparse']==d['warnings'].get('1027',0)
                assert d['frames']>=4000 and d['end_mps']<=1.01 and d['force_check_N']<.01 and d['hookwarn']==0 and d['near_max']<.5
                assert abs(d['icX_m']-(.15+1.727*math.sin(v['yaw']/57.3)+v['extra']))<1e-6
                count+=1
        extras=0
        for key,d in obj.items():
            i=d['attempt']
            if not key.startswith('Pilot/') or i//1000000 not in (19,201,211,221,231,191,121):continue
            if i//1000000==121 and i%1000>=100:continue
            name=rows[d['code']]['id']
            src=r/'Grid/SM_Results/AnalysisCase.5'/name/('AnalysisCase.5.'+name+'.LMSMotionSolverInput')
            q=setup(src,i,p)
            assert q['deck_sha']==d['deck_sha'],key
            if d.get('verified'):
                assert d['force_check_N']<.01 and d['stop'] and d['hookwarn']==0
            if i//1000000==221:extras+=1
        assert extras==108,extras
        print('split inputs',extras)
    print('verified inputs',count,flush=True)
    if '--compact' in sys.argv:
        assert len(cases)==144 and count==432
        assert root.resolve()==root and not root.is_junction()
        files=[]
        for key,d in obj.items():
            f=root/key
            if not f.exists():continue
            assert re.fullmatch(r'(?:(?:Study|Pilot)/)?\d+/\d{4}\.json',key)
            assert f.resolve()==f and f.is_relative_to(root) and f.is_file() and f.stem==d['code'] and int(f.parent.name)==d['attempt']
            assert json.loads(f.read_text())==d
            files.append(f)
        raw=dump(obj).encode()
        archive=root/'Records.json.gz'
        tmp=archive.with_suffix('.tmp')
        tmp.write_bytes(gzip.compress(raw,compresslevel=7))
        assert json.loads(gzip.decompress(tmp.read_bytes()))==obj
        tmp.replace(archive)
        assert json.loads(gzip.decompress(archive.read_bytes()))==obj
        for t in files:t.unlink()
        for f in {k.parent for k in files}|{root/'Study',root/'Pilot'}:
            if f.is_dir() and not any(f.iterdir()) and f.resolve()==f:f.rmdir()
        for t in (root/'Study',root/'Pilot'):
            if t.is_dir() and not any(t.iterdir()) and t.resolve()==t:t.rmdir()
        assert records()==obj
        print('archived',len(obj),archive.stat().st_size)
if __name__=='__main__':audit()

