function M=advanced_mpc_diagnostics(d,C) % 依据实际MPC调度时刻统计调用及失败，避免重复保持的诊断值导致漏计。
% Count actual scheduled upper updates, not changes of held timing values.
% Upper update at t=0 appears at the output after the explicit one-tick delay.
t=d.controllerTime;q=d.controller; % 计算或保存控制器日志采样时间数组s；计算或保存包含退出标记、耗时、松弛及残差的控制器日志矩阵。
phase=(t-C.Ts)/C.mpcTs; % 计算或保存扣除一个内环延迟后，以MPC周期表示的采样相位。
hits=find(t>=C.Ts-1e-9 & abs(phase-round(phase))<1e-7); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；结果保存为对应真正上层MPC更新的控制器日志样本下标。
M.MpcSolves=numel(hits);M.MpcFailures=sum(q(hits,9)<=0); % 设置或记录按50 ms实际调度时刻统计的MPC上层调用次数，包含失败调用；设置或记录退出标记非正的上层调用次数；必须与成功求解分开记录。
M.MpcMeanSolve_ms=mean(q(hits,10));M.MpcMaxSolve_ms=max(q(hits,10)); % 设置或记录quadprog平均或最大求解耗时，单位ms；不包含预测矩阵构造和整体调度耗时；设置或记录quadprog平均或最大求解耗时，单位ms；不包含预测矩阵构造和整体调度耗时。
M.MpcMaxSlack=max(q(:,11));M.MpcMaxConstraintViolation=max(q(:,12)); % 设置或记录MPC预测软边界共同松弛的最大值，无量纲；设置或记录QP约束和变量边界的最大数值残差；用于判断优化结果是否可接受。
end % 结束当前依据实际MPC调度时刻统计调用及失败，避免重复保持的诊断值导致漏计的语句块；返回上一层流程，不额外产生控制信号或数值状态。
