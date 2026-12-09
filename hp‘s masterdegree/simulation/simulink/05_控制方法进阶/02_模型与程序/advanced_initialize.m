function [P,C]=advanced_initialize() % 返回05模型自身的P/C，避免基础工作区残留其他阶段参数时误读取。
model='Arresting_Advanced_Control'; % 指定当前进阶控制模型，而不是按当前文件夹猜测模型。
if bdIsLoaded(model) % 已打开时使用其独立工作区，也保留SimulationInput应用到该工作区的覆盖。
 arresting_model_init(model,false);workspace=get_param(model,'ModelWorkspace'); % 仅在缺失时补齐默认参数，不覆盖正在使用的控制方法与测试工况。
 P=workspace.getVariable('P');C=workspace.getVariable('C'); % 分别取回模型自己的物理参数与控制配置。
else % 模型未打开时返回一套相互匹配的名义参数。
 P=advanced_params();C=advanced_control_config(P); % 用同一物理参数设计默认配置，不读取基础工作区的P或C。
end % 结束已打开模型与未打开模型两种参数获取路径。
end % 结束函数，返回值供调用者查看或显式传入仿真。
