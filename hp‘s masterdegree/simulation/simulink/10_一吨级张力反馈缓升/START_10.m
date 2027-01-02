folder10=fileparts(mfilename('fullpath')); % 根据入口位置定位本阶段文件。
model10=fullfile(folder10,'02_模型与参数'); % 只使用此版本的参数和动力学函数。
cd(model10);addpath(model10,'-begin'); % 让第10阶段路径优先，防止不同版本串用。
run10; % 按照运行表重算八组时序文件和主对照图。
open(fullfile(folder10,'03_结果与对照','四工况动力学对比.png')); % 查看运动、过载、单侧力矩与左右实际张力。
