function S=run_sensitivity
% 控制时段缩短和估计误差试验。mu 为真实模型值，hat 仅影响外部限幅。
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='HookSlip_v1_9';P=hook_params;rows={};jobs=[];
for yaw=[6 -6]
 for mu=[.2 .4]
  for times=[0 .2;0 .5;0 1;0 1.5;.1 6;.2 6;.4 6]'
    jobs(end+1,:)=[yaw mu 6 times' mu];
  end
  for f=[.75 1.25 1.5]
    jobs(end+1,:)=[yaw mu 8 0 6 f*mu];
  end
 end
end
for j=1:size(jobs,1)
    p=jobs(j,:);A=P;A.psi=deg2rad(p(1));A.muHook=p(2);A.mode=p(3);A.on=p(4);A.off=p(5);A.muHat=p(6);
    in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);out=sim(in);a=planar_measure(out,A);
    a.id=j;a.start_s=A.on;a.cutoff_s=A.off;a.muHat=A.muHat;rows{j}=a;
    fprintf('%d/%d psi %g mu %g mode %d start %g end %g hat %g y %.4f slip %.4f\n',j,size(jobs,1),p,a.y_m,a.slipPath_m)
    if mod(j,2)==0,S=vertcat(rows{:});writetable(S,'sensitivity.csv');end
end
end
