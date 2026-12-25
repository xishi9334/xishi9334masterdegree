from pathlib import Path
import datetime,csv,hashlib,re,json,subprocess,shutil,sys
root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'Tools'))
import batch192 as b,extract
extract.base=root
if __name__=='__main__':
    codes={x['code']:x for x in csv.DictReader((root/'selected.csv').open(encoding='utf-8-sig'))}
    code=sys.argv[1] if len(sys.argv)>1 else input('Case ID [1411]: ').strip() or '1411'
    if code not in codes:raise ValueError('Select one of the 21 cases in selected.csv')
    old=codes[code]
    src=root/old['folder']
    dst=root/'Replay'/code/datetime.datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    dst.mkdir(parents=True)
    f=dst/'Case.LMSMotionSolverInput'
    shutil.copyfile(src/f.name,f)
    assert hashlib.sha256(f.read_bytes()).hexdigest()==old['deck_sha']
    print(dst,flush=True)
    with (dst/'console.log').open('wb') as h:
        with subprocess.Popen([str(b.bin/'motionslv.exe'),f.name],cwd=dst,env=b.env,stdout=h,stderr=subprocess.STDOUT) as proc:
            try:rc=proc.wait(timeout=1200)
            except BaseException:proc.kill();raise
    log=(dst/'Case.LMSMotionInfo').read_text('gbk',errors='replace')
    assert rc==0 and 'Final integrator statistics' in log
    d=json.loads((src/'input.json').read_text())
    d.update(finished=True,exit=rc,stop='Execution halted by stop element "Stop.1"' in log,final_s=float(re.findall(r'Current time\s*=\s*(\S+)',log)[-1]),sparse=log.count('[1027]'),hookwarn=log.count('curve element "LZG/Spline Curve.1"'),warn1494=log.count('[1494]'))
    f=dst/'job.json';f.write_text(json.dumps(d))
    checked=extract.read(f)
    print('field / saved / new')
    for k in ['status','final_s','travel_m','end_mps','hookwarn','sparse']:print(k,old[k],checked[k])
