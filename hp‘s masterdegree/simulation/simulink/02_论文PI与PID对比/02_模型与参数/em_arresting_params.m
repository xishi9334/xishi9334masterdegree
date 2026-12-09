function P = em_arresting_params() % 定义02大型论文趋势算例参数，未公开的对象参数仍为辨识或拟合值。
%EM_ARRESTING_PARAMS Parameters for the preliminary arresting model.
%
% Values explicitly reported by Zhang Xiaoxu et al. (2016):
%   aircraft mass Ma = 24000 kg, initial speed V0 = 80 m/s.
%
% All remaining values are preliminary identification parameters. They are
% kept here, rather than hidden inside the model, because the paper does not
% report the data needed for an exact numerical reproduction.

P.Ma = 24000;          % kg, reported in the paper；逐行说明：设置或记录无人机质量，单位kg；在动力学中把合力换算为加速度。
P.V0 = 80;             % m/s, reported in the paper；逐行说明：设置或记录接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。

P.xFinal = 120;        % m, inferred from about 3 s stopping time；逐行说明：设置或记录参考停车距离，单位m；用于距离速度包线和名义减速度计算。
P.Lo = 15;             % m, one-side half span; preliminary benchmark value；逐行说明：设置或记录左右导向点间距的一半，单位m；决定索夹角与横向控制能力。
P.x0 = 0;              % m, engagement starts at the runway centreline；逐行说明：设置或记录纵向位置初值，单位m；04统计停车距离时需减去该初值。
P.FH = 0;              % N, thrust/aerodynamic resultant neglected in v1；逐行说明：设置或记录作用于纵向的其他合力，单位N；02忽略该项，04用负值近似滚动阻力。

P.rDrum = 0.75;        % m, effective fixed drum radius (to be identified)；逐行说明：设置或记录卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。
P.JDrum = 1450;        % kg*m^2, curve-matched reflected inertia；逐行说明：设置或记录卷筒及传动折算惯量，单位kg·m²；显著影响接索瞬间的放索响应。
P.BDrum = 180;         % N*m*s/rad, viscous loss (numerical/physical damping)；逐行说明：设置或记录卷筒黏性阻尼，单位N·m·s/rad；产生反向损耗转矩。

P.tensionPreload = 0.80e5; % N per side, estimated from Fig. 7 initial level；逐行说明：设置或记录每侧等效预张力，单位N；是论文式一维模型的初始建模假设。
P.cableStiffness = 5.25e4; % N/m, fitted system-level effective stiffness；逐行说明：设置或记录等效索及串联缓冲器的轴向刚度，单位N/m；尚需拉伸试验辨识。
P.cableDamping = 3.0e3;    % N*s/m, fitted effective axial damping；逐行说明：设置或记录等效索的轴向阻尼，单位N·s/m；将相对伸长速度转成阻尼力。

% One-mode surrogate for the bending/kink-wave ripple. This is not a full
% lumped-mass cable; it is an explicitly labelled preliminary approximation.
P.waveFrequencyHz = 13.0;  % Hz, visually matched to Fig. 7 ripple spacing；逐行说明：设置或记录等效索力二阶模态的频率，单位Hz；不是已经辨识的真实索弯折波频率。
P.waveDamping = 0.030;     % -, fitted modal damping ratio；逐行说明：设置或记录等效索力模态的无量纲阻尼比；影响冲击与衰减振荡。

P.Kp = 1.2e4;          % N*m/(rad/s), fitted speed feedback gain；逐行说明：设置或记录卷筒角速度反馈的比例增益；将角速度误差转成控制转矩。
P.Ki = 6.5e3;          % N*m/rad, fitted integral gain；逐行说明：设置或记录卷筒速度反馈积分增益；使角速度误差积累后修正转矩。

% Retuned PID parameters used only by EM_Arresting_PID.slx. The derivative
% acts on measured drum speed and is first-order filtered to avoid a
% derivative kick from the changing reference trajectory.
P.pidKp = 1.4e4;       % N*m/(rad/s)；逐行说明：设置或记录卷筒角速度反馈的比例增益；将角速度误差转成控制转矩。
P.pidKi = 7.0e3;       % N*m/rad；逐行说明：设置或记录卷筒速度反馈积分增益；使角速度误差积累后修正转矩。
P.pidKd = 25;          % N*m*s/rad；逐行说明：设置或记录实测卷筒速度微分反馈增益；仅用于带滤波的PID模型。
P.pidDerivativeFilter = 20; % rad/s；逐行说明：设置或记录微分滤波器的角频率尺度，单位rad/s；限制高频微分放大。

P.integratorLimit = 40;% rad, simple v1 anti-windup clamp；逐行说明：设置或记录论文式速度环积分状态的幅值界限；属于状态限幅，不等于完整跟踪抗饱和。
P.torqueMin = -6.5e5;  % N*m, braking torque limit；逐行说明：设置或记录理想转矩源的上下边界，单位N·m；04上限为0以禁止辅助放索的正转矩。
P.torqueMax = 1.5e5;   % N*m, payout-assist torque limit；逐行说明：设置或记录理想转矩源的上下边界，单位N·m；04上限为0以禁止辅助放索的正转矩。
P.xRegularization = 12;% m, regularizes the paper's 1/x feedforward term；逐行说明：设置或记录前馈公式的小位移正则化尺度，单位m；避免接索位置为0时出现1/x奇异。
P.releaseDistance = 8; % m, blends motor torque to zero near full stop；逐行说明：设置或记录末段制动释放的距离尺度，单位m。
P.releaseMinimum = 0.95; % -, keeps enough braking during the final approach；逐行说明：设置或记录距离释放系数的最小值；04取1表示不因距离而削弱制动。
P.stopReleaseSpeed = 12; % m/s, blends torque down during the final approach；逐行说明：设置或记录接近停车时释放制动或清零命令的速度尺度，单位m/s；不同模型的处理方式见相应函数。

P.stopTime = 3.2;      % s；逐行说明：设置或记录仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分。
P.maxStep = 1.0e-3;    % s, resolves the retained cable mode；逐行说明：设置或记录变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态。
P.referenceAccel = -(P.V0^2)/(2*P.xFinal); % 设置或记录参考纵向加速度，单位m/s²；负值表示减速。
P.waveOmega = 2*pi*P.waveFrequencyHz; % 设置或记录把等效模态频率换成角频率2πf，单位rad/s。
end % 结束当前定义02大型论文趋势算例参数，未公开的对象参数仍为辨识或拟合值的语句块；返回上一层流程，不额外产生控制信号或数值状态。
