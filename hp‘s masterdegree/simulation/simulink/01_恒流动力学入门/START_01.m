% Stage 1: load local parameters and open the model.
organizedRoot=fileparts(fileparts(mfilename('fullpath'))); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为总学习入口所在目录。
addpath(organizedRoot); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
start_arresting_demo(1); % 调用对应学习入口，按所选阶段或方法加载正确参数并打开模型；默认打开不等于执行完整仿真。
