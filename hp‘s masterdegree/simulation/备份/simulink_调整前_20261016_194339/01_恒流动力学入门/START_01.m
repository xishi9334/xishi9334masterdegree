%% 第一阶段：打开20 kg恒流动力学模型并加载参数
organizedRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(organizedRoot,'-begin');
start_arresting_demo(1,"open");
% 如需直接仿真绘图，在命令窗口输入：start_arresting_demo(1,"run")
start_arresting_demo(1,"run")