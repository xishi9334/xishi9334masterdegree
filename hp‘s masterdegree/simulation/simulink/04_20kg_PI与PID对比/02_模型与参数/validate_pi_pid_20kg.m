function checks = validate_pi_pid_20kg(P,piData,pidData,piMetrics,pidMetrics) % 对04的质量、初速、真实停车、转矩方向、张力与完整时长执行数值检查。
%VALIDATE_PI_PID_20KG Numerical/regression checks, NOT hardware qualification.
names = ["Mass20kg";"InitialSpeed20mps";"BothActuallyStopped"; ... % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表；表达式在下一行继续。
    "StopTime9to11s";"StopDistance90to110m";"PassiveTorqueBounds"; ... % 按当前数组或调用约定继续列出StopTime9to11s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出StopDistance90to110m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出PassiveTorqueBounds；保持此顺序可确保接口、图例或日志列对应。
    "NonnegativeTension";"NoSpeedIncrease";"SimulatedFull12s"]; % 按当前数组或调用约定继续列出验证索张力非负；只受拉约束允许极小数值容差；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出NoSpeedIncrease；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出SimulatedFull12s；保持此顺序可确保接口、图例或日志列对应。
passed = [P.Ma==20; ... % 计算或保存各项数值检查是否通过的布尔列向量；表达式在下一行继续。
    abs(piData.speed_mps(1)-20)<1e-9 && abs(pidData.speed_mps(1)-20)<1e-9; ... % 检查PI和PID的首个速度样本都等于20 m/s，允许1e−9数值误差，确保初始工况一致。
    piMetrics.Stopped && pidMetrics.Stopped; ... % 要求两种算法均真实达到停车速度阈值，而不是仅仿真到结束时刻。
    all([piMetrics.StopTime_s pidMetrics.StopTime_s]>=9 & ... % 检查两种停车时间均不小于9 s，并在下一行补上11 s上界，构成当前数值合理性窗口。
        [piMetrics.StopTime_s pidMetrics.StopTime_s]<=11); ... % 补齐两种停车时间≤11 s条件；这只是默认工况检查，不是所有工况必须达到的实物性能保证。
    all([piMetrics.StopDistance_m pidMetrics.StopDistance_m]>=90 & ... % 检查两种停车距离均至少90 m，并在下一行补上110 m上界，避免明显量纲或参数错误。
        [piMetrics.StopDistance_m pidMetrics.StopDistance_m]<=110); ... % 补齐停车距离≤110 m条件，与前行共同检查默认100 m附近的停车结果。
    piMetrics.PassiveTorqueOK && pidMetrics.PassiveTorqueOK; ... % 两种控制器都必须满足转矩非正且不超过负向制动限幅，不能靠主动正转矩放索获得结果。
    piMetrics.NonnegativeTensionOK && pidMetrics.NonnegativeTensionOK; ... % 两种模型中的索张力都必须满足非负约束，容差仅用于排除浮点微小误差。
    piMetrics.MonotoneSpeedOK && pidMetrics.MonotoneSpeedOK; ... % 要求两种纵向速度均没有超过容差的回升，检查被动制动对象的数值趋势。
    abs(piData.time_s(end)-P.stopTime)<1e-8 && ... % 确认PI仿真记录确实持续到设定终止时间，允许1e−8 s时间误差；下一行继续检查PID。
        abs(pidData.time_s(end)-P.stopTime)<1e-8]; % 确认PID也完整运行至设定时长，并结束本组检查布尔向量定义。
checks=table(names,passed,VariableNames=["Check","Passed"]); % 按列组织变量并设置表头，便于后续保存CSV与逐项查看；结果保存为逐项检查名称及通过标记组成的验证表。
assert(all(passed),'20 kg numerical regression checks failed.'); % 对当前必要条件执行断言，失败时报告“20 kg numerical regression checks failed.”；只有满足条件才继续保存、运行或记录验证通过。
end % 结束当前对04的质量、初速、真实停车、转矩方向、张力与完整时长执行数值检查的语句块；返回上一层流程，不额外产生控制信号或数值状态。
