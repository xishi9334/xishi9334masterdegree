%% Run the preliminary electromagnetic arresting model
modelName = "EM_Arresting_Prelim"; % 计算或保存当前模型的唯一名称。
P = em_arresting_params(); % 载入02大型论文趋势模型的质量、速度、等效索与速度环参数；结果保存为当前模型物理、控制和统计参数结构P。

in = Simulink.SimulationInput(modelName); % 创建独立仿真输入对象，后续参数覆盖只作用于此次运行而不永久保存到模型；返回值保存在in。
in = in.setVariable("P",P,'Workspace',in.ModelName); % 通过SimulationInput向本模型专用工作区注入P，仅在本次运行有效，避免基础工作区或其他阶段参数覆盖。
in = in.setModelParameter( ... % 通过SimulationInput设置此次运行的停止时间、最大步长或误差容差，保持模型文件原配置不被反复改写；续行补齐其余选项。
    "StopTime", num2str(P.stopTime), ... % 继续设置仿真终止时间表达式，实际停车仍由速度阈值另行统计；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分；字段顺序与前面表头或格式串保持一致。
    "MaxStep", num2str(P.maxStep)); % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；字段顺序与前面表头或格式串保持一致。
out = sim(in); % 运行已配置的SimulationInput并取得SimulationOutput，包含时间与命名信号日志；结果保存为仿真输出或当前函数输出，具体按所在函数接口解释。

x = out.yout.get("aircraft_position").Values; % 计算或保存MPC八状态、质心位置或待格式化数值，按函数接口区分。
v = out.yout.get("aircraft_speed").Values; % 计算或保存读取出的纵向速度时间序列对象，单位m/s。
vRef = out.yout.get("reference_speed").Values; % 计算或保存按距离包线计算的参考纵向速度，单位m/s。
tension = out.yout.get("cable_tension").Values; % 计算或保存单侧索张力时间序列，单位N。
accel = out.yout.get("aircraft_accel").Values; % 计算或保存纵向加速度时间序列，单位m/s²。
torque = out.yout.get("motor_torque").Values; % 计算或保存控制转矩时间序列，单位N·m。
omega = out.yout.get("drum_speed").Values; % 计算或保存卷筒实测角速度时间序列，单位rad/s。
omegaRef = out.yout.get("reference_drum_speed").Values; % 计算或保存卷筒参考角速度时间序列，单位rad/s。
extension = out.yout.get("cable_extension").Values; % 计算或保存日志中的等效索伸长时间序列，单位m。

stopIndex = find(v.Data < 1, 1, "first"); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；结果保存为首次满足停车速度阈值的样本索引。
if isempty(stopIndex) % 停车索引为空意味着没有达到停车判据；后续按本脚本原有约定处理，不应擅自解释为已停车；判定条件为“isempty(stopIndex)”。
    stopIndex = numel(v.Time); % 取得实际元素个数，作为循环上限、样本长度或维度检查依据；结果保存为首次满足停车速度阈值的样本索引。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
activeMask = v.Data > 5; % 计算或保存纵向速度大于5 m/s的有效拦阻窗口逻辑掩码。
comparisonMask = tension.Time >= 0.15 & tension.Time <= 2.70; % 计算或保存选中论文对比所用0.15～2.70 s张力窗口的逻辑掩码。

metrics.stopTime_s = v.Time(stopIndex); % 设置或记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定。
metrics.stopDistance_m = x.Data(stopIndex); % 设置或记录停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN。
metrics.peakTension_N = max(tension.Data); % 设置或记录统计区间内最大索张力，单位N。
metrics.activeMeanTension_N = mean(tension.Data(activeMask)); % 设置或记录速度大于5 m/s窗口内的样本平均张力，单位N；保持旧脚本统计口径。
metrics.activePeakToMean = metrics.peakTension_N / metrics.activeMeanTension_N; % 设置或记录全程张力峰值除以有效运动窗口平均张力，无量纲，分子分母统计窗口不同需注意。
metrics.comparisonMeanTension_N = mean(tension.Data(comparisonMask)); % 设置或记录论文对比窗口0.15～2.70 s内的样本平均张力，单位N。
metrics.comparisonPeakToMean = metrics.peakTension_N / metrics.comparisonMeanTension_N; % 设置或记录全程张力峰值与0.15～2.70 s窗口均值之比；这是原脚本口径，不代表已复现论文未知取样区间。
metrics.speedRMSE_mps = sqrt(mean((v.Data - vRef.Data).^2)); % 开平方；用于速度包线、向量长度或均方根误差计算；返回值保存在metrics.speedRMSE_mps。
metrics.peakDeceleration_g = -min(accel.Data) / 9.80665; % 设置或记录最大减速度除以重力加速度，换成无量纲g倍数。

outputFolder = fullfile(fileparts(mfilename("fullpath")), "..","03_结果与分析"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为本次曲线、指标和MAT数据输出目录。
if ~isfolder(outputFolder) % 判断“~isfolder(outputFolder)”；只有条件成立才执行随后的这一分支，用于当前函数的边界或流程控制。
    mkdir(outputFolder); % 创建当前结果或验证文件夹，为随后保存图表、CSV和MAT数据准备目录。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

paperFigure = figure("Color", "w", "Position", [100 100 900 680]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在paperFigure。
tiledlayout(2, 1, "TileSpacing", "compact", "Padding", "compact"); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(v.Time, vRef.Data, "k--", "LineWidth", 1.5); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(v.Time, v.Data, "b-", "LineWidth", 1.3); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
ylim([0 85]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
ylabel("Speed (m/s)"); % 设置纵坐标标签“Speed (m/s)”，用于明确时间、张力、速度或角度的单位。
legend("Reference", "Simulation", "Location", "southwest"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title("Aircraft speed tracking"); % 设置当前子图标题“Aircraft speed tracking”，注明所比较的物理量或验证工况。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(tension.Time, tension.Data / 1e5, "k-", "LineWidth", 1.1); % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
ylim([0 5]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
ylabel("Cable tension (10^5 N)"); % 设置纵坐标标签“Cable tension (10^5 N)”，用于明确时间、张力、速度或角度的单位。
title("One-side arresting-cable tension"); % 设置当前子图标题“One-side arresting-cable tension”，注明所比较的物理量或验证工况。
exportgraphics(paperFigure, fullfile(outputFolder, ... % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
    "paper_comparison_curves.png"), "Resolution", 220); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

diagnosticFigure = figure("Color", "w", "Position", [140 140 980 760]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在diagnosticFigure。
tiledlayout(3, 1, "TileSpacing", "compact", "Padding", "compact"); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(accel.Time, accel.Data / 9.80665, "LineWidth", 1.1); % 在当前子图绘制加速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
ylabel("Acceleration (g)"); % 设置纵坐标标签“Acceleration (g)”，用于明确时间、张力、速度或角度的单位。
title("Aircraft longitudinal acceleration"); % 设置当前子图标题“Aircraft longitudinal acceleration”，注明所比较的物理量或验证工况。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(torque.Time, torque.Data / 1e3, "LineWidth", 1.1); % 在当前子图绘制转矩、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
ylabel("Torque (kN m)"); % 设置纵坐标标签“Torque (kN m)”，用于明确时间、张力、速度或角度的单位。
title("Motor/drum command torque"); % 设置当前子图标题“Motor/drum command torque”，注明所比较的物理量或验证工况。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(omega.Time, omegaRef.Data, "k--", "LineWidth", 1.3); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(omega.Time, omega.Data, "b-", "LineWidth", 1.1); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
ylabel("Speed (rad/s)"); % 设置纵坐标标签“Speed (rad/s)”，用于明确时间、张力、速度或角度的单位。
legend("Reference", "Simulation", "Location", "best"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title("Drum-speed tracking"); % 设置当前子图标题“Drum-speed tracking”，注明所比较的物理量或验证工况。
exportgraphics(diagnosticFigure, fullfile(outputFolder, ... % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
    "model_diagnostics.png"), "Resolution", 220); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

results.time_s = v.Time; % 设置或记录保存仿真时间或控制器采样时间数组，单位s；两者采样网格可能不同。
results.position_m = x.Data; % 设置或记录保存纵向位置或以初始质心位置为零点的行程，单位m。
results.speed_mps = v.Data; % 设置或记录保存纵向速度或对应参考速度时序，单位m/s。
results.referenceSpeed_mps = vRef.Data; % 设置或记录保存纵向速度或对应参考速度时序，单位m/s。
results.tension_N = tension.Data; % 设置或记录保存对应索张力时序，单位N。
results.acceleration_mps2 = accel.Data; % 设置或记录保存纵向加速度时序，单位m/s²；制动时通常为负。
results.torque_Nm = torque.Data; % 设置或记录保存控制转矩、前馈或反馈转矩时序，单位N·m。
results.drumSpeed_radps = omega.Data; % 设置或记录保存实际或参考卷筒角速度时序，单位rad/s。
results.referenceDrumSpeed_radps = omegaRef.Data; % 设置或记录保存实际或参考卷筒角速度时序，单位rad/s。
results.cableExtension_m = extension.Data; % 设置或记录原论文式模型记录的等效索伸长时序，单位m。
save(fullfile(outputFolder, "em_arresting_results.mat"), ... % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
    "P", "metrics", "results"); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

fprintf("Stop time: %.3f s\n", metrics.stopTime_s); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Stop distance: %.2f m\n", metrics.stopDistance_m); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Peak one-side tension: %.3e N\n", metrics.peakTension_N); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Peak/mean tension (V > 5 m/s): %.3f\n", metrics.activePeakToMean); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Peak/mean tension (0.15-2.70 s): %.3f\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    metrics.comparisonPeakToMean); % 继续向前述数组或调用传入全程张力峰值与0.15～2.70 s窗口均值之比；这是原脚本口径，不代表已复现论文未知取样区间；字段顺序与前面表头或格式串保持一致。
fprintf("Speed RMSE: %.3f m/s\n", metrics.speedRMSE_mps); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Peak deceleration: %.3f g\n", metrics.peakDeceleration_g); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
