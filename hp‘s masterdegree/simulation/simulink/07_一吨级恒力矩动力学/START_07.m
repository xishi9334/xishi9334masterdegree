root07=fileparts(mfilename('fullpath')); % 根据入口位置找到独立阶段目录。
code07=fullfile(root07,'02_模型与参数'); % 配套模型与计算程序放在同一个子文件夹。
cd(code07);addpath(code07,'-begin'); % 优先解析本阶段同名函数，避免误用阶段06的参数。
open_system(fullfile(code07,'Torque_Arrest_1t.slx')); % 打开恒力矩模型，加载独立模型工作区。
runct; % 依次运行两种理论选值、步长减半复核和距离匹配工况，并刷新对照图。
open(fullfile(root07,'03_结果与对照','恒力矩与理论对照.png')); % 显示首次停车前的四项对照曲线。
