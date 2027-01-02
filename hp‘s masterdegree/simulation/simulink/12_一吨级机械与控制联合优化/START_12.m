folder12=fileparts(mfilename('fullpath')); % 从脚本位置解析本次联合优化的独立目录。
code12=fullfile(folder12,'02_模型与参数'); % 定位模型、物理参数与扫描表。
cd(code12);addpath(code12,'-begin'); % 使用当前版本参数，避免同名函数串用。
run12; % 依次求解7个独立工况与2个步长复核，输出MAT、CSV、图表。
open(fullfile(folder12,'03_结果与对照','联合优化.png')); % 查看初期和全程的响应差异。
