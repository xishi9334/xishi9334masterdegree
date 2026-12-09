function refresh_advanced_diagnostics()
% Recalculate reporting from saved raw data without repeating simulations.
folder=fileparts(mfilename('fullpath')); C=advanced_control_config(advanced_params());
file=fullfile(folder,'..','03_对比结果','六方法完整结果.mat');
s=load(file);s.metrics{6}=merge(s.metrics{6},advanced_mpc_diagnostics(s.results{6},C));
save(file,'-struct','s');writetable(struct2table(vertcat(s.metrics{:})),fullfile(fileparts(file),'六方法统一工况指标.csv'));
file=fullfile(folder,'..','04_验证与限制','变化工况完整结果.mat');s=load(file);
for k=1:numel(s.rows)
 if s.rows{k}.Method==5,s.rows{k}=merge(s.rows{k},advanced_mpc_diagnostics(s.saved{k},C));end
end
save(file,'-struct','s');writetable(struct2table(vertcat(s.rows{:})),fullfile(fileparts(file),'工况变化与受限能力.csv'));
file=fullfile(folder,'..','04_验证与限制','MPC附加检查完整结果.mat');s=load(file);
for k=1:numel(s.rows),s.rows{k}=merge(s.rows{k},advanced_mpc_diagnostics(s.data{k},C));end
assert(s.rows{3}.MpcSolves==240&&s.rows{3}.MpcFailures==240);
save(file,'-struct','s');writetable(struct2table(vertcat(s.rows{:})),fullfile(fileparts(file),'MPC预测误差与失败回退.csv'));
fprintf('DIAGNOSTIC_RECOUNT_OK: forced failure 240/240, raw trajectories unchanged\n');
end
function a=merge(a,b)
fields=fieldnames(b);for j=1:numel(fields),a.(fields{j})=b.(fields{j});end
end
