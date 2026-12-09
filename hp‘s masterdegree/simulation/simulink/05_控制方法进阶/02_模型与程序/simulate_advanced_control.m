function [data,metrics]=simulate_advanced_control(P,C) % 通过SimulationInput运行一个05算法配置，提取日志并计算指标，不永久改变SLX。
model='Arresting_Advanced_Control'; folder=fileparts(mfilename('fullpath')); addpath(folder); % 计算或保存当前要运行或编辑的Simulink模型名称；取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
expected=fullfile(folder,[model '.slx']); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为预期应加载的本地模型绝对路径。
if bdIsLoaded(model) % 先确认模型是否已经打开，避免同名模型重复加载或误用其他目录副本；判定条件为“bdIsLoaded(model)”。
 assert(strcmpi(get_param(model,'FileName'),expected),'Close the same-named model opened elsewhere first.'); % 核对已打开的同名模型是否来自本阶段目录；路径不一致时停止，防止仿真或保存到错误副本。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
 open_system(expected); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
in=Simulink.SimulationInput(model); % 创建独立仿真输入对象，后续参数覆盖只作用于此次运行而不永久保存到模型；返回值保存在in。
in=in.setVariable('P',P,'Workspace',in.ModelName); in=in.setVariable('C',C,'Workspace',in.ModelName); % 通过SimulationInput向本模型专用工作区注入P，仅在本次运行有效，避免基础工作区或其他阶段参数覆盖；通过SimulationInput向本模型专用工作区注入C，保留本次算法编号和配置，不永久改变默认值。
in=in.setModelParameter('StopTime',num2str(P.simulationStopTime_s),'MaxStep',num2str(P.maxStep_s)); % 通过SimulationInput设置此次运行的停止时间、最大步长或误差容差，保持模型文件原配置不被反复改写；续行补齐其余选项。
out=sim(in); % 运行已配置的SimulationInput并取得SimulationOutput，包含时间与命名信号日志；结果保存为仿真输出或当前函数输出，具体按所在函数接口解释。
data.time=out.sim_data.time; data.values=out.sim_data.signals.values; % 设置或记录保存仿真时间或控制器采样时间数组，单位s；两者采样网格可能不同。
data.controllerTime=out.controller_data.time; % 设置或记录保存仿真时间或控制器采样时间数组，单位s；两者采样网格可能不同。
data.controller=out.controller_data.signals.values; % 从控制器Structure With Time日志提取16路数值矩阵；其采样网格不同于28路连续物理日志。
assert(all(round(data.controller(data.controllerTime>2*C.Ts,16))==C.method), ... % 对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过。
    'SimulationInput method override was not applied'); % 按当前数组或调用约定继续列出SimulationInput method override was not applied；保持此顺序可确保接口、图例或日志列对应。
metrics=advanced_metrics(data,P,C); % 按当前方法和停车判据计算统一指标，保留未停车、饱和与失败信息；结果保存为当前仿真指标结构或各方法的指标集合。
end % 结束当前通过SimulationInput运行一个05算法配置，提取日志并计算指标，不永久改变SLX的语句块；返回上一层流程，不额外产生控制信号或数值状态。
