%% Compare the original PI controller with the filtered PID controller
P = em_arresting_params(); % 载入02大型论文趋势模型的质量、速度、等效索与速度环参数；结果保存为当前模型物理、控制和统计参数结构P。
modelPI = "EM_Arresting_Prelim"; % 计算或保存本阶段PI基准模型名称。
modelPID = "EM_Arresting_PID"; % 计算或保存本阶段带滤波PID模型名称。

inPI = Simulink.SimulationInput(modelPI); % 创建独立仿真输入对象，后续参数覆盖只作用于此次运行而不永久保存到模型；返回值保存在inPI。
inPI = inPI.setVariable("P",P,'Workspace',inPI.ModelName); % 通过SimulationInput向本模型专用工作区注入P，仅在本次运行有效，避免基础工作区或其他阶段参数覆盖。
inPI = inPI.setModelParameter( ... % 通过SimulationInput设置此次运行的停止时间、最大步长或误差容差，保持模型文件原配置不被反复改写；续行补齐其余选项。
    "StopTime", num2str(P.stopTime), ... % 继续设置仿真终止时间表达式，实际停车仍由速度阈值另行统计；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分；字段顺序与前面表头或格式串保持一致。
    "MaxStep", num2str(P.maxStep)); % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；字段顺序与前面表头或格式串保持一致。
outPI = sim(inPI); % 运行已配置的SimulationInput并取得SimulationOutput，包含时间与命名信号日志；返回值保存在outPI。

inPID = Simulink.SimulationInput(modelPID); % 创建独立仿真输入对象，后续参数覆盖只作用于此次运行而不永久保存到模型；返回值保存在inPID。
inPID = inPID.setVariable("P",P,'Workspace',inPID.ModelName); % 通过SimulationInput向本模型专用工作区注入P，仅在本次运行有效，避免基础工作区或其他阶段参数覆盖。
inPID = inPID.setModelParameter( ... % 通过SimulationInput设置此次运行的停止时间、最大步长或误差容差，保持模型文件原配置不被反复改写；续行补齐其余选项。
    "StopTime", num2str(P.stopTime), ... % 继续设置仿真终止时间表达式，实际停车仍由速度阈值另行统计；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分；字段顺序与前面表头或格式串保持一致。
    "MaxStep", num2str(P.maxStep)); % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；字段顺序与前面表头或格式串保持一致。
outPID = sim(inPID); % 运行已配置的SimulationInput并取得SimulationOutput，包含时间与命名信号日志；返回值保存在outPID。

piData = extractSignals(outPI); % 计算或保存PI控制器对应的完整信号集合。
pidData = extractSignals(outPID); % 计算或保存PID控制器对应的完整信号集合。
piMetrics = calculateMetrics(piData); % 计算或保存PI对应的停车、张力、误差和转矩指标。
pidMetrics = calculateMetrics(pidData); % 计算或保存PID对应的同口径指标，便于和PI比较。

metricNames = [ ... % 计算或保存按表格行顺序排列的指标字段名；表达式在下一行继续。
    "StopTime_s"; ... % 按当前数组或调用约定继续列出达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；保持此顺序可确保接口、图例或日志列对应。
    "StopDistance_m"; ... % 按当前数组或调用约定继续列出停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；保持此顺序可确保接口、图例或日志列对应。
    "PeakTension_N"; ... % 按当前数组或调用约定继续列出统计区间内最大索张力，单位N；保持此顺序可确保接口、图例或日志列对应。
    "PeakMeanRatio_0p15_2p70s"; ... % 按当前数组或调用约定继续列出全程张力峰值与0.15～2.70 s窗口均值之比；这是原脚本口径，不代表已复现论文未知取样区间；保持此顺序可确保接口、图例或日志列对应。
    "SpeedRMSE_mps"; ... % 按当前数组或调用约定继续列出速度跟踪均方根误差，单位m/s；旧02按样本均值，新04/05按时间积分；保持此顺序可确保接口、图例或日志列对应。
    "PeakDeceleration_g"; ... % 按当前数组或调用约定继续列出最大减速度除以重力加速度，换成无量纲g倍数；保持此顺序可确保接口、图例或日志列对应。
    "PeakAbsTorque_Nm"]; % 按当前数组或调用约定继续列出控制转矩绝对值的最大值，单位N·m；保持此顺序可确保接口、图例或日志列对应。
piValues = [ ... % 计算或保存与指标字段名顺序对应的PI数值列；表达式在下一行继续。
    piMetrics.StopTime_s; ... % 继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致。
    piMetrics.StopDistance_m; ... % 继续向前述数组或调用传入停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；字段顺序与前面表头或格式串保持一致。
    piMetrics.PeakTension_N; ... % 继续向前述数组或调用传入统计区间内最大索张力，单位N；字段顺序与前面表头或格式串保持一致。
    piMetrics.PeakMeanRatio_0p15_2p70s; ... % 继续向前述数组或调用传入全程张力峰值与0.15～2.70 s窗口均值之比；这是原脚本口径，不代表已复现论文未知取样区间；字段顺序与前面表头或格式串保持一致。
    piMetrics.SpeedRMSE_mps; ... % 继续向前述数组或调用传入速度跟踪均方根误差，单位m/s；旧02按样本均值，新04/05按时间积分；字段顺序与前面表头或格式串保持一致。
    piMetrics.PeakDeceleration_g; ... % 继续向前述数组或调用传入最大减速度除以重力加速度，换成无量纲g倍数；字段顺序与前面表头或格式串保持一致。
    piMetrics.PeakAbsTorque_Nm]; % 继续向前述数组或调用传入控制转矩绝对值的最大值，单位N·m；字段顺序与前面表头或格式串保持一致。
pidValues = [ ... % 计算或保存同顺序的PID数值列；表达式在下一行继续。
    pidMetrics.StopTime_s; ... % 继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致。
    pidMetrics.StopDistance_m; ... % 继续向前述数组或调用传入停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；字段顺序与前面表头或格式串保持一致。
    pidMetrics.PeakTension_N; ... % 继续向前述数组或调用传入统计区间内最大索张力，单位N；字段顺序与前面表头或格式串保持一致。
    pidMetrics.PeakMeanRatio_0p15_2p70s; ... % 继续向前述数组或调用传入全程张力峰值与0.15～2.70 s窗口均值之比；这是原脚本口径，不代表已复现论文未知取样区间；字段顺序与前面表头或格式串保持一致。
    pidMetrics.SpeedRMSE_mps; ... % 继续向前述数组或调用传入速度跟踪均方根误差，单位m/s；旧02按样本均值，新04/05按时间积分；字段顺序与前面表头或格式串保持一致。
    pidMetrics.PeakDeceleration_g; ... % 继续向前述数组或调用传入最大减速度除以重力加速度，换成无量纲g倍数；字段顺序与前面表头或格式串保持一致。
    pidMetrics.PeakAbsTorque_Nm]; % 继续向前述数组或调用传入控制转矩绝对值的最大值，单位N·m；字段顺序与前面表头或格式串保持一致。
changePercent = 100 * (pidValues - piValues) ./ piValues; % 计算或保存逐项计算PID相对PI的变化百分比；正值表示数值增加，不自动等同于性能改善。
comparisonTable = table(metricNames, piValues, pidValues, changePercent, ... % 按列组织变量并设置表头，便于后续保存CSV与逐项查看；返回值保存在comparisonTable。
    VariableNames=["Metric", "PI", "PID", "PID_vs_PI_percent"]); % 计算或保存给结果表逐列指定的字段标题；Metric、PI、PID及相对百分比应与输入数值列对应。
disp(comparisonTable); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。

outputFolder = fullfile(fileparts(mfilename("fullpath")), "..","03_结果与分析"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为本次曲线、指标和MAT数据输出目录。
if ~isfolder(outputFolder) % 判断“~isfolder(outputFolder)”；只有条件成立才执行随后的这一分支，用于当前函数的边界或流程控制。
    mkdir(outputFolder); % 创建当前结果或验证文件夹，为随后保存图表、CSV和MAT数据准备目录。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
writetable(comparisonTable, fullfile(outputFolder, "pi_pid_metrics.csv")); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。

comparisonFigure = figure("Color", "w", "Position", [100 80 1040 900]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在comparisonFigure。
tiledlayout(4, 1, "TileSpacing", "compact", "Padding", "compact"); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(piData.speed.Time, piData.referenceSpeed.Data, "k--", ... % 在当前子图绘制速度、参考、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "LineWidth", 1.4); % 按当前数组或调用约定继续列出LineWidth；保持此顺序可确保接口、图例或日志列对应。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(piData.speed.Time, piData.speed.Data, "b-", "LineWidth", 1.2); % 在当前子图绘制速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
plot(pidData.speed.Time, pidData.speed.Data, "r-", "LineWidth", 1.2); % 在当前子图绘制速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
ylabel("Speed (m/s)"); % 设置纵坐标标签“Speed (m/s)”，用于明确时间、张力、速度或角度的单位。
legend("Reference", "PI", "PID", "Location", "southwest"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title("Aircraft speed"); % 设置当前子图标题“Aircraft speed”，注明所比较的物理量或验证工况。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(piData.tension.Time, piData.tension.Data / 1e5, ... % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "b-", "LineWidth", 1.1); % 按当前数组或调用约定继续列出b-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(pidData.tension.Time, pidData.tension.Data / 1e5, ... % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "r-", "LineWidth", 1.1); % 按当前数组或调用约定继续列出r-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
ylabel("Tension (10^5 N)"); % 设置纵坐标标签“Tension (10^5 N)”，用于明确时间、张力、速度或角度的单位。
legend("PI", "PID", "Location", "northeast"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title("One-side cable tension"); % 设置当前子图标题“One-side cable tension”，注明所比较的物理量或验证工况。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(piData.accel.Time, piData.accel.Data / 9.80665, ... % 在当前子图绘制加速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "b-", "LineWidth", 1.1); % 按当前数组或调用约定继续列出b-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(pidData.accel.Time, pidData.accel.Data / 9.80665, ... % 在当前子图绘制加速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "r-", "LineWidth", 1.1); % 按当前数组或调用约定继续列出r-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
ylabel("Acceleration (g)"); % 设置纵坐标标签“Acceleration (g)”，用于明确时间、张力、速度或角度的单位。
legend("PI", "PID", "Location", "southeast"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title("Aircraft longitudinal acceleration"); % 设置当前子图标题“Aircraft longitudinal acceleration”，注明所比较的物理量或验证工况。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(piData.torque.Time, piData.torque.Data / 1e3, ... % 在当前子图绘制转矩、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "b-", "LineWidth", 1.1); % 按当前数组或调用约定继续列出b-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(pidData.torque.Time, pidData.torque.Data / 1e3, ... % 在当前子图绘制转矩、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "r-", "LineWidth", 1.1); % 按当前数组或调用约定继续列出r-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
ylabel("Torque (kN m)"); % 设置纵坐标标签“Torque (kN m)”，用于明确时间、张力、速度或角度的单位。
legend("PI", "PID", "Location", "best"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title("Motor/drum command torque"); % 设置当前子图标题“Motor/drum command torque”，注明所比较的物理量或验证工况。

exportgraphics(comparisonFigure, ... % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
    fullfile(outputFolder, "pi_pid_comparison.png"), "Resolution", 220); % 补齐导出图片的完整路径，并指定220 dpi分辨率；只影响结果图的清晰度，不改变仿真或指标。
save(fullfile(outputFolder, "pi_pid_comparison.mat"), ... % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
    "P", "piData", "pidData", "piMetrics", "pidMetrics", ... % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。
    "comparisonTable"); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

fprintf("PI stop time: %.3f s; PID stop time: %.3f s\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    piMetrics.StopTime_s, pidMetrics.StopTime_s); % 继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致。
fprintf("Peak tension change: %.2f %%\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    changePercent(metricNames == "PeakTension_N")); % 按指标名称提取峰值张力相对变化百分比，作为上一行格式化输出的数值；负值表示PID相对PI降低。
fprintf("Speed RMSE change: %.2f %%\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    changePercent(metricNames == "SpeedRMSE_mps")); % 按指标名称提取速度跟踪均方根误差的相对变化百分比，补齐上一行输出语句；误差单位在计算比值时抵消。
fprintf("Peak deceleration change: %.2f %%\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    changePercent(metricNames == "PeakDeceleration_g")); % 提取峰值减速度相对变化百分比并完成输出；该变化率比较的是以g归一化后的峰值。

function data = extractSignals(out) % 将SimulationOutput中的命名输出取为带时间的信号对象，方便统一计算与绘图。
data.position = out.yout.get("aircraft_position").Values; % 设置或记录飞机纵向位置timeseries对象，包含时间和位置数据m。
data.speed = out.yout.get("aircraft_speed").Values; % 设置或记录飞机纵向速度timeseries对象，包含时间和速度数据m/s。
data.referenceSpeed = out.yout.get("reference_speed").Values; % 设置或记录参考速度timeseries对象，单位m/s。
data.tension = out.yout.get("cable_tension").Values; % 设置或记录单侧索张力timeseries对象，单位N。
data.accel = out.yout.get("aircraft_accel").Values; % 设置或记录飞机纵向加速度timeseries对象，单位m/s²。
data.torque = out.yout.get("motor_torque").Values; % 设置或记录控制器给卷筒的转矩timeseries对象，单位N·m。
data.drumSpeed = out.yout.get("drum_speed").Values; % 设置或记录实际或参考卷筒角速度timeseries对象，单位rad/s。
data.referenceDrumSpeed = out.yout.get("reference_drum_speed").Values; % 设置或记录实际或参考卷筒角速度timeseries对象，单位rad/s。
end % 结束当前将SimulationOutput中的命名输出取为带时间的信号对象，方便统一计算与绘图的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function metrics = calculateMetrics(data) % 按本算例原有统计口径计算停车、张力、速度误差、减速度与转矩指标。
stopIndex = find(data.speed.Data < 1, 1, "first"); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；结果保存为首次满足停车速度阈值的样本索引。
if isempty(stopIndex) % 停车索引为空意味着没有达到停车判据；后续按本脚本原有约定处理，不应擅自解释为已停车；判定条件为“isempty(stopIndex)”。
    stopIndex = numel(data.speed.Time); % 取得实际元素个数，作为循环上限、样本长度或维度检查依据；结果保存为首次满足停车速度阈值的样本索引。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
comparisonMask = data.tension.Time >= 0.15 & ... % 计算或保存选中论文对比所用0.15～2.70 s张力窗口的逻辑掩码；表达式在下一行继续。
    data.tension.Time <= 2.70; % 为前一行的时间下界条件补上≤2.70 s上界，完成0.15～2.70 s张力统计窗口。
peakTension = max(data.tension.Data); % 对全程张力样本取最大值N，作为峰均比的分子；分母均值另用指定时间窗口计算。

metrics.StopTime_s = data.speed.Time(stopIndex); % 设置或记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定。
metrics.StopDistance_m = data.position.Data(stopIndex); % 设置或记录停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN。
metrics.PeakTension_N = peakTension; % 设置或记录统计区间内最大索张力，单位N。
metrics.PeakMeanRatio_0p15_2p70s = peakTension / ... % 设置或记录全程张力峰值与0.15～2.70 s窗口均值之比；这是原脚本口径，不代表已复现论文未知取样区间；右侧计算表达式在下一物理行继续。
    mean(data.tension.Data(comparisonMask)); % 用选定0.15～2.70 s窗口内的张力样本均值作为分母；分子使用全程峰值，因此需保留这一区间口径区别。
metrics.SpeedRMSE_mps = sqrt(mean( ... % 设置或记录速度跟踪均方根误差，单位m/s；旧02按样本均值，新04/05按时间积分；本旧版本按采样点均值统计，与时间积分口径不同，注释不改变原算法。
    (data.speed.Data - data.referenceSpeed.Data).^2)); % 逐样本计算速度误差平方，并由前面的mean与sqrt完成旧版样本加权RMSE；它与按时间积分的RMSE不同。
metrics.PeakDeceleration_g = -min(data.accel.Data) / 9.80665; % 设置或记录最大减速度除以重力加速度，换成无量纲g倍数。
metrics.PeakAbsTorque_Nm = max(abs(data.torque.Data)); % 设置或记录控制转矩绝对值的最大值，单位N·m。
end % 结束当前按本算例原有统计口径计算停车、张力、速度误差、减速度与转矩指标的语句块；返回上一层流程，不额外产生控制信号或数值状态。
