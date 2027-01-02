function P = detailed_arresting_params() % 集中定义双侧精细模型物理、控制、保护及统计参数，带占位说明的数值仍需辨识。
%DETAILED_ARRESTING_PARAMS Central parameter file for the detailed model.
% Edit this file first when measured data become available.  Parameters
% marked PLACEHOLDER must be identified on the real test rig.

%% Simulation and coordinate convention
P.simulationStopTime_s = 12; % 设置或记录仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分。
P.maxStep_s = 1e-3; % 设置或记录变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态。
P.controllerSampleTime_s = 5e-3; % 设置或记录数字张力控制器采样周期，单位s；与物理积分步长不是同一概念。
P.gravity_mps2 = 9.80665; % 设置或记录重力加速度，单位m/s²；用于滚阻和以g为单位的指标换算。
% x: forward along the runway; y: lateral left; psi: positive nose-left.

%% UAV planar rigid-body model
P.mass_kg = 20; % 设置或记录无人机质量，单位kg；在动力学中把合力换算为加速度。
P.initialSpeed_mps = 20; % 设置或记录接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。
P.initialLateralPosition_m = 0.50; % 设置或记录初始横向偏差，单位m；向左为正，用于偏心拦阻与镜像检查。
P.initialLateralSpeed_mps = 0; % 设置或记录初始横向速度，单位m/s。
P.initialYaw_rad = deg2rad(3); % 设置或记录初始偏航角，单位rad；正号表示机头向左。
P.initialYawRate_radps = 0; % 设置或记录初始偏航角速度，单位rad/s。
P.yawInertia_kgm2 = 1.8;             % PLACEHOLDER: CAD/pendulum test；逐行说明：设置或记录无人机绕质心的偏航惯量，单位kg·m²；当前需由CAD或试验确认。
P.hookBehindCG_m = 0.60;             % PLACEHOLDER: measure on aircraft；逐行说明：设置或记录尾钩位于质心后方的距离，单位m；索横向力通过该力臂产生偏航力矩。
P.initialCGX_m = P.hookBehindCG_m*cos(P.initialYaw_rad); % 设置或记录根据初始偏航与尾钩力臂确定质心纵向初位置，使尾钩位于接索横跨线。
P.rollingResistanceCoeff = 0.012;     % PLACEHOLDER: coast-down test；逐行说明：设置或记录无量纲滚动阻力系数；当前为待滑行试验辨识的工程假设。
P.longitudinalViscous_Nspm = 0.02; % 设置或记录纵向速度阻尼系数，单位N·s/m；产生与纵向速度相反的阻力。
P.lateralDamping_Nspm = 0.8;          % PLACEHOLDER: tire lateral effects；逐行说明：设置或记录横向速度阻尼系数，单位N·s/m；当前为待辨识的轮地侧向近似。
P.yawDamping_NmspRad = 0.25;          % PLACEHOLDER；逐行说明：设置或记录偏航角速度阻尼，单位N·m·s/rad；限制偏航振荡。

%% Arresting geometry
P.anchorX_m = 0; % 设置或记录固定导向点的纵向坐标，单位m。
P.anchorHalfSpan_m = 5.0;             % 10 m between left/right fairleads；逐行说明：设置或记录左右导向点间距的一半，单位m；决定索夹角与横向控制能力。
P.leftAnchorY_m = P.anchorHalfSpan_m; % 设置或记录左侧固定导向点横向坐标，单位m。
P.rightAnchorY_m = -P.anchorHalfSpan_m; % 设置或记录右侧固定导向点横向坐标，单位m。
P.geometryEpsilon_m = 1e-4; % 设置或记录索长计算的最小正数，单位m；防止长度归一化时除以零。
hookX0 = P.initialCGX_m - P.hookBehindCG_m*cos(P.initialYaw_rad); % 计算或保存初始尾钩纵向位置m，由质心位置减后置力臂的纵向投影得到。
hookY0 = P.initialLateralPosition_m - ... % 计算或保存初始尾钩横向位置m，由质心横偏减后置力臂的横向投影得到；表达式在下一行继续。
    P.hookBehindCG_m*sin(P.initialYaw_rad); % 完成初始尾钩横向坐标的力臂投影扣除：yHook0=yCG0−h×sin(psi0)，单位m。
P.cableRestLeft_m = hypot(hookX0-P.anchorX_m, ... % 设置或记录相应侧初始索路长度，单位m；用作柔性索伸长的零点参考；右侧计算表达式在下一物理行继续。
    hookY0-P.leftAnchorY_m); % 用初始尾钩与左导向点的横向距离补齐hypot，求左侧几何初始索长m。
P.cableRestRight_m = hypot(hookX0-P.anchorX_m, ... % 设置或记录相应侧初始索路长度，单位m；用作柔性索伸长的零点参考；右侧计算表达式在下一物理行继续。
    hookY0-P.rightAnchorY_m); % 用初始尾钩与右导向点的横向距离补齐hypot，求右侧几何初始索长m。

%% Cable and drum dynamics
P.cableStiffness_Npm = 800;           % PLACEHOLDER: rope + series buffer test；逐行说明：设置或记录等效索及串联缓冲器的轴向刚度，单位N/m；尚需拉伸试验辨识。
P.cableDamping_Nspm = 5;              % PLACEHOLDER: transient fit；逐行说明：设置或记录等效索的轴向阻尼，单位N·s/m；将相对伸长速度转成阻尼力。
P.cableTensionNumericalMax_N = 200;   % numerical protection, not rating；逐行说明：设置或记录索张力数值保护上限，单位N；不是材料额定强度或已经验证的安全载荷。
P.drumRadius_m = 0.10;                % PLACEHOLDER: measured effective radius；逐行说明：设置或记录卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。
P.drumInertia_kgm2 = 0.003;           % PLACEHOLDER: spin-down/CAD；逐行说明：设置或记录卷筒及传动折算惯量，单位kg·m²；显著影响接索瞬间的放索响应。
P.drumViscous_NmspRad = 0.002;        % PLACEHOLDER；逐行说明：设置或记录卷筒黏性阻尼，单位N·m·s/rad；产生反向损耗转矩。
P.transmissionEfficiency = 0.95;      % PLACEHOLDER；逐行说明：设置或记录无量纲传动效率；用于张力前馈到制动电流的换算。

%% AHB-3M hysteresis brake and CS-500-05P interface
% Public same-family manual: rated 3 N*m at 0.4 A, 60 ohm, 12000 rpm.
P.brakeRatedTorque_Nm = 3.0; % 设置或记录制动器参考额定转矩，单位N·m；并非本装置已经实测的标定结果。
P.brakeRatedCurrent_A = 0.400; % 设置或记录对应额定转矩的参考电流，单位A；01与03/05使用的参考额定点不同。
P.controllerRatedCurrent_A = 0.500; % 设置或记录原恒流驱动器参考最大输出电流，单位A；用于实际电流限幅和电压映射。
P.brakeMaxSpeed_rpm = 12000; % 设置或记录制动器参考最高转速，单位r/min；后续可用于超速检查。
P.brakeMaxSpeed_radps = P.brakeMaxSpeed_rpm*2*pi/60; % 设置或记录把参考最高转速换成角速度，单位rad/s。
P.brakeTorqueConstant_NmPerA = ... % 设置或记录转矩对电流的一阶比例系数，单位N·m/A；由参考额定点估算；右侧计算表达式在下一物理行继续。
    P.brakeRatedTorque_Nm/P.brakeRatedCurrent_A; % 完成精细制动器的额定点线性转矩系数计算，单位N·m/A；它仍需真实台架数据替换。
P.currentBreakpoints_A = [0 0.05 0.10 0.20 0.30 0.40 0.50]; % 设置或记录二维转矩查表的电流断点数组，单位A。
P.speedBreakpoints_radps = [0 100 250 500 800 P.brakeMaxSpeed_radps]; % 设置或记录二维转矩查表的角速度断点数组，单位rad/s。
% Placeholder surface: speed-independent nominal hysteresis torque.
% Replace each row/column with measured torque data; no invented speed
% correction is applied here.
nominalTorque = min(P.currentBreakpoints_A*P.brakeTorqueConstant_NmPerA, ... % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；返回值保存在nominalTorque。
    P.brakeRatedTorque_Nm); % 将额定点线性电流转矩结果限于额定转矩，避免占位查表在大电流区继续无界线性增长。
P.brakeTorqueTable_Nm = repmat(nominalTorque(:), ... % 设置或记录电流与转速对应的制动力矩表，单位N·m；当前为待实测替换的占位表面；右侧计算表达式在下一物理行继续。
    1, numel(P.speedBreakpoints_radps)); % 沿转速断点复制同一电流转矩列，构成当前与转速无关的二维占位表；并非已经测得速度耦合特性。
P.currentActuatorTimeConstant_s = 0.030; % PLACEHOLDER: current step test；逐行说明：设置或记录线圈电流一阶响应时间常数，单位s；描述命令到实际电流的滞后。
P.currentRiseRate_Aps = 3.0;             % PLACEHOLDER；逐行说明：设置或记录电流命令允许的上升斜率，单位A/s。
P.currentFallRate_Aps = -4.0;            % Simulink falling slew is negative；逐行说明：设置或记录电流命令允许的下降斜率，单位A/s；Simulink下降斜率采用负值。
P.commandVoltageMax_V = 5.0; % 设置或记录模拟给定接口满量程电压，单位V；是控制信号幅度而非线圈供电电压。

%% First-order brake thermal model (all PLACEHOLDER until thermal testing)
P.ambientTemperature_degC = 25; % 设置或记录环境温度，单位°C；热模型的散热参考温度。
P.brakeInitialTemperature_degC = 25; % 设置或记录制动器初始温度，单位°C。
P.brakeThermalCapacity_JpK = 850; % 设置或记录制动器等效热容量，单位J/K；把净热流换成温升速率。
P.brakeThermalResistance_KpW = 0.20; % 设置或记录制动器到环境的热阻，单位K/W；决定温差对应的散热功率。
P.brakeDerateStart_degC = 70; % 设置或记录开始热降额的温度，单位°C。
P.brakeTripTemperature_degC = 90; % 设置或记录触发过温保护的温度，单位°C。

%% Sensors and signal conditioning
P.tensionSensorTimeConstant_s = 0.006;  % about 26.5 Hz first-order corner；逐行说明：设置或记录张力测量一阶低通时间常数，单位s；抑制高频波动并引入测量滞后。
P.stateSensorTimeConstant_s = 0.010; % 设置或记录位置、速度及姿态测量滤波时间常数，单位s。
P.tensionSensorRange_N = 100; % 设置或记录张力传感器参考量程，单位N；需与实际传感器标定一致。

%% Longitudinal reference manager
P.targetStopTime_s = 10; % 设置或记录名义停车时间，单位s；用于生成参考，不代表仿真被强制在此停车。
P.targetStopDistance_m = 100; % 设置或记录参考停车距离，单位m；用于距离速度包线和名义减速度计算。
P.nominalDeceleration_mps2 = ... % 设置或记录名义减速度的正幅值，单位m/s²；由v0²/(2×停车距离)计算；右侧计算表达式在下一物理行继续。
    P.initialSpeed_mps^2/(2*P.targetStopDistance_m); % 由v²=2as按目标停车距离求名义减速度正幅值，单位m/s²。
P.speedFeedbackGain_Nspm = 5.0; % 设置或记录纵向速度误差转成制动力修正的增益，单位N·s/m。
P.longitudinalForceMax_N = 75; % 设置或记录纵向制动力参考上限，单位N；防止速度外层提出过大的制动要求。
P.stopSpeedThreshold_mps = 0.05; % 设置或记录低速释放及滚阻使能门限，单位m/s；03/05在vx大于此值时施加滚阻，与0.10m/s停车统计阈值不同。

%% Differential correction controller
% Fy = -Ky*y - Kvy*vy + Kpsi*psi + Kr*r.
% Positive yaw terms account for a hook located behind the CG; re-tune
% after the hook geometry and yaw inertia have been measured.
P.lateralPositionGain_Npm = 8.0; % 设置或记录横向位移反馈增益，单位N/m；偏向左侧时提出向右回中的力。
P.lateralVelocityGain_Nspm = 10.0; % 设置或记录横向速度反馈增益，单位N·s/m；抑制横向运动。
P.yawAngleGain_NpRad = 4.0; % 设置或记录偏航角反馈增益，单位N/rad；符号需结合尾钩位于质心后方的力矩关系理解。
P.yawRateGain_NspRad = 3.0; % 设置或记录偏航角速度反馈增益，单位N·s/rad。
P.lateralForceMax_N = 12; % 设置或记录期望横向索合力的绝对值上限，单位N。

%% Geometry-based tension allocation
P.allocatorRegularization = 0.05; % 设置或记录张力分配的正则化系数；用于缓解初始索路几何接近奇异的问题。
P.allocatorEngageDistance_m = 0.75; % 设置或记录张力分配从0逐渐投入到1的纵向距离尺度，单位m。
P.tensionReferenceMin_N = 0; % 设置或记录左右张力参考的下限或上限，单位N；约束的是参考，不保证真实冲击张力不超限。
P.tensionReferenceMax_N = 30; % 设置或记录左右张力参考的下限或上限，单位N；约束的是参考，不保证真实冲击张力不超限。

%% Independent left/right tension PI controllers
P.tensionKp_ApN = 0.0025; % 设置或记录张力PI比例增益，单位A/N；将瞬时张力误差转成电流修正。
P.tensionKi_ApNs = 0.012; % 设置或记录张力PI积分增益，单位A/(N·s)；积累张力误差以减小稳态偏差。
P.tensionAntiWindupGain_pS = 20; % 设置或记录电流饱和反算增益，单位1/s；把饱和前后命令差反馈至积分器。
P.tensionIntegratorMin_A = -0.20; % 设置或记录张力控制器积分电流状态的边界，单位A。
P.tensionIntegratorMax_A = 0.40; % 设置或记录张力控制器积分电流状态的边界，单位A。
P.currentCommandMin_A = 0; % 设置或记录每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。
P.currentCommandMax_A = P.brakeRatedCurrent_A; % 设置或记录每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。

%% Operating modes used by the comparison script
% 0 = symmetric constant current; 1 = common-mode tension control;
% 2 = common-mode + active differential correction.
P.controlMode = 2; % 设置或记录旧双侧模型控制模式：0恒流、1纵向闭环、2纵向闭环加差动纠偏。
P.constantCurrent_A = 0.251; % 设置或记录恒流模式每侧电流，单位A；精细模型中用于基准模式，01中由停车目标反算。

%% Safety thresholds
P.tensionTrip_N = 55; % 设置或记录真实索张力触发软件保护的阈值，单位N；无法撤回已经发生的瞬间冲击。
P.currentTrip_A = 0.42; % 设置或记录参考过流阈值，单位A；是否实际参与保护需查看安全函数条件，不能仅凭参数存在判断。
P.overspeedTrip_radps = P.brakeMaxSpeed_radps; % 设置或记录卷筒超速软件保护阈值，单位rad/s。
P.safeFallbackCurrent_A = 0.18; % 设置或记录保护触发后允许保留的对称制动电流上限，单位A；实物失效安全策略仍需独立论证。

%% Plot and metric settings
P.stopDetectionSpeed_mps = 0.10; % 设置或记录停车统计的速度阈值，单位m/s；首次达到该阈值才记录停车指标。
%% 一吨级等效系统初步配置，基于总计划2026年11月27日的名义工况
scale = 1000/P.mass_kg; % 原型质量与原20kg对象的比值为50，保持现有几何和速度条件作为初步对照。
P.mass_kg = P.mass_kg*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.yawInertia_kgm2 = P.yawInertia_kgm2*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.longitudinalViscous_Nspm = P.longitudinalViscous_Nspm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.lateralDamping_Nspm = P.lateralDamping_Nspm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.yawDamping_NmspRad = P.yawDamping_NmspRad*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.cableStiffness_Npm = P.cableStiffness_Npm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.cableDamping_Nspm = P.cableDamping_Nspm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.cableTensionNumericalMax_N = P.cableTensionNumericalMax_N*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.drumInertia_kgm2 = P.drumInertia_kgm2*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.drumViscous_NmspRad = P.drumViscous_NmspRad*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.brakeRatedTorque_Nm = P.brakeRatedTorque_Nm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.brakeTorqueConstant_NmPerA = P.brakeTorqueConstant_NmPerA*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.brakeThermalCapacity_JpK = P.brakeThermalCapacity_JpK*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.tensionSensorRange_N = P.tensionSensorRange_N*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.speedFeedbackGain_Nspm = P.speedFeedbackGain_Nspm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.longitudinalForceMax_N = P.longitudinalForceMax_N*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.lateralPositionGain_Npm = P.lateralPositionGain_Npm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.lateralVelocityGain_Nspm = P.lateralVelocityGain_Nspm*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.yawAngleGain_NpRad = P.yawAngleGain_NpRad*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.yawRateGain_NspRad = P.yawRateGain_NspRad*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.lateralForceMax_N = P.lateralForceMax_N*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.tensionReferenceMin_N = P.tensionReferenceMin_N*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.tensionReferenceMax_N = P.tensionReferenceMax_N*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.tensionTrip_N = P.tensionTrip_N*scale; % 按质量比放大对应惯量、载荷或力反馈系数，建立一吨级等效对象。
P.brakeTorqueTable_Nm = P.brakeTorqueTable_Nm*scale; % 力矩表同步放大，保持固定电流下各转速列相同。
P.brakeThermalResistance_KpW = P.brakeThermalResistance_KpW/scale; % 保持热时间常数及按比例放大功率后的温升对照条件，待全尺度装置热设计替换。
P.tensionKp_ApN = P.tensionKp_ApN/scale; % 张力增大50倍时保持同一等效驱动命令幅值。
P.tensionKi_ApNs = P.tensionKi_ApNs/scale; % 积分增益同步调整，保持本次比例对照的离散控制时间尺度。
P.initialEnergy_J = 0.5*P.mass_kg*P.initialSpeed_mps^2; % 初始平动动能200000J，作为本次能量核算输入。
P.meanStoppingForce_N = P.initialEnergy_J/P.targetStopDistance_m; % 目标100m的平均总阻力为2000N，含滚阻贡献。
P.equivalentDriveOnly = true; % 当前电流量为保留接口的等效驱动坐标，具体全尺度驱动器待选型后映射。

%% 阶段07覆盖前面的旧参数，仅下列设置作为本次恒力矩基准。
P.mass_kg=1000; P.initialSpeed_mps=40; P.gravity_mps2=9.81; % 总计划质量、挂索速度和过载换算常数。
P.initialYaw_rad=0; P.initialLateralPosition_m=0; P.initialLateralSpeed_mps=0; P.initialYawRate_radps=0; % 正中挂索，无侧滑和初始转动。
P.initialCGX_m=P.hookBehindCG_m; % 令尾钩位于跨线原点，质心超前一个钩臂。
P.anchorHalfSpan_m=5; P.leftAnchorY_m=5; P.rightAnchorY_m=-5; % 两导向点相距10米。
P.cableRestLeft_m=5; P.cableRestRight_m=5; % 初始无伸长、无预张力。
P.rollingResistanceCoeff=0; P.longitudinalViscous_Nspm=0; P.externalLateralForce_N=0; % 与理论反算一致，机体平动仅受双索作用。
P.drumRadius_m=0.10; P.speedRatio=1; P.transmissionEfficiency=0.95; % 正向放索时制动轴吸收卷筒输出功率的95%。
P.drumInertia_kgm2=0.15; P.drumViscous_NmspRad=0.10; % 沿用总计划中用于敏感性检验的旧卷筒参数。
P.cableStiffness_Npm=40000; P.cableDamping_Nspm=250; % 保留06的单侧集中刚度与阻尼，尚未实测。
P.cableTensionNumericalMax_N=1e6; % 避免旧10 kN数值上限削去瞬态峰值，非容许载荷。
P.controlMode=0; P.constantCurrent_A=0; % 旧控制支路仅监视，恒力矩独立于电流与温度。
P.targetStopDistance_m=70.20; P.targetStopTime_s=3.52; % 理论轨迹比较目标，不约束求解结果。
P.initialEnergy_J=P.mass_kg*P.initialSpeed_mps^2/2; % 初始平动动能800 kJ。
P.meanStoppingForce_N=P.initialEnergy_J/P.targetStopDistance_m; % 整个目标距离上的空间平均阻力。
P.nominalDeceleration_mps2=P.meanStoppingForce_N/P.mass_kg; % 供原参考支路显示的等效减速度。
P.riseMode=3; % 0恒定，1线性，2三次S形，3本侧张力与变化率反馈。
P.riseTime_s=0.40; % 默认采用与第09阶段相同的缓升时间。
P.constantBrake_Nm=600.75; % 反馈模式的标称前馈平台，每侧制动轴单位为牛米。
P.rampCases=[0 0 556.59;1 .4 599.64;2 .4 598.18;3 .4 600.75;2 .25 576.19;3 .25 578.82]; % 每行是模式、缓升时间和前馈平台，逐组匹配70.2米。
P.fbLag=0.008; % 秒，张力变化率估计器的低通时间常数。
P.fbKp=.009; % 张力偏差每增加一牛时的基础减矩量，N·m/N。
P.fbKd=.00026; % 张力上升速度对应的基础减矩增益，N·m·s/N。
P.fbSlope=80000; % N/s，正向张力变化率达到此值时反馈增益加倍。
P.fbMax=675; % N·m，单侧仿真命令上界，并非实物额定参数。
P.tensionSensorRange_N=20000; % 软件量程覆盖四组张力，仅用于记录，未加量化或噪声。
P.energyBrake_Nm=P.transmissionEfficiency*P.initialEnergy_J*P.drumRadius_m/(2*P.speedRatio*(hypot(P.targetStopDistance_m,P.anchorHalfSpan_m)-P.anchorHalfSpan_m)); % 忽略转动、弹性、黏性时的等功恒力矩。
P.simulationStopTime_s=4.4; P.maxStep_s=0.0005; % 留出首次过零余量，主工况最大步长0.5毫秒。

end % 结束当前集中定义双侧精细模型物理、控制、保护及统计参数，带占位说明的数值仍需辨识的语句块；返回上一层流程，不额外产生控制信号或数值状态。
