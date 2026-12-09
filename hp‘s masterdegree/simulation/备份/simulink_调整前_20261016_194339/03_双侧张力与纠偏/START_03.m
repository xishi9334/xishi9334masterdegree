%% 第三阶段：打开双侧张力与主动纠偏模型并加载参数
organizedRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(organizedRoot,'-begin');
start_arresting_demo(3,"open");
% 如需运行三种控制模式对比，输入：start_arresting_demo(3,"run")
