from pathlib import Path
import sys,json,hashlib,subprocess,datetime,shutil,re,tempfile,zipfile,csv,os
import batch192 as b,extract
root=Path(__file__).resolve().parent.parent
def execute(code,out,archive=None):
    if not re.fullmatch('[1-4][1-4][1-3][1-4]',code):raise ValueError('Invalid case ID')
    key='.'.join('C%dR%s'%(i,x) for i,x in enumerate(code,1))
    pack=archive or root/'Review/Full'/(code+'.zip')
    deck=out/'Case.LMSMotionSolverInput'
    if pack.exists():
        with zipfile.ZipFile(pack) as z:
            old=json.loads(z.read('summary.json'))
            deck.write_bytes(z.read(deck.name))
    else:
        selected={d['code']:d for d in csv.DictReader((root/'Review/selected.csv').open(encoding='utf-8-sig'))}
        if code in selected:src=root/'Review'/selected[code]['folder']/'audit.json'
        else:src=next((f for f in sorted((root/'Cases'/key).glob('*/audit.json'))),None)
        if not src:raise ValueError('No verified input for this case')
        old=json.loads(src.read_text())
        shutil.copyfile(src.with_name(deck.name),deck)
    if old['id']!=key or hashlib.sha256(deck.read_bytes()).hexdigest()!=old['deck_sha']:raise ValueError('Input mismatch')
    meta={k:old[k] for k in ['id','attempt','speed_kmh','yaw_deg','extra_m','LZSR_mm','icX_m','step_s','deck_sha','source_sha']}
    print(code,deck,flush=True)
    with (out/'console.log').open('wb') as log:
        with subprocess.Popen([str(b.bin/'motionslv.exe'),deck.name],cwd=out,env=b.env,stdout=log,stderr=subprocess.STDOUT) as proc:
            try:rc=proc.wait(timeout=1200)
            except BaseException:proc.kill();raise
    log=(out/'Case.LMSMotionInfo').read_text('gbk',errors='replace')
    assert rc==0 and 'Final integrator statistics' in log
    meta.update(stop='Execution halted by stop element "Stop.1"' in log,final_s=float(re.findall(r'Current time\s*=\s*(\S+)',log)[-1]),sparse=log.count('[1027]'),hookwarn=log.count('curve element "LZG/Spline Curve.1"'),warn1494=log.count('[1494]'),finished=True,exit=rc)
    f=out/'job.json'
    f.write_text(json.dumps(meta,indent=2))
    extract.base=out.parent
    new=extract.read(f)
    if 'near_max' in old:
        from full24 import geometry
        geometry(out,new,out)
        assert new['verified']
        (out/'audit.json').write_text(json.dumps(new,indent=1))
    print('field / reference / replay')
    for k in ['status','final_s','end_mps','travel_m','left_peak_N','right_peak_N','max_hook_mm','hookwarn','sparse','near_max']:
        if k in old:print(k,old[k],new.get(k))
    return old,new
if __name__=='__main__':
    code=sys.argv[1] if len(sys.argv)>1 else input('Case ID [1314]: ').strip() or '1314'
    if not re.fullmatch('[1-4][1-4][1-3][1-4]',code):raise ValueError('Invalid case ID')
    if '--check' in sys.argv:
        with tempfile.TemporaryDirectory(prefix='VLcheck_') as folder:
            old,new=execute(code,Path(folder))
            assert all(abs(old[k]-new[k])<1e-5 for k in ('travel_m','end_mps','final_s','near_max') if k in old and old[k] is not None)
    else:
        dst=root/'Replays'/code/datetime.datetime.now().strftime('%Y%m%d_%H%M%S_%f')
        dst.mkdir(parents=True);execute(code,dst)
