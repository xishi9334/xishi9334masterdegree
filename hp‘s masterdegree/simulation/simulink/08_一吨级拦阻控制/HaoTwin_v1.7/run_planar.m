function [S,traces]=run_planar()
% 默认 4*7*2 工况，另做镜像、步长和轮胎参数复核。每次重算会刷新 results。
root=fileparts(mfilename('fullpath'));old=pwd;c=onCleanup(@()cd(old));cd(root);
P=planar_params;m='HaoPlanar_1t_v1_7';
if ~isfile([m '.slx']),build_planar(P);end
folder='results';if ~isfolder(folder),mkdir(folder);end
jobs=[];
for y=[1.5 1 .5 0]
 for psi=[6 4 2 0 -2 -4 -6]
  for mode=[4 5]
   jobs(end+1,:)=[y psi mode 1 1]; %#ok<AGROW>
  end
 end
end
for mode=[4 5]
 jobs=[jobs; -1.5 -6 mode 1 1; 1.5 6 mode 2 1; 1 4 mode 2 1; .75 3 mode 1 1; 1.25 5 mode 1 1; 1.4 -5 mode 1 1; 1.4 5.5 mode 1 1];
 for cy=[.5 1.5],jobs=[jobs;1 4 mode 1 cy; 1.5 6 mode 1 cy];end
end
rows=cell(size(jobs,1),1);traces=rows;
for j=1:size(jobs,1)
 A=P;A.e=jobs(j,1);A.psi=deg2rad(jobs(j,2));A.mode=jobs(j,3);
 A.step=P.step/jobs(j,4);A.Cy=P.Cy*jobs(j,5); % 轮胎变化但控制律保持标称
 assert(abs(A.e-A.h*sin(A.psi))<A.b,'Hook starts outside fairleads');
 in=Simulink.SimulationInput(m);
 in=in.setVariable('P',A,'Workspace',m);
 in=in.setModelParameter('FixedStep',num2str(A.step,14),'StopTime',num2str(A.endTime));
 start=tic;out=sim(in);elapsed=toc(start);
 [a,V]=planar_measure(out,A);
 a.sim_s=elapsed;a.id=j;a.Cy=A.Cy; a.group=string('grid');
 if j>56,a.group=string('check');end
 rows{j}=a;
 traces{j}=V(unique([1:round(A.Ts/A.step):height(V),height(V)]),:);
 fprintf('%d/%d   %.1f m  %+g deg  M%d   t %.4f  x %.3f  y %+.4f  psi %+.3f  peak %.1f N  dE %.6g %%\n',j,numel(rows),A.e,jobs(j,2),A.mode,a.t_s,a.x_m,a.y_m,a.yaw_deg,max(a.peakL_N,a.peakR_N),a.energyErr_pct);
 if j<=4||mod(j,3)==0 || j==numel(rows)
  S=vertcat(rows{1:j});writetable(S,fullfile(folder,'summary.csv'));
 end
 if mod(j,21)==0 || j==numel(rows)
  save(fullfile(folder,'runs.mat'),'P','S','traces');
 end
end
assert(all(S.crossed),'Some runs did not stop, check summary.');
if isfile('analysis17.m'),analysis17(S,traces,folder);end
end
