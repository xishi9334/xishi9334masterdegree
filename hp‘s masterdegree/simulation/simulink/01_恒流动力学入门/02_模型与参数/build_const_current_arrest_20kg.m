%% Build the preliminary 20 kg dual-brake arresting model
% This model contains only one-dimensional point-mass dynamics. It ignores
% aerodynamics, pitch/yaw, cable elasticity, drum inertia and brake thermal
% dynamics. Each brake is represented by a linear torque-current gain.

modelName = "ConstCurrent_Arrest_20kg"; % 计算或保存当前模型的唯一名称。
modelFile = fullfile(fileparts(mfilename("fullpath")), modelName + ".slx"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为模型SLX文件绝对路径。
P = const_current_arrest_params(); % 载入恒流基线参数并计算所需制动电流、转矩和初始能量；结果保存为当前模型物理、控制和统计参数结构P。
assignin("base", "P", P); % 把已加载的P放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据。

if bdIsLoaded(modelName) % 先确认模型是否已经打开，避免同名模型重复加载或误用其他目录副本；判定条件为“bdIsLoaded(modelName)”。
    close_system(modelName, 0); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if isfile(modelFile) % 先确认目标文件存在与否，再决定读取、构建或拒绝覆盖；判定条件为“isfile(modelFile)”。
    delete(modelFile); % 删除构建脚本准备覆盖的同名旧模型文件；这是原脚本的重建行为，本次仅解释代码、不执行此删除。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

new_system(modelName); % 创建新的Simulink模型容器；此时还未具备完整物理方块和连线。
open_system(modelName); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。

set_param(modelName, ... % 配置所查询模型图元的实际属性；本行的对象与参数值见左侧调用。
    "Solver", "ode45", ... % 继续设置连续求解器名称，影响积分方法而不是控制算法；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "SolverType", "Variable-step", ... % 继续设置固定或变步长求解策略；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "StopTime", "P.simulationStopTime_s", ... % 继续设置仿真终止时间表达式，实际停车仍由速度阈值另行统计；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "MaxStep", "P.maxStep_s", ... % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "SignalLogging", "on", ... % 继续设置是否启用信号日志；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "ReturnWorkspaceOutputs", "on"); % 继续设置是否以SimulationOutput对象返回仿真结果；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。

% Left brake: constant current -> torque -> cable tension.
add_block("simulink/Sources/Constant", modelName + "/Current_Left", ... % 从标准库添加常量块“Current_Left”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Value", "P.constantCurrent_A", "Position", [40 75 105 105]); % 继续设置常量块输出的数值或参数表达式；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain", modelName + "/Kt_Left", ... % 从标准库添加增益块“Kt_Left”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain", "P.brakeTorqueConstant_NmPerA", ... % 继续设置增益块的乘法系数，用参数表达式保留可调性；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position", [145 70 230 110]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain", modelName + "/TorqueToTension_Left", ... % 从标准库添加增益块“TorqueToTension_Left”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain", "P.transmissionRatio*P.transmissionEfficiency/P.drumRadius_m", ... % 继续设置增益块的乘法系数，用参数表达式保留可调性；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position", [270 70 395 110]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。

% Right brake: identical nominal device, retained as a separate channel.
add_block("simulink/Sources/Constant", modelName + "/Current_Right", ... % 从标准库添加常量块“Current_Right”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Value", "P.constantCurrent_A", "Position", [40 165 105 195]); % 继续设置常量块输出的数值或参数表达式；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain", modelName + "/Kt_Right", ... % 从标准库添加增益块“Kt_Right”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain", "P.brakeTorqueConstant_NmPerA", ... % 继续设置增益块的乘法系数，用参数表达式保留可调性；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position", [145 160 230 200]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain", modelName + "/TorqueToTension_Right", ... % 从标准库添加增益块“TorqueToTension_Right”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain", "P.transmissionRatio*P.transmissionEfficiency/P.drumRadius_m", ... % 继续设置增益块的乘法系数，用参数表达式保留可调性；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position", [270 160 395 200]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。

add_block("simulink/Math Operations/Add", modelName + "/Sum_Cable_Tension", ... % 从标准库添加加减块“Sum_Cable_Tension”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs", "++", "Position", [445 105 475 165]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Sources/Constant", modelName + "/Rolling_Resistance", ... % 从标准库添加常量块“Rolling_Resistance”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Value", "P.rollingForce_N", "Position", [415 235 505 265]); % 继续设置常量块输出的数值或参数表达式；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add", modelName + "/Sum_Resistance", ... % 从标准库添加加减块“Sum_Resistance”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs", "++", "Position", [535 135 565 195]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。

% The force is removed at zero speed so that the point mass cannot reverse.
add_block("simulink/Logic and Bit Operations/Compare To Constant", ... % 从标准库添加CompareTo常量块；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    modelName + "/Aircraft_Moving", "const", "0", "relop", ">", ... % 补齐运动判据块的模型路径，并指定与常数0作大于比较；速度为正时输出1，否则输出0。
    "Position", [655 245 770 275]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Product", modelName + "/Apply_While_Moving", ... % 从标准库添加乘法块“Apply_While_Moving”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs", "**", "Position", [610 145 650 185]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain", modelName + "/ForceToAcceleration", ... % 从标准库添加增益块“ForceToAcceleration”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain", "-1/P.mass_kg", "Position", [700 140 800 190]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator", modelName + "/Aircraft_Speed", ... % 从标准库添加积分器块“Aircraft_Speed”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition", "P.initialSpeed_mps", ... % 继续设置积分状态的初始值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "LimitOutput", "on", "LowerSaturationLimit", "0", ... % 继续设置是否限制积分状态输出，避免速度反向或积分状态无限增长；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置积分输出下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "UpperSaturationLimit", "inf", "Position", [845 140 885 180]); % 继续设置积分输出上界；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator", modelName + "/Aircraft_Position", ... % 从标准库添加积分器块“Aircraft_Position”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition", "0", "Position", [945 140 985 180]); % 继续设置积分状态的初始值；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain", modelName + "/Drum_Speed", ... % 从标准库添加增益块“Drum_Speed”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain", "1/P.drumRadius_m", "Position", [925 245 1020 285]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。

% Four-channel scope for quick visual inspection.
add_block("simulink/Sinks/Scope", modelName + "/Main_Scope", ... % 从标准库添加示波器块“Main_Scope”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "NumInputPorts", "4", "Position", [1085 115 1135 245]); % 继续设置示波器输入通道数量；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。

% Simulation outputs used by the result script.
outputNames = [ ... % 计算或保存恒流模型需要写出到工作区的9个信号名，按速度、位移、加速度、张力、电流及卷筒速度排序；表达式在下一行继续。
    "speed_mps", "position_m", "accel_mps2", ... % 按当前数组或调用约定继续列出保存纵向速度或对应参考速度时序，单位m/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存纵向位置或以初始质心位置为零点的行程，单位m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出accel_mps2；保持此顺序可确保接口、图例或日志列对应。
    "tension_left_N", "tension_right_N", "brake_force_N", ... % 按当前数组或调用约定继续列出tension_left_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tension_right_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出brake_force_N；保持此顺序可确保接口、图例或日志列对应。
    "current_left_A", "current_right_A", "drum_speed_radps"]; % 按当前数组或调用约定继续列出current_left_A；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出current_right_A；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出drum_speed_radps；保持此顺序可确保接口、图例或日志列对应。
outputY = [25 65 305 345 385 425 465 505 545]; % 计算或保存各日志块的纵向显示坐标，像素布局不影响信号数值。
for k = 1:numel(outputNames) % 令k遍历“1:numel(outputNames)”，逐项处理恒流模型需要写出到工作区的9个信号名，按速度、位移、加速度、张力、电流及卷筒速度排序。
    add_block("simulink/Sinks/To Workspace", ... % 从标准库添加ToWorkspace块；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
        modelName + "/Log_" + outputNames(k), ... % 按当前信号名创建对应Log_工作区记录块路径，使每个日志变量有独立块而不会覆盖其他通道。
        "VariableName", outputNames(k), "SaveFormat", "Timeseries", ... % 继续设置工作区日志变量名称，供运行脚本按名提取；日志保存格式，决定读取时使用Time/Data还是Structure With Time；与上一行调用共同组成完整块或模型配置。
        "Position", [1100 outputY(k) 1215 outputY(k)+25]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

% Main signal connections.
add_line(modelName, "Current_Left/1", "Kt_Left/1", "autorouting", "on"); % 把“Current_Left/1”连接到“Kt_Left/1”，建立电流左侧1到转矩电流比例左侧1的信号通路。
add_line(modelName, "Kt_Left/1", "TorqueToTension_Left/1", "autorouting", "on"); % 把“Kt_Left/1”连接到“TorqueToTension_Left/1”，建立转矩电流比例左侧1到TorqueToTension左侧1的信号通路。
add_line(modelName, "Current_Right/1", "Kt_Right/1", "autorouting", "on"); % 把“Current_Right/1”连接到“Kt_Right/1”，建立电流右侧1到转矩电流比例右侧1的信号通路。
add_line(modelName, "Kt_Right/1", "TorqueToTension_Right/1", "autorouting", "on"); % 把“Kt_Right/1”连接到“TorqueToTension_Right/1”，建立转矩电流比例右侧1到TorqueToTension右侧1的信号通路。
add_line(modelName, "TorqueToTension_Left/1", "Sum_Cable_Tension/1", "autorouting", "on"); % 把“TorqueToTension_Left/1”连接到“Sum_Cable_Tension/1”，建立TorqueToTension左侧1到求和拦阻索张力1的信号通路。
add_line(modelName, "TorqueToTension_Right/1", "Sum_Cable_Tension/2", "autorouting", "on"); % 把“TorqueToTension_Right/1”连接到“Sum_Cable_Tension/2”，建立TorqueToTension右侧1到求和拦阻索张力2的信号通路。
add_line(modelName, "Sum_Cable_Tension/1", "Sum_Resistance/1", "autorouting", "on"); % 把“Sum_Cable_Tension/1”连接到“Sum_Resistance/1”，建立求和拦阻索张力1到求和阻力1的信号通路。
add_line(modelName, "Rolling_Resistance/1", "Sum_Resistance/2", "autorouting", "on"); % 把“Rolling_Resistance/1”连接到“Sum_Resistance/2”，建立滚阻阻力1到求和阻力2的信号通路。
add_line(modelName, "Sum_Resistance/1", "Apply_While_Moving/1", "autorouting", "on"); % 把“Sum_Resistance/1”连接到“Apply_While_Moving/1”，建立求和阻力1到施加While运动判据1的信号通路。
add_line(modelName, "Aircraft_Speed/1", "Aircraft_Moving/1", "autorouting", "on"); % 把“Aircraft_Speed/1”连接到“Aircraft_Moving/1”，建立飞机速度1到飞机运动判据1的信号通路。
add_line(modelName, "Aircraft_Moving/1", "Apply_While_Moving/2", "autorouting", "on"); % 把“Aircraft_Moving/1”连接到“Apply_While_Moving/2”，建立飞机运动判据1到施加While运动判据2的信号通路。
add_line(modelName, "Apply_While_Moving/1", "ForceToAcceleration/1", "autorouting", "on"); % 把“Apply_While_Moving/1”连接到“ForceToAcceleration/1”，建立施加While运动判据1到ForceToAcceleration1的信号通路。
add_line(modelName, "ForceToAcceleration/1", "Aircraft_Speed/1", "autorouting", "on"); % 把“ForceToAcceleration/1”连接到“Aircraft_Speed/1”，建立ForceToAcceleration1到飞机速度1的信号通路。
add_line(modelName, "Aircraft_Speed/1", "Aircraft_Position/1", "autorouting", "on"); % 把“Aircraft_Speed/1”连接到“Aircraft_Position/1”，建立飞机速度1到飞机位置1的信号通路。
add_line(modelName, "Aircraft_Speed/1", "Drum_Speed/1", "autorouting", "on"); % 把“Aircraft_Speed/1”连接到“Drum_Speed/1”，建立飞机速度1到卷筒速度1的信号通路。

% Scope connections: speed, position, acceleration and total brake force.
add_line(modelName, "Aircraft_Speed/1", "Main_Scope/1", "autorouting", "on"); % 把“Aircraft_Speed/1”连接到“Main_Scope/1”，建立飞机速度1到Main示波器1的信号通路。
add_line(modelName, "Aircraft_Position/1", "Main_Scope/2", "autorouting", "on"); % 把“Aircraft_Position/1”连接到“Main_Scope/2”，建立飞机位置1到Main示波器2的信号通路。
add_line(modelName, "ForceToAcceleration/1", "Main_Scope/3", "autorouting", "on"); % 把“ForceToAcceleration/1”连接到“Main_Scope/3”，建立ForceToAcceleration1到Main示波器3的信号通路。
add_line(modelName, "Sum_Cable_Tension/1", "Main_Scope/4", "autorouting", "on"); % 把“Sum_Cable_Tension/1”连接到“Main_Scope/4”，建立求和拦阻索张力1到Main示波器4的信号通路。

% Logging connections.
sourceBlocks = [ ... % 计算或保存与日志变量顺序一一对应的源块名称列表；表达式在下一行继续。
    "Aircraft_Speed", "Aircraft_Position", "ForceToAcceleration", ... % 按当前数组或调用约定继续列出Aircraft_Speed；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Aircraft_Position；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出ForceToAcceleration；保持此顺序可确保接口、图例或日志列对应。
    "TorqueToTension_Left", "TorqueToTension_Right", "Sum_Cable_Tension", ... % 按当前数组或调用约定继续列出TorqueToTension_Left；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出TorqueToTension_Right；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Sum_Cable_Tension；保持此顺序可确保接口、图例或日志列对应。
    "Current_Left", "Current_Right", "Drum_Speed"]; % 按当前数组或调用约定继续列出Current_Left；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Current_Right；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Drum_Speed；保持此顺序可确保接口、图例或日志列对应。
for k = 1:numel(outputNames) % 令k遍历“1:numel(outputNames)”，逐项处理恒流模型需要写出到工作区的9个信号名，按速度、位移、加速度、张力、电流及卷筒速度排序。
    add_line(modelName, sourceBlocks(k) + "/1", ... % 按表达式给出的源输出端口与目标输入端口接线；循环索引决定当前通道，autorouting只处理显示路径，不增加延迟。
        "Log_" + outputNames(k) + "/1", "autorouting", "on"); % 补齐上一行接线调用的目标端口或自动路由参数；当前字符串指定的通道顺序必须与源输出匹配；补齐上一行接线调用的目标端口或自动路由参数；当前字符串指定的通道顺序必须与源输出匹配；补齐上一行接线调用的目标端口或自动路由参数；当前字符串指定的通道顺序必须与源输出匹配。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

note = char(join([ ... % 计算或保存模型图中显示的说明文字；表达式在下一行继续。
    "Preliminary constant-current model", ... % 按当前数组或调用约定继续列出Preliminary constant-current model；保持此顺序可确保接口、图例或日志列对应。
    "Mass: 20 kg; initial speed: 20 m/s; target stop: 10 s", ... % 按当前数组或调用约定继续列出Mass: 20 kg; initial speed: 20 m/s; target stop: 10 s；保持此顺序可确保接口、图例或日志列对应。
    "Two equal AHB-3 reference brakes; fixed drum radius: 0.10 m", ... % 按当前数组或调用约定继续列出Two equal AHB-3 reference brakes; fixed drum radius: 0.…；保持此顺序可确保接口、图例或日志列对应。
    "Aerodynamics and cable geometry/compliance neglected"], newline)); % 按当前数组或调用约定继续列出Aerodynamics and cable geometry/compliance neglected；保持此顺序可确保接口、图例或日志列对应。
annotation = Simulink.Annotation(modelName, note); % 计算或保存模型顶层说明注释对象。
annotation.Position = [35 315 475 390]; % 将恒流模型说明文字放在给定像素矩形内；此位置仅改变可读布局，不进入动力学计算。

set_param(modelName, "SimulationCommand", "update"); % 配置模型编译更新命令；update只检查和更新图，不表示完成时间仿真；本行的对象与参数值见左侧调用。
save_system(modelName, modelFile); % 将当前模型结构与布局保存到指定SLX路径；这是构建或维护步骤，不应在日常比较时反复重建。
arresting_model_init(modelName,true,true); % 在模型首次保存、获得本地文件路径后安装独立参数加载回调，保证直接打开新SLX也能正确解析常数。
save_system(modelName,modelFile); % 将已安装的初始化回调和独立参数工作区再次保存，确保下次直接打开即可使用。
close_system(modelName, 0); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件。

fprintf("Built model: %s\n", modelFile); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Constant current per brake: %.6f A\n", P.constantCurrent_A); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Provisional 0-5 V command: %.3f V\n", P.provisionalCommand_V); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Initial drum speed: %.1f rpm\n", P.initialDrumSpeed_rpm); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
