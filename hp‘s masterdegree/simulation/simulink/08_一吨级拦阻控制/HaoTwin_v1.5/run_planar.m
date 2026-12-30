function [S,traces]=run_planar()
% 默认 4*7*3 工况，另做镜像、步长和轮胎参数复核。每次重算会刷新 results。
root=fileparts(mfilename('fullpath'));old=pwd;c=onCleanup(@()cd(old));cd(root);
P=planar_params;m='HaoPlanar_1t_v1_5';
if ~isfile([m '.slx']),build_planar(P);end
folder='results';if ~isfolder(folder),mkdir(folder);end
jobs=[];
for y=[0 .5 1 1.5]
 for psi=[-6 -4 -2 0 2 4 6]
  for mode=[0 2 3]
   jobs(end+1,:)=[y psi mode 1 1]; %#ok<AGROW>
  end
 end
end
jobs=[jobs; -1 -4 3 1 1; 1 4 3 2 1; 1.5 6 3 2 1; 1.5 6 3 4 1];
for cy=[.5 1.5]
 for mode=[2 3],jobs(end+1,:)=[1 4 mode 1 cy];end
end
rows=cell(size(jobs,1),1);traces=rows;
for j=1:size(jobs,1)
 A=P;A.e=jobs(j,1);A.psi=deg2rad(jobs(j,2));A.mode=jobs(j,3);
 A.step=P.step/jobs(j,4);A.Cy=P.Cy*jobs(j,5); % 轮胎变化但控制律保持标称
 assert(abs(A.e-A.h*sin(A.psi))<A.b,'Hook starts outside fairleads');
 in=Simulink.SimulationInput(m);
 in=in.setVariable('P',A,'Workspace',m);
 in=in.setModelParameter('FixedStep',num2str(A.step,14),'StopTime',num2str(A.endTime));
 out=sim(in);
 [a,V]=planar_measure(out,A);
 a.id=j;a.Cy=A.Cy; a.group=string('grid');
 if j>84,a.group=string('check');end
 rows{j}=a;
 traces{j}=V(unique([1:round(A.Ts/A.step):height(V),height(V)]),:);
 fprintf('%d/%d   %.1f m  %+g deg  M%d   t %.4f  x %.3f  y %+.4f  psi %+.3f  peak %.1f N  dE %.6g %%\n',j,numel(rows),A.e,jobs(j,2),A.mode,a.t_s,a.x_m,a.y_m,a.yaw_deg,max(a.peakL_N,a.peakR_N),a.energyErr_pct);
 if mod(j,3)==0 || j==numel(rows)
  S=vertcat(rows{1:j});writetable(S,fullfile(folder,'summary.csv'));
 end
 if mod(j,21)==0 || j==numel(rows)
  save(fullfile(folder,'runs.mat'),'P','S','traces');
 end
end
assert(all(S.crossed),'Some runs did not stop, check summary.');
report_planar(S,traces,folder);
make_view(S,traces,folder);
end

