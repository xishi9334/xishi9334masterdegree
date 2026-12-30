function S=run_swing(group)
% main 在所有偏心和偏航组合下比较；test 分解因素；audit 数值复核；scale 全尺度检查。
if nargin==0
    for group={'main','test','audit','scale'},run_swing(group{1});end
    S=readtable('main.csv');return
end
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
P=swing_params;m='HookCable_v1_10';if ~isfile([m '.slx']),build_planar(P);end
ic=[.375 6;.375 -6;.25 4;.25 -4;.375 4;.25 6;.25 -6;.375 -4];
jobs={};policies={'off','on','guard'};
switch group
case 'main'
    kinds={'full','old'};
case 'test'
    ic=ic(1:2,:);kinds={'base','swing','friction','noSwing','constant','muLow','muHigh','slowDecay','soft','stiff','light','heavy','equalEA'};
case 'audit'
    ic=ic(1:2,:);kinds={'fine','coarse2','mesh8','mesh8fine'};
    jobs={'full','on',0,0;'full','on',-.375,-6;'full','guard',-.375,-6;'noFriction','on',.375,6};
case 'scale'
    P=swing_params('guard',1.5,6,1000);ic=ic(1:2,:);ic(:,1)=ic(:,1)*4;kinds={'full','old'};
otherwise,error('unknown group')
end
for xy=ic'
 for i=1:length(kinds)
    for j=1:length(policies)
        jobs(end+1,:)={kinds{i},policies{j},xy(1),xy(2)};
    end
 end
end
rows={};traces={};curves={};
for j=1:size(jobs,1)
    A=case_setup(P,jobs{j,:});
    in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);
    out=sim(in);
    [a,V]=planar_measure(out,A);a.id=j;a.kind=string(jobs{j,1});a.policy=string(jobs{j,2});
    assert(all(isfinite(V{:,:}),'all') && a.minT_N>=-1e-7 && a.violation_N<1e-6 && a.minPower_W>=-1e-8);
    rows{j}=a;
    traces{j}=V(unique([1:round(.002/A.step):height(V) height(V)]),:);
    v=traces{j};v=v(unique([1:4:height(v) height(v)]),:);v.id=repmat(j,height(v),1);curves{j}=v;
    fprintf('%s %d/%d %s %s y0 %.3g psi %.3g x %.4f y %.5f yaw %.4f hook %.3f peak %.2f slip %.4f energy %.5g slack %.4f\n',group,j,size(jobs,1),a.kind,a.policy,A.e,a.yaw0_deg,a.x_m,a.y_m,a.yaw_deg,a.hookMax_deg,a.peak_N,a.slipPath_m,a.energyErr_pct,a.slack_s)
    if mod(j,3)==0 || j==size(jobs,1)
        S=vertcat(rows{:});writetable(S,[group '.csv']);
    end
end
save([group '.mat'],'traces','S','P','jobs');
if strcmp(group,'main'),writetable(vertcat(curves{:}),'curves.csv');end
end
