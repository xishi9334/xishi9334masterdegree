function [data,metrics] = simulate_pi_pid_20kg(P,controller) % 在04共用参数下运行PI或PID，提取信号并检查有限性与被动转矩边界。
%SIMULATE_PI_PID_20KG Run one controller without changing either SLX file.
arguments % 开始函数输入验证区，后续声明输入尺寸、类型及允许取值；不执行动力学计算。
    P (1,1) struct % 要求输入P为1×1结构体，确保后续按字段读取对象参数而不会收到数值数组。
    controller (1,1) string {mustBeMember(controller,["PI","PID"])} % 要求控制器名称为单个字符串，且只能选PI或PID；非法名称在运行模型前被拒绝。
end % 结束当前输入验证区的语句块；返回上一层流程，不额外产生控制信号或数值状态。
folder = fileparts(mfilename('fullpath')); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径。
if controller == "PI" % 判断“controller == "PI"”；只有条件成立才执行随后的这一分支，用于在04共用参数下运行PI或PID，提取信号并检查有限性与被动转矩边界。
    model = "EM_Arresting_PI_20kg"; % 计算或保存当前要运行或编辑的Simulink模型名称。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    model = "EM_Arresting_PID_20kg"; % 计算或保存当前要运行或编辑的Simulink模型名称。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if bdIsLoaded(model) % 先确认模型是否已经打开，避免同名模型重复加载或误用其他目录副本；判定条件为“bdIsLoaded(model)”。
    assert(strcmpi(get_param(model,'FileName'),fullfile(folder,model+'.slx')), ... % 核对已打开的同名模型是否来自本阶段目录；路径不一致时停止，防止仿真或保存到错误副本。
        'A same-named model is already open from another directory.'); % 按当前数组或调用约定继续列出A same-named model is already open from another directo…；保持此顺序可确保接口、图例或日志列对应。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
addpath(folder,'-begin'); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
in = Simulink.SimulationInput(model); % 创建独立仿真输入对象，后续参数覆盖只作用于此次运行而不永久保存到模型；返回值保存在in。
in = in.setVariable('P',P,'Workspace',in.ModelName); % 通过SimulationInput向本模型专用工作区注入P，仅在本次运行有效，避免基础工作区或其他阶段参数覆盖。
in = in.setModelParameter('StopTime',num2str(P.stopTime,16), ... % 通过SimulationInput设置此次运行的停止时间、最大步长或误差容差，保持模型文件原配置不被反复改写；续行补齐其余选项。
    'MaxStep',num2str(P.maxStep,16),'RelTol','1e-6','AbsTol','1e-8'); % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；字段顺序与前面表头或格式串保持一致；按当前数组或调用约定继续列出RelTol；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出1e-6；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出AbsTol；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出1e-8；保持此顺序可确保接口、图例或日志列对应。
out = sim(in); % 运行已配置的SimulationInput并取得SimulationOutput，包含时间与命名信号日志；结果保存为仿真输出或当前函数输出，具体按所在函数接口解释。
data.time_s = out.yout.get('aircraft_speed').Values.Time; % 设置或记录保存仿真时间或控制器采样时间数组，单位s；两者采样网格可能不同。
names = ["aircraft_position","aircraft_speed","reference_speed", ... % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表；表达式在下一行继续。
    "cable_tension","aircraft_accel","motor_torque", ... % 按当前数组或调用约定继续列出cable_tension；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出aircraft_accel；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出motor_torque；保持此顺序可确保接口、图例或日志列对应。
    "drum_speed","reference_drum_speed","cable_extension", ... % 按当前数组或调用约定继续列出drum_speed；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出reference_drum_speed；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出cable_extension；保持此顺序可确保接口、图例或日志列对应。
    "cable_payout","feedforward_torque","feedback_torque"]; % 按当前数组或调用约定继续列出cable_payout；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出feedforward_torque；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出feedback_torque；保持此顺序可确保接口、图例或日志列对应。
fields = ["position_m","speed_mps","referenceSpeed_mps", ... % 计算或保存结果结构字段名列表，用于按名称逐项存取数据；表达式在下一行继续。
    "tension_N","acceleration_mps2","torque_Nm", ... % 按当前数组或调用约定继续列出保存对应索张力时序，单位N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存纵向加速度时序，单位m/s²；制动时通常为负；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存控制转矩、前馈或反馈转矩时序，单位N·m；保持此顺序可确保接口、图例或日志列对应。
    "drumSpeed_radps","referenceDrumSpeed_radps","extension_m", ... % 按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存索伸长或卷筒放索长度时序，单位m；具体日志连线需核对相应模型；保持此顺序可确保接口、图例或日志列对应。
    "payout_m","feedforwardTorque_Nm","feedbackTorque_Nm"]; % 按当前数组或调用约定继续列出保存索伸长或卷筒放索长度时序，单位m；具体日志连线需核对相应模型；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存控制转矩、前馈或反馈转矩时序，单位N·m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存控制转矩、前馈或反馈转矩时序，单位N·m；保持此顺序可确保接口、图例或日志列对应。
for k=1:numel(names) % 令k遍历“1:numel(names)”，按已固定的名称顺序构建接口或提取信号，保持端口和日志编号一致。
    data.(fields(k)) = out.yout.get(names(k)).Values.Data(:); % 按第k个日志名称提取数值并转为列向量，存入对应字段；这使PI/PID信号能够用同一组名称比较。
    assert(numel(data.(fields(k)))==numel(data.time_s),'Signal lengths differ.'); % 对当前必要条件执行断言，失败时报告“Signal lengths differ.”；只有满足条件才继续保存、运行或记录验证通过。
    assert(all(isfinite(data.(fields(k)))),'Non-finite signal: %s',fields(k)); % 对当前必要条件执行断言，失败时报告“Non-finite signal: %s”；只有满足条件才继续保存、运行或记录验证通过。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
stopIndex = find(data.speed_mps<=P.stopThreshold,1,'first'); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；结果保存为首次满足停车速度阈值的样本索引。
metrics.Stopped = ~isempty(stopIndex); % 设置或记录是否在仿真范围内真正达到停车速度判据；未达到不能冒充已经停车。
if metrics.Stopped % 只在速度首次达到停车阈值时填入真实停车时间与距离；判定条件为“metrics.Stopped”。
    metrics.StopTime_s = data.time_s(stopIndex); % 设置或记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定。
    metrics.StopDistance_m = data.position_m(stopIndex)-P.x0; % 设置或记录停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN。
    metricStopIndex = stopIndex; % 计算或保存有效指标统计区间的末端样本索引。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    metrics.StopTime_s = NaN; % 设置或记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；本分支没有达到停车判据，明确用NaN表示缺失，不能当作0或仿真末时刻。
    metrics.StopDistance_m = NaN; % 设置或记录停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；本分支没有达到停车判据，明确用NaN表示缺失，不能当作0或仿真末时刻。
    metricStopIndex = numel(data.time_s); % 取得实际元素个数，作为循环上限、样本长度或维度检查依据；结果保存为有效指标统计区间的末端样本索引。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
metrics.FinalSpeed_mps = data.speed_mps(end); % 设置或记录仿真结束时的速度，单位m/s；未停车时用它补充说明剩余运动。
metrics.PeakTension_N = max(data.tension_N); % 设置或记录统计区间内最大索张力，单位N。
metrics.PeakDeceleration_mps2 = max(-data.acceleration_mps2(1:metricStopIndex)); % 设置或记录纵向减速度最大幅值，单位m/s²；05限定在运动阶段统计。
metrics.PeakAbsTorque_Nm = max(abs(data.torque_Nm)); % 设置或记录控制转矩绝对值的最大值，单位N·m。
mask = data.time_s<=data.time_s(metricStopIndex); % 计算或保存选取有效时间或信号样本的逻辑掩码。
duration = data.time_s(metricStopIndex)-data.time_s(1); % 计算或保存用于时间加权指标的实际统计时长，单位s。
metrics.SpeedRMSE_mps = sqrt(trapz(data.time_s(mask), ... % 设置或记录速度跟踪均方根误差，单位m/s；旧02按样本均值，新04/05按时间积分；先对误差平方按时间积分并除以有效时长，再开平方，不按变步长样本数平均。
    (data.speed_mps(mask)-data.referenceSpeed_mps(mask)).^2)/duration); % 对运动区间的速度误差平方按时间积分，除以实际统计时长并由上一行sqrt开方，得到m/s的时间加权RMSE。
settled = data.time_s>=P.metricStart & data.time_s<=P.metricEnd; % 计算或保存落在稳态张力统计窗口中的样本掩码。
metrics.SettledMeanTension_N = trapz(data.time_s(settled), ... % 设置或记录指定稳态时间窗内的时间平均张力，单位N；使用梯形时间积分累计，而不是简单统计样本数量。
    data.tension_N(settled))/(data.time_s(find(settled,1,'last'))- ... % 对稳态窗口内张力作时间积分，再开始计算窗口实际持续时间作为分母，下一行补上起点。
    data.time_s(find(settled,1,'first'))); % 从稳态窗口末时刻减去首时刻，完成时间平均张力的归一化分母，单位s。
metrics.SettledPeakMeanRatio = max(data.tension_N(settled))/metrics.SettledMeanTension_N; % 设置或记录稳态时间窗内的峰值张力与平均张力之比，无量纲。
metrics.BrakeSaturation_percent = 100*trapz(data.time_s(mask), ... % 设置或记录有效运动区间制动转矩达到负向限幅的时间百分比；使用梯形时间积分累计，而不是简单统计样本数量。
    double(data.torque_Nm(mask)<=P.torqueMin+1e-5))/duration; % 将达到负向转矩限幅的布尔标记转成0/1并按时间积分，除以有效运动时长；前面的100将比例换成百分比。
metrics.PassiveTorqueOK = all(data.torque_Nm<=1e-8) && ... % 设置或记录检查转矩始终处于允许的被动制动范围，不产生正向放索助力；右侧计算表达式在下一物理行继续。
    all(data.torque_Nm>=P.torqueMin-1e-8); % 补齐被动转矩检查下界，允许1e−8数值容差，和上一行的非正转矩条件共同验证转矩方向与范围。
metrics.NonnegativeTensionOK = all(data.tension_N>=-1e-8); % 设置或记录验证索张力非负；只受拉约束允许极小数值容差。
metrics.MonotoneSpeedOK = all(diff(data.speed_mps)<=1e-7); % 设置或记录检查纵向速度没有超过容差的上升，验证持续制动趋势。
end % 结束当前在04共用参数下运行PI或PID，提取信号并检查有限性与被动转矩边界的语句块；返回上一层流程，不额外产生控制信号或数值状态。
