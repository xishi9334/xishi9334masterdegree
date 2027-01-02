root09=fileparts(mfilename('fullpath')); % 根据入口文件位置解析第09阶段目录。
code09=fullfile(root09,'02_模型与参数'); % 定位独立的Simulink模型和阶段参数。
cd(code09);addpath(code09,'-begin'); % 保证同名物理函数从此版本加载。
run09; % 重跑三组主对照、两组短缓升及三组步长复核，保存数据和对比图。
open(fullfile(root09,'03_结果与对照','三工况动力学对比.png')); % 直接打开主要结果图。
