function P = const_current_arrest_params() % 定义恒流质点基线，并由20 kg、20 m/s与目标时间反算理想每侧电流。
%CONST_CURRENT_ARREST_PARAMS Parameters for the 20 kg constant-current model.
%
% The brake reference is the publicly available Magtrol AHB-3 data:
% rated torque 3 N*m, rated current 0.75 A, maximum speed 20000 rpm.
% The torque-current relation is intentionally linear in this first model.

P.mass_kg = 20; % 设置或记录无人机质量，单位kg；在动力学中把合力换算为加速度。
P.initialSpeed_mps = 20; % 设置或记录接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。
P.targetStopTime_s = 10; % 设置或记录名义停车时间，单位s；用于生成参考，不代表仿真被强制在此停车。
P.gravity_mps2 = 9.80665; % 设置或记录重力加速度，单位m/s²；用于滚阻和以g为单位的指标换算。

% Rolling resistance of pneumatic wheels on concrete/asphalt. A value near
% 0.012 is a commonly reported engineering estimate for a smooth hard road.
P.rollingResistanceCoeff = 0.012; % 设置或记录无量纲滚动阻力系数；当前为待滑行试验辨识的工程假设。
P.rollingForce_N = P.rollingResistanceCoeff * P.mass_kg * P.gravity_mps2; % 设置或记录滚动阻力，单位N；按滚阻系数×质量×重力加速度计算。

% Preliminary ideal drum and brake data. The geometry and transmission are
% intentionally collapsed into a fixed effective drum radius in version 1.
P.drumRadius_m = 0.10; % 设置或记录卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。
P.transmissionRatio = 1.0; % 设置或记录传动比；恒流简化模型中用于换算卷筒处的有效转矩。
P.transmissionEfficiency = 1.0; % 设置或记录无量纲传动效率；用于张力前馈到制动电流的换算。
P.numberOfBrakes = 2; % 设置或记录并联工作的制动器数量；把所需总制动力分配到各侧。

P.brakeModel = "Magtrol AHB-3 reference"; % 设置或记录制动器参考型号文字；仅标记建模参考来源，不执行硬件识别。
P.brakeRatedTorque_Nm = 3.0; % 设置或记录制动器参考额定转矩，单位N·m；并非本装置已经实测的标定结果。
P.brakeRatedCurrent_A = 0.750; % 设置或记录对应额定转矩的参考电流，单位A；01与03/05使用的参考额定点不同。
P.brakeMaxSpeed_rpm = 20000; % 设置或记录制动器参考最高转速，单位r/min；后续可用于超速检查。
P.brakeTorqueConstant_NmPerA = ... % 设置或记录转矩对电流的一阶比例系数，单位N·m/A；由参考额定点估算；右侧计算表达式在下一物理行继续。
    P.brakeRatedTorque_Nm / P.brakeRatedCurrent_A; % 继续完成转矩常数计算：参考额定转矩除以额定电流，得到N·m/A的一阶电流转矩比例。

% Choose the constant current from the requested stopping time. The model
% uses two equal cable tensions and an ideal longitudinal force projection.
P.requiredTotalForce_N = ... % 设置或记录按m×v0/目标停车时间反推总阻力，单位N；右侧计算表达式在下一物理行继续。
    P.mass_kg * P.initialSpeed_mps / P.targetStopTime_s; % 按匀减速动量变化率m×v0/t求名义总阻力N，供恒流基线反算电流。
P.requiredBrakeForce_N = max(0, ... % 设置或记录扣除滚阻后仍需制动器承担的总制动力，单位N；最低取0；右侧计算表达式在下一物理行继续。
    P.requiredTotalForce_N - P.rollingForce_N); % 从名义总阻力中扣除滚动阻力，并由上一行max(0,…)保证制动器不承担负的制动力。
P.tensionPerSide_N = P.requiredBrakeForce_N / P.numberOfBrakes; % 设置或记录恒流基线每侧理想索张力，单位N；将总制动力按制动器数量均分。
P.torquePerBrake_Nm = ... % 设置或记录每台制动器需要的转矩，单位N·m；由单侧张力、半径和传动效率换算；右侧计算表达式在下一物理行继续。
    P.tensionPerSide_N * P.drumRadius_m / ... % 将每侧张力N乘卷筒半径m得到卷筒力矩N·m，下一行继续补偿传动比与效率。
    (P.transmissionRatio * P.transmissionEfficiency); % 用传动比与效率乘积作除数，将卷筒需求力矩折算到制动器端。
P.constantCurrent_A = ... % 设置或记录恒流模式每侧电流，单位A；精细模型中用于基准模式，01中由停车目标反算；右侧计算表达式在下一物理行继续。
    P.torquePerBrake_Nm / P.brakeTorqueConstant_NmPerA; % 用每台制动器所需转矩除以转矩电流比例，得到恒流设定值A。

% This voltage is only a provisional mapping for a controller in which
% 0--5 V corresponds linearly to 0--rated current.
P.provisionalCommand_V = ... % 设置或记录暂定0～5 V模拟给定，单位V；线性电压电流映射仍需实物标定；右侧计算表达式在下一物理行继续。
    5 * P.constantCurrent_A / P.brakeRatedCurrent_A; % 按额定电流对应5 V的暂定线性关系换算模拟给定；这是接口假设，不是实测标定曲线。

P.initialDrumSpeed_radps = P.initialSpeed_mps / P.drumRadius_m; % 设置或记录由初始线速度与有效半径估算的初始卷筒角速度，单位rad/s。
P.initialDrumSpeed_rpm = P.initialDrumSpeed_radps * 60 / (2*pi); % 设置或记录初始卷筒角速度换算成r/min，便于与设备额定转速比较。
P.initialKineticEnergy_J = ... % 设置或记录无人机初始平动动能，单位J；采用m×v0²/2核算能量；右侧计算表达式在下一物理行继续。
    0.5 * P.mass_kg * P.initialSpeed_mps^2; % 完成初始平动动能E0=m×v0²/2计算，单位J，用于核对后续制动及滚阻耗能。

P.simulationStopTime_s = 12; % 设置或记录仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分。
P.maxStep_s = 1e-3; % 设置或记录变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态。
P.stopThreshold_mps = 0.01; % 设置或记录停车统计的速度阈值，单位m/s；首次达到该阈值才记录停车指标。
end % 结束当前定义恒流质点基线，并由20 kg、20 m/s与目标时间反算理想每侧电流的语句块；返回上一层流程，不额外产生控制信号或数值状态。
