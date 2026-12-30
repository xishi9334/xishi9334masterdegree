function [S,traces]=run_slip(group)
% run_slip('main') 全部闭环；run_slip('replay') 固定指令试验；run_slip('check') 步长和尺度复核。
if nargin==0,run_slip('main');run_slip('replay');run_slip('check');export_slip;S=[];traces=[];return;end
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
P=hook_params;F=hook_params(.2,1,1.5,6,1000);m='HookSlip_v1_9';if ~isfile([m '.slx']),build_planar(P);end
mu=[-1 0 .02 .05 .10 .15 .2 .3 .4 .6 .8];
ics=[.375 6;.375 -6;.25 4;.25 -4;.375 4;.25 6;.25 -6;.375 -4];
jobs=[]; % y, psi, mu, active, step, mass
switch group
 case 'main'
 case 'replay'
    R=load('main.mat','S','traces');ics=ics(1:2,:);
 case 'check'
    ics=ics(1,:);mu=[-1 0 .05 .2 .4 .8];
 otherwise,error('Unknown group');
end
for ic=ics'
 for u=mu
    if strcmp(group,'check')
        jobs=[jobs;ic' u 1 .00025 20;ic' u 1 .000125 20;4*ic(1) ic(2) u 1 .0005 1000];
    else
        jobs=[jobs;ic' u 0 .0005 20;ic' u 1 .0005 20];
    end
 end
end
if strcmp(group,'check'),jobs=[jobs;0 0 .2 1 .0005 20;-.375 -6 .2 1 .0005 20];end
rows=cell(size(jobs,1),1);traces=rows;
for j=1:numel(rows)
 p=jobs(j,:);A=P;if p(6)==1000,A=F;end
 A.e=p(1);A.psi=deg2rad(p(2));A.muHook=p(3);A.frac=p(4);A.step=p(5);
 if strcmp(group,'replay')
    i=find(R.S.offset_m==A.e & abs(R.S.yaw0_deg-p(2))<1e-6 & R.S.muHook==-1 & R.S.active==1,1);
    V=R.traces{i};A.mode=7;A.K=[V.cmdL_Nm V.cmdR_Nm];
 end
 in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);out=sim(in);
 [a,V]=planar_measure(out,A);a.id=j;
 rows{j}=a;traces{j}=V(unique([1:round(.002/A.step):height(V),height(V)]),:);
 fprintf('%d/%d y0 %.3f psi %g mu %g active %d x %.3f y %.4f psi %.2f slip %.4f D %.3f E %.5g minExt %.6g\n',j,numel(rows),A.e,p(2),p(3),p(4),a.x_m,a.y_m,a.yaw_deg,a.slipPath_m,a.maxDiff_N,a.energyErr_pct,a.minExt_m)
 if mod(j,2)==0||j==numel(rows),S=vertcat(rows{1:j});writetable(S,[group '.csv']);end
 if mod(j,22)==0||j==numel(rows),save([group '.mat'],'S','traces','jobs','P','F');end
end
end
