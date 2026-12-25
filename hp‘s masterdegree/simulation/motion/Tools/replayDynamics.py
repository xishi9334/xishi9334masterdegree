from dynamics import *
import datetime
from assess import read,index,status
def execute(k,h,phase,out,check=True):
    a=index(phase,h)
    if any(t in sys.argv for t in ('--split','--five','--local')):
        assert k.endswith('3') and h in (100,150,200)
        if '--split' in sys.argv:assert k in ('1113','1213','1223','1233','3113') and phase==225
        if '--local' in sys.argv:assert k in ('1213','1223','1233') and phase==225
        a+=110000000 if '--local' in sys.argv else 100000000 if '--five' in sys.argv else 80000000
    name=rows[k]['id']
    f=root/'Grid/SM_Results/AnalysisCase.5'/name/('AnalysisCase.5.'+name+'.LMSMotionSolverInput')
    assert hashlib.sha256(f.read_bytes()).hexdigest()==rows[k]['source_sha']
    b.base=extract.base=out
    p=out/'Cases'/name/f'pass{a}'
    d=b.runjob(f,a,480)
    if not d['finished']:
        print('Not completed. See',p)
        return False
    d.update(extract.read(p/'job.json'))
    if 'bias' in d:check_split(p,d)
    geometry(p,d,p)
    metrics(p,d)
    d.pop('series')
    if check:
        prior=next((x for x in read(dest/'Runs.csv') if x['code']==k and x['attempt']==str(a) and x['set']==('Pilot' if h<100 or '--split' in sys.argv or '--five' in sys.argv or '--local' in sys.argv else 'Study')),None)
        if prior:
            assert prior['deck_sha']==d['deck_sha']
            print('field / saved / replay')
            for key in ('final_s','travel_m','drift_m','left_peak_N','right_peak_N','work_ratio','near_max','sparse'):
                print(key,prior.get(key),d[key])
            if prior['outcome']=='stop':
                d['repeat_match']=d['verified'] and all(abs(float(prior[key])-d[key])<1e-5 for key in ('final_s','travel_m','drift_m','left_peak_N','right_peak_N','work_ratio','near_max'))
                print('Match:',d['repeat_match'])
    (p/'audit.json').write_text(json.dumps(d,indent=1))
    print('Status:',status(d),p)
    return d['verified'] and d.get('repeat_match',True)
if __name__=='__main__':
    k=sys.argv[1] if len(sys.argv)>1 else input('Case ID [1111]: ').strip() or '1111'
    v=next(x for x in read(dest/'Convergence.csv') if x['code']==k)
    phase=int(v['profile'] or '150')
    h=int(sys.argv[2] if len(sys.argv)>2 else input('Max step in microseconds (200 / 150 / 100) [100]: ') or '100')
    assert h in (100,150,200) or (k in ('3313','3323','3333') and h in (50,75))
    if len(sys.argv)>3:phase=int(sys.argv[3])
    else:phase=int(input(f'Profile ID (150 / 225 / 0 / 75 / 265 / 40 / 350) [{phase}]: ') or phase)
    assert phase in (150,225,0,75,265,40,350)
    if len(sys.argv)==1 and k.endswith('3') and phase==int(v['profile']) and h>=100:
        opts=('0','2.5','5','5L') if k in ('1213','1223','1233') else ('0','2.5','5') if k in ('1113','3113') else ('0','5')
        choice=input('Experimental left bias percent ['+' / '.join(opts)+', default 0]: ').strip() or '0'
        assert choice in opts
        if choice!='0':sys.argv.append('--local' if choice=='5L' else '--five' if choice=='5' else '--split')
    if '--check' in sys.argv:
        with tempfile.TemporaryDirectory(prefix='VLrepeat_') as folder:assert execute(k,h,phase,Path(folder))
    else:
        folder=root/'Replays'/k/('Dynamics_'+datetime.datetime.now().strftime('%Y%m%d_%H%M%S_%f'))
        execute(k,h,phase,folder)

