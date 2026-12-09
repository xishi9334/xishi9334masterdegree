function [P,C]=advanced_initialize() % 为模型初始化取得参数P和配置C，优先保留SimulationInput注入的值。
% InitFcn preserves SimulationInput overrides, defaults only when absent.
if evalin('base','exist(''P'',''var'')') % 判断“evalin('base','exist(''P'',''var'')')”；只有条件成立才执行随后的这一分支，用于为模型初始化取得参数P和配置C，优先保留SimulationInput注入的值。
    P=evalin('base','P'); % 从MATLAB基础工作区取已存在的参数或配置，以保留SimulationInput注入的覆盖值；结果保存为当前模型物理、控制和统计参数结构P。
    assert(isfield(P,'mass_kg')&&isfield(P,'tensionKp_ApN'),'Use START_05 to load this model parameters'); % 对当前必要条件执行断言，失败时报告“Use START_05 to load this model parameters”；只有满足条件才继续保存、运行或记录验证通过。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    P=advanced_params(); % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为当前模型物理、控制和统计参数结构P。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if evalin('base','exist(''C'',''var'')'), C=evalin('base','C');else,C=advanced_control_config(P);end % 当条件“evalin('base','exist(''C'',''var'')')”成立时执行本行分支；从MATLAB基础工作区取已存在的参数或配置，以保留SimulationInput注入的覆盖值；结果保存为05算法配置结构C；当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C。
end % 结束当前为模型初始化取得参数P和配置C，优先保留SimulationInput注入的值的语句块；返回上一层流程，不额外产生控制信号或数值状态。
