function P = em_arresting_20kg_params() % 定义04小型卷筒速度PI/PID算例及统一指标口径，不代表严格动力学相似缩比。
%EM_ARRESTING_20KG_PARAMS 20 kg adaptation of the paper-style PI/PID plant.
% All small-rig values below are explicit DESIGN ASSUMPTIONS, not values
% reported in the paper or calibrated data from the user's hardware.
% This is a symmetric 1-D speed-loop study, not the stage-03 tension loop.

%% UAV and longitudinal stopping reference
P.Ma = 20;                         % kg；逐行说明：设置或记录无人机质量，单位kg；在动力学中把合力换算为加速度。
P.V0 = 20;                         % m/s；逐行说明：设置或记录接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。
P.targetStopTime = 10;              % s: reference, not a forced simulation end；逐行说明：设置或记录名义停车时间，单位s；用于生成参考，不代表仿真被强制在此停车。
P.xFinal = P.V0*P.targetStopTime/2; % m: 100 m for constant reference deceleration；逐行说明：设置或记录参考停车距离，单位m；用于距离速度包线和名义减速度计算。
P.x0 = 0;                          % m: transverse cable engagement line；逐行说明：设置或记录纵向位置初值，单位m；04统计停车距离时需减去该初值。
P.Lo = 5;                          % m: one-side fairlead half-span；逐行说明：设置或记录左右导向点间距的一半，单位m；决定索夹角与横向控制能力。
P.gravity = 9.80665;                % m/s^2；逐行说明：设置或记录重力加速度，单位m/s²；用于滚阻和以g为单位的指标换算。
P.rollingCoefficient = 0.012;       % placeholder: replace by coast-down test；逐行说明：设置或记录无量纲滚动阻力系数；当前为待滑行试验辨识的工程假设。
P.FH = -P.rollingCoefficient*P.Ma*P.gravity; % 设置或记录作用于纵向的其他合力，单位N；02忽略该项，04用负值近似滚动阻力。
% The inherited force-balance block applies this constant rolling force.
% Velocity is lower-clamped at zero; post-stop acceleration output is not a
% static contact-force model. Stop metrics use only the moving interval.

%% Effective cable and drum (same nominal scale as stage 03)
P.rDrum = 0.10;                    % m, assumed fixed winding radius；逐行说明：设置或记录卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。
P.JDrum = 0.003;                   % kg*m^2, placeholder reflected inertia；逐行说明：设置或记录卷筒及传动折算惯量，单位kg·m²；显著影响接索瞬间的放索响应。
P.BDrum = 0.002;                   % N*m*s/rad, placeholder viscous loss；逐行说明：设置或记录卷筒黏性阻尼，单位N·m·s/rad；产生反向损耗转矩。
P.tensionPreload = 2;              % N per side, assumed engagement preload；逐行说明：设置或记录每侧等效预张力，单位N；是论文式一维模型的初始建模假设。
P.cableStiffness = 800;            % N/m, effective rope + series compliance；逐行说明：设置或记录等效索及串联缓冲器的轴向刚度，单位N/m；尚需拉伸试验辨识。
P.cableDamping = 5;                % N*s/m, effective damping；逐行说明：设置或记录等效索的轴向阻尼，单位N·s/m；将相对伸长速度转成阻尼力。
P.waveFrequencyHz = 40;            % Hz, assumed effective force-mode frequency；逐行说明：设置或记录等效索力二阶模态的频率，单位Hz；不是已经辨识的真实索弯折波频率。
P.waveDamping = 0.70;              % assumed well-damped surrogate, NOT measured；逐行说明：设置或记录等效索力模态的无量纲阻尼比；影响冲击与衰减振荡。
% Sensitivity checks found that the inherited 13 Hz surrogate interacted
% strongly with this much smaller drum. This 40 Hz choice is an algorithm-
% study assumption, not identification of a real bending-wave frequency.

%% Speed PI and measurement-derivative PID
P.Kp = 0.100;                      % N*m/(rad/s)；逐行说明：设置或记录卷筒角速度反馈的比例增益；将角速度误差转成控制转矩。
P.Ki = 0.100;                      % N*m/rad；逐行说明：设置或记录卷筒速度反馈积分增益；使角速度误差积累后修正转矩。
P.pidKp = 0.100;                   % N*m/(rad/s)；逐行说明：设置或记录卷筒角速度反馈的比例增益；将角速度误差转成控制转矩。
P.pidKi = 0.100;                   % N*m/rad；逐行说明：设置或记录卷筒速度反馈积分增益；使角速度误差积累后修正转矩。
P.pidKd = 0.00100;                 % N*m*s/(rad/s)；逐行说明：设置或记录实测卷筒速度微分反馈增益；仅用于带滤波的PID模型。
P.pidDerivativeFilter = 40;        % rad/s；逐行说明：设置或记录微分滤波器的角频率尺度，单位rad/s；限制高频微分放大。
P.integratorLimit = 20;            % rad, inherited state-clamp anti-windup；逐行说明：设置或记录论文式速度环积分状态的幅值界限；属于状态限幅，不等于完整跟踪抗饱和。

%% Passive ideal torque bound, not an identified current-controlled brake
P.torqueMin = -3;                  % N*m per side: negative opposes payout；逐行说明：设置或记录理想转矩源的上下边界，单位N·m；04上限为0以禁止辅助放索的正转矩。
P.torqueMax = 0;                   % N*m: prohibit positive payout assistance；逐行说明：设置或记录理想转矩源的上下边界，单位N·m；04上限为0以禁止辅助放索的正转矩。
P.xRegularization = 0.75;          % m: avoid singular 1/x feedforward at x=0；逐行说明：设置或记录前馈公式的小位移正则化尺度，单位m；避免接索位置为0时出现1/x奇异。
P.releaseDistance = 5;             % m, retained interface; gate minimum = 1；逐行说明：设置或记录末段制动释放的距离尺度，单位m。
P.releaseMinimum = 1;              % no distance-based braking reduction；逐行说明：设置或记录距离释放系数的最小值；04取1表示不因距离而削弱制动。
P.stopReleaseSpeed = 0.05;         % m/s: taper torque only near zero speed；逐行说明：设置或记录接近停车时释放制动或清零命令的速度尺度，单位m/s；不同模型的处理方式见相应函数。

%% Simulation and metric conventions
P.stopTime = 12;                   % s: leave time to observe actual stopping；逐行说明：设置或记录仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分。
P.maxStep = 1e-3;                  % s: resolve the cable surrogate；逐行说明：设置或记录变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态。
P.stopThreshold = 0.10;            % m/s, used for both controllers；逐行说明：设置或记录停车统计的速度阈值，单位m/s；首次达到该阈值才记录停车指标。
P.metricStart = 0.50;              % s, exclude engagement for settled ripple；逐行说明：设置或记录稳态张力统计窗口的起止时刻，单位s；用于避免把接索阶段混入稳态峰均比。
P.metricEnd = 9.0;                 % s；逐行说明：设置或记录稳态张力统计窗口的起止时刻，单位s；用于避免把接索阶段混入稳态峰均比。
P.referenceAccel = -(P.V0^2)/(2*P.xFinal); % 设置或记录参考纵向加速度，单位m/s²；负值表示减速。
P.waveOmega = 2*pi*P.waveFrequencyHz; % 设置或记录把等效模态频率换成角频率2πf，单位rad/s。
end % 结束当前定义04小型卷筒速度PI/PID算例及统一指标口径，不代表严格动力学相似缩比的语句块；返回上一层流程，不额外产生控制信号或数值状态。
