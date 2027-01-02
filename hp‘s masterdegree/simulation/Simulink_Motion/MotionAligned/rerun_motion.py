"""Recreate the three archived M12 decks in separate working directories."""
import sys,os,hashlib,csv,subprocess,concurrent.futures
from pathlib import Path
D=Path(__file__).resolve().parent
M=D.parents[1]/'motion'
sys.path.insert(0,str(M/'Uniform'))
import Solve
rows={x['code']:x for x in csv.DictReader((M/'Uniform/Runs.csv').open(encoding='utf-8-sig')) if x['step_us']=='200'}
def run(code):
    folder=D/'native'/code
    folder.mkdir(exist_ok=True,parents=True)
    f,i=Solve.resolve(code,200)
    deck=folder/'Case.LMSMotionSolverInput'
    if not deck.exists():Solve.build(f,i,folder)
    assert hashlib.sha256(deck.read_bytes()).hexdigest()==rows[code]['deck_sha'],code
    if 'Stop.1' in (folder/'Case.LMSMotionInfo').read_text(errors='ignore') if (folder/'Case.LMSMotionInfo').exists() else False:
        print(code,'existing log, inspect before reusing');return
    print(code,'M12 input verified',flush=True)
    with (folder/'console.log').open('w') as stream:
        p=subprocess.run([str(Solve.b.bin/'motionslv.exe'),deck.name],cwd=folder,env=Solve.b.env,stdout=stream,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW,timeout=1100)
    print(code,p.returncode,flush=True)
if __name__=='__main__':
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        list(pool.map(run,sys.argv[1:] or ['2114','2311','2411']))
