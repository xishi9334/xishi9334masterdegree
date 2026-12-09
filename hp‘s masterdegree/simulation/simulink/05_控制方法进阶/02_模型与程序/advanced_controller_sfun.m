function advanced_controller_sfun(block) % 把控制步进函数封装成Simulink Level 2离散S函数，每个块实例独立保存状态。
% Level-2 discrete controller: explicit per-instance states, no persistents.
block.NumDialogPrms=2; % 声明S函数需要两个对话框参数：物理参数P与控制配置C；正常编译时必须同时提供。
% During block insertion FunctionName is assigned before Parameters. Only
% that editor-only initialization can temporarily have no dialog values.
sample=0.005; % 计算或保存S函数离散采样周期s；创建块尚未赋对话框参数时暂用0.005，正常编译由P提供。
try % 开始捕获本段可预期的编辑或参数访问异常；正常成功时直接继续，不将失败伪装成有效仿真结果。
    P=block.DialogPrm(1).Data; % 计算或保存当前模型物理、控制和统计参数结构P。
    if isstruct(P),sample=P.controllerSampleTime_s;end % 当条件“isstruct(P)”成立时执行本行分支；计算或保存S函数离散采样周期s；创建块尚未赋对话框参数时暂用0.005，正常编译由P提供。
catch % 进入紧邻try的异常处理分支；此处保留或处理原始错误信息，具体恢复动作见随后代码。
    % Actual compilation requires both dialog parameters and validates them.
end % 结束当前异常捕获区的语句块；返回上一层流程，不额外产生控制信号或数值状态。
block.NumInputPorts=1; block.NumOutputPorts=1; % 设定S函数输入或输出端口数量；这里用单个向量端口传递整组测量或命令；设定S函数输入或输出端口数量；这里用单个向量端口传递整组测量或命令。
block.SetPreCompInpPortInfoToDynamic; block.SetPreCompOutPortInfoToDynamic; % 先把S函数端口属性设为动态传播，随后再明确本模型输入12维、输出16维的固定接口；先把S函数端口属性设为动态传播，随后再明确本模型输入12维、输出16维的固定接口。
block.InputPort(1).Dimensions=12; block.InputPort(1).DirectFeedthrough=false; % 指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致；声明当前输出不直接依赖当前输入；输出使用上一控制步保持值，从结构上保留一个采样周期延迟并避免代数环。
block.OutputPort(1).Dimensions=16; % 指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致。
block.SampleTimes=[sample 0]; % 设定S函数离散采样周期与零相位偏移；该周期控制回调触发，不等于连续物理求解器的最大步长。
block.SimStateCompliance='DefaultSimState'; % 采用默认SimState状态保存规则，让Simulink按Dwork状态管理仿真状态恢复。
block.RegBlockMethod('PostPropagationSetup',@post); % 注册S函数的“PostPropagationSetup”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
block.RegBlockMethod('InitializeConditions',@init); % 注册S函数的“InitializeConditions”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
block.RegBlockMethod('Outputs',@outputs); % 注册S函数的“Outputs”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
block.RegBlockMethod('Update',@update); % 注册S函数的“Update”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
end % 结束当前把控制步进函数封装成Simulink Level 2离散S函数，每个块实例独立保存状态的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function post(b) % 在信号维度传播结束后为控制器分配独立Dwork离散状态。
b.NumDworks=2; % 为S函数声明两个独立Dwork区域：控制器离散记忆和上一控制步保持的输出。
b.Dwork(1).Name='ControllerMemory'; b.Dwork(1).Dimensions=12; % 给Dwork状态区命名，便于调试时区分积分、上次参考等控制记忆与保持输出；指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致。
b.Dwork(2).Name='HeldOutputs'; b.Dwork(2).Dimensions=16; % 给Dwork状态区命名，便于调试时区分积分、上次参考等控制记忆与保持输出；指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致。
for k=1:2, b.Dwork(k).DatatypeID=0; b.Dwork(k).Complexity='Real'; b.Dwork(k).UsedAsDiscState=true; end % 令k遍历“1:2”，逐项处理1:2；将该Dwork设为double实数并标记为离散状态，使Simulink正确初始化、保存和更新每个控制器实例；将此Dwork声明为离散状态，避免不同实例或不同仿真之间共享隐式持久缓存。
end % 结束当前在信号维度传播结束后为控制器分配独立Dwork离散状态的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function init(b) % 在每次仿真开始或重置时清零控制记忆和保持输出。
b.Dwork(1).Data=zeros(12,1); b.Dwork(2).Data=zeros(16,1); % 在仿真开始时把对应状态区清零，防止上次仿真的积分、参考或诊断残留到新工况；在仿真开始时把对应状态区清零，防止上次仿真的积分、参考或诊断残留到新工况。
end % 结束当前在每次仿真开始或重置时清零控制记忆和保持输出的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function outputs(b), b.OutputPort(1).Data=b.Dwork(2).Data; end % 把上一控制步保持的16维结果送到输出端口，显式保留一个控制周期延迟；同一物理行还完成其简短实现并结束该函数。
function update(b) % 在采样时刻读取测量、计算控制步并写回Dwork状态与保持输出。
[out,z]=advanced_controller_step(b.CurrentTime,b.InputPort(1).Data(:)',b.Dwork(1).Data, ... % 根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态；按函数签名分别取回out,z，~表示忽略该项输出。
    b.DialogPrm(1).Data,b.DialogPrm(2).Data); % 给控制步进函数传入该S函数实例的物理参数P与控制配置C；不是跨实例共享的隐藏持久状态。
b.Dwork(1).Data=z; b.Dwork(2).Data=out; % 在对应S函数回调中复制或保存实际向量数据；输出回调读取保持值，更新回调写入下一步状态和命令；在对应S函数回调中复制或保存实际向量数据；输出回调读取保持值，更新回调写入下一步状态和命令。
end % 结束当前在采样时刻读取测量、计算控制步并写回Dwork状态与保持输出的语句块；返回上一层流程，不额外产生控制信号或数值状态。
