folder11=fileparts(mfilename('fullpath')); % 从脚本位置解析本次敏感性研究的独立目录。
code11=fullfile(folder11,'02_模型与参数'); % 定位模型、物理参数与扫描表。
cd(code11);addpath(code11,'-begin'); % 使用当前版本参数，避免同名函数串用。
run11; % 依次求解13个独立工况与3个步长复核，输出MAT、CSV、图表。
open(fullfile(folder11,'03_结果与对照','机械参数敏感性.png')); % 查看初期和全程的响应差异。
