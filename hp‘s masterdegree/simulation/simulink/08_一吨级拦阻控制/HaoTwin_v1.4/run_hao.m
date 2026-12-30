function [summary,runs]=run_hao
% 运行此函数即可跑三种制动方式、执行器偏差试验和步长复核。
here=fileparts(mfilename('fullpath'));old=pwd;back=onCleanup(@()cd(old));cd(here);
P=hao_parameters;m='HaoTwin_1t_v1_4';
if ~isfile([m '.slx']),build_hao(P);end
ids=["constant","feedforward","pid","ff_gain90","pid_gain90","pid_fine","pid_finer","old_ff","old_pid","ff_lead0_gain90"];
modes=[0 1 2 1 2 2 2 1 2 1];scale=[1 1 1 1 1 2 4 1 1 1];
S=cell(numel(ids),1);runs=struct;
for j=1:numel(ids)
 A=P;A.mode=modes(j);A.step=P.step/scale(j);
 if j>=8,A.lead=0;A.Kp=.018;A.Ki=.14;A.Kd=.00010;end
 if j==4 || j==5 || j==10,A.gainR=.9*P.gainR;end
 assert(abs(A.Ts/A.step-round(A.Ts/A.step))<1e-8,'Controller sample time must be an integer multiple of step.');
 in=Simulink.SimulationInput(m);
 in=in.setVariable('P',A,'Workspace',m);
 in=in.setModelParameter('FixedStep',num2str(A.step,14),'StopTime',num2str(A.endTime));
 out=sim(in);
 [S{j},R]=measure_hao(out,A);runs.(ids(j))=R;
 fprintf('%s   t=%.5f s   x=%.5f m   peak=%.5f g   RMSE=%.3f N   energy error=%.6g %%\n',ids(j),S{j}.end_s,S{j}.x_m,S{j}.peak_g,S{j}.rmse_N,S{j}.maxEnergyErr_pct)
end
summary=addvars(vertcat(S{:}),ids','Before',1,'NewVariableNames','caseName');
folder=fullfile(here,'results');if ~isfolder(folder),mkdir(folder);end
writetable(summary,fullfile(folder,'summary.csv'));
writetable(runs.pid,fullfile(folder,'pid_trace.csv'));
save(fullfile(folder,'comparison.mat'),'P','summary','runs');
if ~all(summary.stopped),warning('Some cases did not stop. Endpoints are not stop distances.');end
if any(summary.maxEnergyErr_pct>.1),warning('Energy audit > 0.1 percent');end
if exist('plot_hao','file'),plot_hao(runs,folder);end
end

