%% 第二阶段：打开论文PI与PID模型并加载参数
organizedRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(organizedRoot,'-begin');
start_arresting_demo(2,"open");
% 如需运行PI/PID对比，在命令窗口输入：start_arresting_demo(2,"run")
