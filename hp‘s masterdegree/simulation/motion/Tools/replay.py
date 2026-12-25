from pathlib import Path
import sys,json,hashlib,subprocess,datetime,shutil,re
import batch192 as b,extract
def replay(code):
    if not re.fullmatch('[1-4][1-4][1-3][1-4]',code):raise ValueError('Invalid code')
    key='.'.join('C%dR%s'%(i,x) for i,x in enumerate(code,1))
    src=next((f for f in sorted((b.base/'Cases'/key).glob('*/audit.json'))),None)
    if not src:raise ValueError('No audited deck for this case')
    old=json.loads(src.read_text())
    out=b.base/'Replays'/key/datetime.datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    out.mkdir(parents=True)
    deck=out/'Case.LMSMotionSolverInput'
    shutil.copyfile(src.with_name(deck.name),deck)
    if hashlib.sha256(deck.read_bytes()).hexdigest()!=old['deck_sha']:raise ValueError('Deck hash mismatch')
    meta=json.loads(src.with_name('input.json').read_text())
    print(out,flush=True)
    with (out/'console.log').open('wb') as log:
        with subprocess.Popen([str(b.bin/'motionslv.exe'),deck.name],cwd=out,env=b.env,stdout=log,stderr=subprocess.STDOUT) as proc:
            try:rc=proc.wait(timeout=1200)
            except BaseException:proc.kill();raise
    log=(out/'Case.LMSMotionInfo').read_text('gbk',errors='replace')
    assert rc==0 and 'Final integrator statistics' in log
    meta.update(stop='Execution halted by stop element "Stop.1"' in log,final_s=float(re.findall(r'Current time\s*=\s*(\S+)',log)[-1]),sparse=log.count('[1027]'),hookwarn=log.count('curve element "LZG/Spline Curve.1"'),warn1494=log.count('[1494]'),finished=True,exit=rc)
    f=out/'job.json'
    f.write_text(json.dumps(meta,indent=2))
    new=extract.read(f)
    print('field / reference / replay')
    for k in ['status','final_s','end_mps','travel_m','left_peak_N','right_peak_N','max_hook_mm','hookwarn','sparse']:print(k,old[k],new[k])
if __name__=='__main__':replay(sys.argv[1] if len(sys.argv)>1 else input('Case code [1114]: ').strip() or '1114')
