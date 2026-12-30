function [S,traces]=run_soft()
root=fileparts(mfilename('fullpath'));old=pwd;c=onCleanup(@()cd(old));cd(root);
P=planar_params;m='HaoPlanar_1t_v1_7';
if ~isfile([m '.slx']),build_planar(P);end
base=readtable('results/summary.csv','TextType','string');S=base(base.mode==5,:);
traces=cell(height(S),1);
for j=1:height(S)
 A=P;A.mode=6;A.e=S.offset_m(j);A.psi=deg2rad(S.yaw0_deg(j));A.step=S.step_s(j);A.Cy=S.Cy(j);
 in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);
 in=in.setModelParameter('FixedStep',num2str(A.step,14),'StopTime',num2str(A.endTime));
 start=tic;out=sim(in);[a,V]=planar_measure(out,A);a.sim_s=toc(start);a.id=j;a.Cy=A.Cy;a.group=S.group(j);
 S(j,:)=a;traces{j}=V(unique([1:round(A.Ts/A.step):height(V),height(V)]),:);
 fprintf('%d/%d  %g m %g deg  x %.3f y %.4f lat %.3f impact %.3f impulse %.2f\n',j,height(S),A.e,S.yaw0_deg(j),a.x_m,a.y_m,a.lat_g,a.hit100_kN,a.impulse100_Ns)
 if mod(j,3)==0 || j==height(S),writetable(S(1:j,:),'results/soft.csv');end
end
assert(all(S.crossed));save('results/soft.mat','S','traces','P');
% Run compare_all after the two simulations.
end
