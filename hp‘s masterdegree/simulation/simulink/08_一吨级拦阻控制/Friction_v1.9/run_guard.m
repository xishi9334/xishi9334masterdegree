function [S,traces]=run_guard
% 测试用包角和当前转矩均值限制差动的影响。使用已知摩擦系数，不作在线辨识。
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='HookSlip_v1_9';P=hook_params;
if ~isfile([m '.slx']),build_planar(P);end
ics=[.375 6;.375 -6;.25 4;.25 -4;.375 4;.25 6;.25 -6;.375 -4];
rows={};traces={};j=0;
for ic=ics'
 for u=[0 .02 .05 .10 .15 .2 .3 .4 .6 .8]
    A=P;A.e=ic(1);A.psi=deg2rad(ic(2));A.muHook=u;A.muHat=u;A.mode=8;
    in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);out=sim(in);
    [a,V]=planar_measure(out,A);j=j+1;a.id=j;
    rows{j}=a;traces{j}=V(unique([1:4:height(V),height(V)]),:);
    fprintf('%d/80 y0 %.3f psi %g mu %g x %.3f y %.4f psi %.2f slip %.4f D %.3f E %.5g minExt %.6g\n',j,A.e,ic(2),u,a.x_m,a.y_m,a.yaw_deg,a.slipPath_m,a.maxDiff_N,a.energyErr_pct,a.minExt_m)
    if mod(j,2)==0,S=vertcat(rows{:});writetable(S,'guard.csv');end
    if mod(j,20)==0,save('guard.mat','S','traces','P');end
 end
end
end
