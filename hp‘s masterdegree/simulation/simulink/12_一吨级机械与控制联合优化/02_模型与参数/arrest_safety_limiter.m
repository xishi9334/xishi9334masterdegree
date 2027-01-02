function y = arrest_safety_limiter(u,P) % 限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
%ARREST_SAFETY_LIMITER Software protection layer for MIL simulation.
% u=[iL iR TL TR omegaL omegaR tempL tempR].
iL = min(max(u(1),0),P.currentCommandMax_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为左侧电流命令，单位A。
iR = min(max(u(2),0),P.currentCommandMax_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为右侧电流命令，单位A。
fault = 0; % 计算或保存软件保护位掩码：1张力、2转速、4温度，可按位组合。
if max(u(3),u(4)) > P.tensionTrip_N % 判断“max(u(3),u(4)) > P.tensionTrip_N”；只有条件成立才执行随后的这一分支，用于限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
    fault = bitor(fault,1); % 将故障位1置位，表示张力超过软件阈值；bitor保留此前已置位的其他故障。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if max(u(5),u(6)) > P.overspeedTrip_radps % 判断“max(u(5),u(6)) > P.overspeedTrip_radps”；只有条件成立才执行随后的这一分支，用于限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
    fault = bitor(fault,2); % 将故障位2置位，表示卷筒超速；允许与过张力、过温同时存在。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if max(u(7),u(8)) > P.brakeTripTemperature_degC % 判断“max(u(7),u(8)) > P.brakeTripTemperature_degC”；只有条件成立才执行随后的这一分支，用于限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
    fault = bitor(fault,4); % 将故障位4置位，表示制动器过温；不覆盖已出现的其他保护状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if fault ~= 0 % 保护位掩码非零表示至少一种阈值被触发，需要限制左右输出电流；判定条件为“fault ~= 0”。
    % Symmetric bounded braking is a simulation fallback.  The physical
    % fail-safe policy requires a separate hazard analysis.
    iL = min(iL,P.safeFallbackCurrent_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为左侧电流命令，单位A。
    iR = min(iR,P.safeFallbackCurrent_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为右侧电流命令，单位A。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
y = [iL iR double(fault)]; % 输出限幅及保护后的左右电流A，并把位掩码故障码转为double以适配Simulink向量接口。
end % 结束当前限制电流命令，并在过张力、超速或过温时实施模型内的软件回退的语句块；返回上一层流程，不额外产生控制信号或数值状态。
