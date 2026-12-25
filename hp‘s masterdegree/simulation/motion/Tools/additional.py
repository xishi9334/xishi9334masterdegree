from dynamics import *
from threading import Lock
directory=dest/'Study'
steps=[200,150,100]
keys=[k for k,v in rows.items() if v['status']!='zero']
def get(k,attempt):
    file=directory/str(attempt)/(k+'.json')
    if file.exists():return json.loads(file.read_text())
def worker(k):
    for phase in (225,0,75):
        for h in steps:
            code=121000000+phase*1000+h
            if not get(k,code):
                run((k,code))
            if not get(k,code)['verified']:break
        else:return
if __name__=='__main__':
    assert '--study' in sys.argv
    with tempfile.TemporaryDirectory(prefix='VLstudy_') as temp:
        b.base=extract.base=Path(temp)
        with cf.ThreadPoolExecutor(int(sys.argv[1])) as pool:
            todo=set(keys);queued=[]
            while todo:
                for k in sorted(todo):
                    results=[get(k,121150000+h) for h in steps]
                    if any(x and not x['verified'] for x in results):
                        queued.append(pool.submit(worker,k));todo.remove(k)
                    elif all(results):todo.remove(k)
                for f in queued:
                    if f.done():f.result()
                if todo:time.sleep(25)
            for f in queued:f.result()

