function M=advanced_metrics(d,P,C) % 从28路物理日志和16路控制日志计算统一停车、冲击、纠偏与约束指标。
t=d.time; v=d.values; tc=d.controllerTime; q=d.controller; % 计算或保存物理日志时间数组s；计算或保存按03约定顺序排列的28路物理时序矩阵；计算或保存控制器日志时间，单位s；计算或保存16路控制器命令和诊断时序矩阵。
M.Method=C.method; M.Label=C.labels(C.method+1); % 设置或记录保存控制方法编号或显示名称，使指标表能够对应到具体算法；设置或记录保存控制方法编号或显示名称，使指标表能够对应到具体算法。
i=find(v(:,2)<=P.stopDetectionSpeed_mps,1); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；返回值保存在i。
M.Stopped=~isempty(i); % 设置或记录是否在仿真范围内真正达到停车速度判据；未达到不能冒充已经停车。
if isempty(i), i=numel(t); M.StopTime_s=NaN; M.StopDistance_m=NaN;else,M.StopTime_s=t(i);M.StopDistance_m=v(i,1);end % 当条件“isempty(i)”成立时执行本行分支；取得实际元素个数，作为循环上限、样本长度或维度检查依据；返回值保存在i；设置或记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；本分支没有达到停车判据，明确用NaN表示缺失，不能当作0或仿真末时刻；设置或记录停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；本分支没有达到停车判据，明确用NaN表示缺失，不能当作0或仿真末时刻；当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行；设置或记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；设置或记录停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN。
active=1:i; moving=v(:,2)>P.stopDetectionSpeed_mps; % 计算或保存从开始到停车判据时刻的样本下标集合；计算或保存速度高于停车统计阈值的逻辑掩码。
M.PeakTension_N=max(v(:,9:10),[],'all'); % 设置或记录统计区间内最大索张力，单位N。
M.CapturePeakTension_N=max(v(t<=0.3,9:10),[],'all'); % 设置或记录接索前0.3 s的左右索张力最大值，单位N。
M.PeakDeceleration_mps2=max(-v(moving,4)); % 设置或记录纵向减速度最大幅值，单位m/s²；05限定在运动阶段统计。
M.MaxAbsLateral_m=max(abs(v(active,5))); M.StopLateral_m=v(i,5); % 设置或记录有效运动区间的最大绝对横偏，单位m；与末端误差是不同指标；设置或记录停车判据时刻的横向位置，单位m；保留正负方向。
M.MaxAbsYaw_deg=max(abs(rad2deg(v(active,7)))); M.StopYaw_deg=rad2deg(v(i,7)); % 设置或记录偏航角最大绝对值，单位°；设置或记录停车时的偏航角，单位°；保留正负号。
M.SpeedRMSE_mps=sqrt(trapz(t(active),(v(active,2)-v(active,3)).^2)/max(t(i),eps)); % 设置或记录速度跟踪均方根误差，单位m/s；旧02按样本均值，新04/05按时间积分；先对误差平方按时间积分并除以有效时长，再开平方，不按变步长样本数平均。
M.TensionRMSE_N=sqrt(trapz(t(active),mean((v(active,9:10)-v(active,11:12)).^2,2))/max(t(i),eps)); % 设置或记录左右真实张力相对参考的时间加权均方根误差，单位N；先对误差平方按时间积分并除以有效时长，再开平方，不按变步长样本数平均。
M.PeakCurrent_A=max(v(:,13:14),[],'all'); % 设置或记录左右实际线圈电流中的最大值，单位A。
sat=any(v(:,13:14)>=0.99*P.currentCommandMax_A,2); % 计算或保存实际电流达到命令上限约99%的布尔饱和标记。
M.CurrentSaturation_s=trapz(t,double(sat)); % 设置或记录实际电流接近命令上限的累计时间，单位s；由布尔饱和标记积分获得；使用梯形时间积分累计，而不是简单统计样本数量。
M.FaultDuration_s=trapz(t,double(v(:,22)>0)); % 设置或记录原模型保护故障码非零的累计时间，单位s；使用梯形时间积分累计，而不是简单统计样本数量。
M.PeakAllocationError_N=max(v(:,24)); % 设置或记录所记录期望合力与张力参考投影合力之差的最大值，单位N。
% Ignore exact t=0 initialization and the deliberate stop-to-zero transition.
valid=diff(tc)>1e-10 & tc(2:end)<t(i) & tc(2:end)>C.Ts; % 计算或保存有效的运动采样掩码或当前算法检查是否通过的布尔量。
rates=abs(diff(q(:,3:4))./max(diff(tc),eps)); % 取得绝对值，用于双向峰值、误差或参考变化率幅值统计；结果保存为相邻控制采样之间的张力参考变化率，单位N/s。
if any(valid),M.PeakReferenceRate_Nps=max(rates(valid,:),[],'all');else,M.PeakReferenceRate_Nps=NaN;end % 当条件“any(valid)”成立时执行本行分支；设置或记录运动期间张力参考的最大变化率，单位N/s；不把停车清零的跃变混入此指标；当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行；设置或记录运动期间张力参考的最大变化率，单位N/s；不把停车清零的跃变混入此指标；本分支没有达到停车判据，明确用NaN表示缺失，不能当作0或仿真末时刻。
if C.method==5 % MPC方案需要按独立上层采样时钟求解并保持参考；判定条件为“C.method==5”。
    diagnostics=advanced_mpc_diagnostics(d,C); % 按上层采样相位统计真实MPC调用与失败，而不是按保持诊断的数值变化统计；结果保存为MATLAB代码检查结果或重算的MPC诊断字段，按具体调用来源区分。
    fields=fieldnames(diagnostics); % 取得结构中所有字段名，用于逐项处理参数或诊断指标；结果保存为结果结构字段名列表，用于按名称逐项存取数据。
    for k=1:numel(fields),M.(fields{k})=diagnostics.(fields{k});end % 令k遍历“1:numel(fields)”，逐项处理结果结构字段名列表，用于按名称逐项存取数据。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    M.MpcSolves=0; M.MpcFailures=0; M.MpcMeanSolve_ms=NaN; M.MpcMaxSolve_ms=NaN; % 设置或记录按50 ms实际调度时刻统计的MPC上层调用次数，包含失败调用；设置或记录退出标记非正的上层调用次数；必须与成功求解分开记录；设置或记录quadprog平均或最大求解耗时，单位ms；不包含预测矩阵构造和整体调度耗时；本分支没有达到停车判据，明确用NaN表示缺失，不能当作0或仿真末时刻；设置或记录quadprog平均或最大求解耗时，单位ms；不包含预测矩阵构造和整体调度耗时；本分支没有达到停车判据，明确用NaN表示缺失，不能当作0或仿真末时刻。
    M.MpcMaxSlack=0; M.MpcMaxConstraintViolation=0; % 设置或记录MPC预测软边界共同松弛的最大值，无量纲；设置或记录QP约束和变量边界的最大数值残差；用于判断优化结果是否可接受。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
M.Finite=all(isfinite(v),'all')&&all(isfinite(q),'all'); % 设置或记录检查所有记录状态和控制输出均为有限数，排除NaN与Inf。
M.NonnegativeTension=min(v(:,9:10),[],'all')>=-1e-9; % 设置或记录验证索张力非负；只受拉约束允许极小数值容差。
M.CurrentBounds=min(v(:,13:14),[],'all')>=-1e-8&&M.PeakCurrent_A<=P.currentCommandMax_A+1e-6; % 设置或记录验证实际电流处于非负和命令上限边界内。
M.ReferenceBounds=min(q(:,3:4),[],'all')>=-1e-8&&max(q(:,3:4),[],'all')<=P.tensionReferenceMax_N+1e-6; % 设置或记录验证左右张力参考位于规定张力上下界内。
end % 结束当前从28路物理日志和16路控制日志计算统一停车、冲击、纠偏与约束指标的语句块；返回上一层流程，不额外产生控制信号或数值状态。
