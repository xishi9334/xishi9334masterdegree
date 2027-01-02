function y = arrest_reference_manager(u,P) % 从纵向位置与速度生成距离速度包线、制动力参考和行程。
%ARREST_REFERENCE_MANAGER Distance-based speed and braking-force reference.
% u = [xCG vx].  A constant-deceleration speed envelope is used.
xTravel = max(u(1)-P.initialCGX_m,0); % 由质心纵坐标减初始位置得到行程m，负值截为0，使速度包线从接索起点开始计算。
vx = max(u(2),0); % 读取纵向速度m/s并把负数截为0，当前参考管理只处理向前滑跑与停车。
remainingRatio = max(1-xTravel/P.targetStopDistance_m,0); % 将剩余停车距离除以目标距离形成无量纲比例；超过目标距离后置0，避免后续平方根出现负数。
vRef = P.initialSpeed_mps*sqrt(remainingRatio); % 计算或保存按距离包线计算的参考纵向速度，单位m/s。

rollingForce = P.rollingResistanceCoeff*P.mass_kg*P.gravity_mps2; % 计算或保存滚动阻力幅值，单位N。
feedforwardForce = P.mass_kg*P.nominalDeceleration_mps2-rollingForce; % 计算或保存名义减速需求扣除滚阻后的制动力前馈，单位N。
feedbackForce = P.speedFeedbackGain_Nspm*(vx-vRef); % 计算或保存实际速度相对包线速度产生的制动力修正，单位N。
forceRef = min(max(feedforwardForce+feedbackForce,0), ... % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为纵向制动力参考正幅值，单位N；经过0和最大力限制。
    P.longitudinalForceMax_N); % 完成纵向制动力上限裁剪；上一行max已将下界限制为0，避免提出负的制动幅值。
if vx <= P.stopSpeedThreshold_mps % 判断“vx <= P.stopSpeedThreshold_mps”；只有条件成立才执行随后的这一分支，用于从纵向位置与速度生成距离速度包线、制动力参考和行程。
    forceRef = 0; % 计算或保存纵向制动力参考正幅值，单位N；经过0和最大力限制。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
y = [vRef forceRef xTravel]; % 输出[距离速度参考m/s,纵向制动力正幅值N,相对纵向行程m]，供根层控制与日志使用。
end % 结束当前从纵向位置与速度生成距离速度包线、制动力参考和行程的语句块；返回上一层流程，不额外产生控制信号或数值状态。
