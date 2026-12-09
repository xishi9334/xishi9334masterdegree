function info=start_advanced_control(method,action)
% Open/run one method, compare all six, or repeat validation.
% start_advanced_control(2)        opens scheduled-PI configuration.
% start_advanced_control(5,'run')  runs constrained MPC only.
% start_advanced_control(0,'compare') compares all methods.
root=fileparts(mfilename('fullpath'));folder=fullfile(root,'02_模型与程序');
addpath(root,'-begin');addpath(folder,'-begin');cd(folder);
P=advanced_params();C=advanced_control_config(P);
if nargin<1 || isempty(method)
 choice=menu('选择控制方法',cellstr(C.labels));
 if choice==0,info=struct();return;end
 method=choice-1;
end
if nargin<2,action="open";end
validateattributes(method,{'numeric'},{'scalar','integer','>=',0,'<=',5});
action=string(action);assert(any(action==["open","run","compare","validate"]),'Unknown action');
C.method=method;
model='Arresting_Advanced_Control';file=fullfile(folder,[model '.slx']);
if bdIsLoaded(model),assert(strcmpi(get_param(model,'FileName'),file),'Close the model opened from a different folder first.');end
assignin('base','P',P);assignin('base','C',C);
fprintf('Control method %d: %s\n',method,C.labels(method+1));
output=fullfile(root,'03_对比结果');
if action=="open"
 open_system(file);
elseif action=="compare"
 run_advanced_comparison();
elseif action=="validate"
 run_advanced_validation();
else
 [data,metrics]=simulate_advanced_control(P,C);
 save(fullfile(output,sprintf('单方法_%d_完整结果.mat',method)),'P','C','data','metrics');
 writetable(struct2table(metrics),fullfile(output,sprintf('单方法_%d_指标.csv',method)));
 fig=figure('Position',[100 100 1100 750]);tiledlayout(2,2);
 nexttile;plot(data.time,data.values(:,[2 3]));title('Speed and reference (m/s)');grid on;
 nexttile;plot(data.time,data.values(:,[9 10 11 12]));title('Tension and references (N)');grid on;
 nexttile;plot(data.time,data.values(:,5));title('Lateral position (m)');grid on;
 nexttile;plot(data.time,rad2deg(data.values(:,7)));title('Yaw (deg)');grid on;
 exportgraphics(fig,fullfile(output,sprintf('单方法_%d_曲线.png',method)),'Resolution',160);
 disp(struct2table(metrics));
end
info=struct('Stage',5,'Method',method,'Folder',folder,'ResultsFolder',output);
end
