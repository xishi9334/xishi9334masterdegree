function C=advanced_control_config(P) % 构造六种方法的控制配置，并计算调度LQR/LQI工作点增益与闭环极点。
% Six selectable algorithms on the same nonlinear Simulink physical plant.
C.method=0; % 设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
C.labels=["固定前馈PI","平滑参考PI","增益调度PI","调度LQR纠偏","调度LQI纠偏","约束MPC"]; % 设置或记录六种控制方法的显示名称数组；编号k对应第k+1个名称。
C.Ts=P.controllerSampleTime_s; % 设置或记录内环离散采样周期，单位s；控制状态按该周期更新。
C.referenceRate_Nps=80; % 设置或记录运动期间每侧张力参考允许的最大变化率，单位N/s。
C.gainSpeedBreakpoints=[0 30 100 200]; % 设置或记录卷筒角速度调度断点，单位rad/s；用于插值比例和积分增益倍率。
C.kpScale=[0.8 0.9 1.1 1.3]; C.kiScale=[0.7 0.8 1.0 1.1]; % 设置或记录不同卷筒转速下的比例或积分增益倍率；无量纲；设置或记录不同卷筒转速下的比例或积分增益倍率；无量纲。
C.gainAngleBreakpoints=[0 0.25 0.65 1]; % 设置或记录索方向纵向投影绝对值的调度断点；无量纲，范围0～1。
C.angleScale=[0.65 0.8 1 1]; % 设置或记录索夹角对应的增益倍率；初始纵向控制能力较弱时减小内环增益。
C.forceGrid_N=[5 15 25 40 55 75]; % 设置或记录用于设计侧向LQR/LQI的纵向制动力工作点，单位N。
C.lqrQ=diag([25 12 15 2]); C.lqrR=0.12; % 设置或记录LQR状态代价权重，对应[y,vy,psi,r]；增大某权重表示更重视该状态误差；设置或记录LQR/LQI横向控制力的代价权重；越大越抑制控制力度。
C.lqiQ=diag([25 12 15 2 0.3]); % 设置或记录LQI增广状态权重，对应[y,vy,psi,r,横向误差积分]。
C.Klqr=zeros(numel(C.forceGrid_N),4); % 设置或记录各制动力工作点对应的LQR反馈增益表；每行有4个状态增益。
C.Klqi=zeros(numel(C.forceGrid_N),5); % 设置或记录各制动力工作点对应的LQI反馈增益表；每行有5个增广状态增益。
C.lqrMaxRealPole=zeros(size(C.forceGrid_N)); % 设置或记录各工作点闭环极点实部的最大值；均小于0才表示相应线性工作点渐近稳定。
C.lqiMaxRealPole=C.lqrMaxRealPole; % 设置或记录各工作点闭环极点实部的最大值；均小于0才表示相应线性工作点渐近稳定。
for k=1:numel(C.forceGrid_N) % 令k遍历“1:numel(C.forceGrid_N)”，逐项处理用于设计侧向LQR/LQI的纵向制动力工作点，单位N。
    A=[0 1 0 0;0 -P.lateralDamping_Nspm/P.mass_kg 0 0; ... % 计算或保存[y,vy,psi,r]对应的4×4连续侧向状态矩阵；表达式在下一行继续。
       0 0 0 1;0 0 -P.hookBehindCG_m*C.forceGrid_N(k)/P.yawInertia_kgm2 -P.yawDamping_NmspRad/P.yawInertia_kgm2]; % 补齐4×4侧向A矩阵：psi导数等于r，r导数含纵向制动经后置尾钩产生的恢复项−hF/J及偏航阻尼−b/J。
    B=[0;1/P.mass_kg;0;-P.hookBehindCG_m/P.yawInertia_kgm2]; % 计算或保存横向索力对vy及r导数作用的4×1输入矩阵。
    assert(rank(ctrb(A,B))==4,'Lateral model is not controllable'); % 断言线性工作点可控性矩阵秩为4；不满足时停止LQR/LQI设计，避免对不可控模型给出虚假稳定结论。
    [C.Klqr(k,:),~,poles]=lqr(A,B,C.lqrQ,C.lqrR); % 求解线性二次调节器增益、Riccati解及闭环极点；需以可稳定的工作点模型为基础；按函数签名分别取回C.Klqr(k,:),~,poles，~表示忽略该项输出。
    C.lqrMaxRealPole(k)=max(real(poles)); % 设置或记录各工作点闭环极点实部的最大值；均小于0才表示相应线性工作点渐近稳定。
    sys=ss(A,B,[1 0 0 0],0); % 根据A、B、C、D矩阵构造连续状态空间对象；这里用于指定LQI积分跟踪的横向位置输出；返回值保存在sys。
    [C.Klqi(k,:),~,poles]=lqi(sys,C.lqiQ,C.lqrR); % 在输出误差积分增广模型上设计最优反馈，返回增广状态增益和闭环极点；按函数签名分别取回C.Klqi(k,:),~,poles，~表示忽略该项输出。
    C.lqiMaxRealPole(k)=max(real(poles)); % 设置或记录各工作点闭环极点实部的最大值；均小于0才表示相应线性工作点渐近稳定。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
assert(all(C.lqrMaxRealPole<0)&&all(C.lqiMaxRealPole<0)); % 要求所有设计工作点的闭环极点最大实部均为负；这只验证各线性工作点，不是全局非线性稳定性证明。
C.lateralIntegralMax_ms=0.5; % 设置或记录横向误差积分状态的绝对值上限，单位m·s；字段ms在这里不是毫秒。
C.lateralIntegralLeak_pS=0.05; % 设置或记录横向积分泄漏系数，单位1/s；减轻长期饱和造成的状态积累。
C.mpcTs=0.05; C.horizon=30; % 设置或记录MPC上层采样周期，单位s；应当是内环周期的整数倍；设置或记录MPC预测步数；乘上mpcTs才得到以s表示的预测时域。
C.tensionLag_s=0.12; % Prediction approximation, not identified hardware data.；逐行说明：设置或记录MPC内部张力闭环预测模型的一阶时间常数，单位s；不是已辨识的真实装置数据。
C.mpcQ=diag([0.4 7 20 8 8 1 0.002 0.002]); % 设置或记录八维预测状态的代价矩阵，对应[行程,vx,y,vy,psi,r,TL,TR]。
C.mpcGuidanceWeight=5; % 设置或记录偏离原横向力引导的代价权重；缓解短预测时域中的过度纠偏。
C.mpcInputWeight=0.002; C.mpcRateWeight=0.08; % 设置或记录张力参考幅值的二次惩罚权重；设置或记录相邻MPC控制步张力参考增量的二次惩罚权重。
C.mpcTerminalFactor=4; % 设置或记录预测末端状态代价放大系数；此处不是严格终端停车约束。
C.mpcTensionRate_Nps=C.referenceRate_Nps; % 设置或记录MPC参考变化率硬边界，单位N/s；乘上上层周期得到每步变化限值。
C.mpcPredictedTensionMax_N=50; % 设置或记录MPC预测张力软边界，单位N；真实接索张力仍可能因模型误差超出。
C.mpcLateralSoftBound_m=1.2; % 设置或记录MPC预测横偏软边界，单位m。
C.mpcYawSoftBound_rad=deg2rad(20); % 设置或记录MPC预测偏航角软边界，单位rad。
C.mpcSlackWeight=1e5; % 设置或记录共同无量纲松弛变量的二次惩罚权重；越大越不愿放宽预测软边界。
C.forceMpcFailure=false; % 设置或记录仅供验证使用的强制QP失败开关；开启后走明确记录失败的回退分支。
C.qpOptions=optimoptions('quadprog','Display','off','Algorithm','interior-point-convex', ... % 设置或记录quadprog优化器设置；包含算法、迭代次数及可行性、最优性容差；右侧计算表达式在下一物理行继续。
    'ConstraintTolerance',1e-7,'OptimalityTolerance',1e-6,'MaxIterations',100); % 按当前数组或调用约定继续列出ConstraintTolerance；OptimalityTolerance；MaxIterations；保持此顺序可确保接口、图例或日志列对应。
C.scheduledInner=true; % 设置或记录是否在方法2～5中启用张力PI增益调度的开关。
end % 结束当前构造六种方法的控制配置，并计算调度LQR/LQI工作点增益与闭环极点的语句块；返回上一层流程，不额外产生控制信号或数值状态。
