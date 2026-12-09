%% Simulate and plot the 20 kg constant-current arresting model
modelName = "ConstCurrent_Arrest_20kg"; % 计算或保存当前模型的唯一名称。
P = const_current_arrest_params(); % 载入恒流基线参数并计算所需制动电流、转矩和初始能量；结果保存为当前模型物理、控制和统计参数结构P。

in = Simulink.SimulationInput(modelName); % 创建独立仿真输入对象，后续参数覆盖只作用于此次运行而不永久保存到模型；返回值保存在in。
in = in.setVariable("P",P,'Workspace',in.ModelName); % 通过SimulationInput向本模型专用工作区注入P，仅在本次运行有效，避免基础工作区或其他阶段参数覆盖。
in = in.setModelParameter( ... % 通过SimulationInput设置此次运行的停止时间、最大步长或误差容差，保持模型文件原配置不被反复改写；续行补齐其余选项。
    "StopTime", num2str(P.simulationStopTime_s), ... % 继续设置仿真终止时间表达式，实际停车仍由速度阈值另行统计；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分；字段顺序与前面表头或格式串保持一致。
    "MaxStep", num2str(P.maxStep_s)); % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；字段顺序与前面表头或格式串保持一致。
out = sim(in); % 运行已配置的SimulationInput并取得SimulationOutput，包含时间与命名信号日志；结果保存为仿真输出或当前函数输出，具体按所在函数接口解释。

v = out.speed_mps; % 计算或保存读取出的纵向速度时间序列对象，单位m/s。
x = out.position_m; % 计算或保存MPC八状态、质心位置或待格式化数值，按函数接口区分。
a = out.accel_mps2; % 计算或保存读取出的纵向加速度时间序列对象，单位m/s²。
tensionLeft = out.tension_left_N; % 计算或保存左索张力时间序列对象，单位N。
tensionRight = out.tension_right_N; % 计算或保存右索张力时间序列对象，单位N。
brakeForce = out.brake_force_N; % 计算或保存两侧理想制动张力之和的时间序列，单位N。
currentLeft = out.current_left_A; % 计算或保存左侧电流时间序列，单位A。
currentRight = out.current_right_A; % 计算或保存右侧电流时间序列，单位A。
drumSpeed = out.drum_speed_radps; % 计算或保存卷筒角速度时间序列，单位rad/s。

stopIndex = find(v.Data <= P.stopThreshold_mps, 1, "first"); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；结果保存为首次满足停车速度阈值的样本索引。
if isempty(stopIndex) % 停车索引为空意味着没有达到停车判据；后续按本脚本原有约定处理，不应擅自解释为已停车；判定条件为“isempty(stopIndex)”。
    stopIndex = numel(v.Time); % 取得实际元素个数，作为循环上限、样本长度或维度检查依据；结果保存为首次满足停车速度阈值的样本索引。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

metrics.stopTime_s = v.Time(stopIndex); % 设置或记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定。
metrics.stopDistance_m = x.Data(stopIndex); % 设置或记录当前停车索引对应位置m；本旧版若未达停车阈值会回退末样本索引，不能把该值当作已停车距离。
metrics.peakDeceleration_mps2 = -min(a.Data); % 设置或记录纵向减速度最大幅值，单位m/s²；05限定在运动阶段统计。
metrics.peakDeceleration_g = metrics.peakDeceleration_mps2 / P.gravity_mps2; % 设置或记录最大减速度除以重力加速度，换成无量纲g倍数。
metrics.tensionPerSide_N = max(tensionLeft.Data); % 设置或记录恒流基线每侧理想索张力，单位N；将总制动力按制动器数量均分。
metrics.totalBrakeForce_N = max(brakeForce.Data); % 对左右制动力之和的全程样本取最大值，记录总制动力峰值N；恒流理想模型的运动段基本保持恒定。
metrics.constantCurrentPerSide_A = currentLeft.Data(1); % 设置或记录恒流基线每侧电流A，取仿真电流记录的首个样本。
metrics.provisionalCommand_V = P.provisionalCommand_V; % 设置或记录暂定0～5 V模拟给定，单位V；线性电压电流映射仍需实物标定。
metrics.initialDrumSpeed_rpm = drumSpeed.Data(1) * 60 / (2*pi); % 设置或记录初始卷筒角速度换算成r/min，便于与设备额定转速比较。

active = v.Data > P.stopThreshold_mps; % 计算或保存从开始到停车判据时刻的样本索引或运动状态掩码。
brakePower_W = brakeForce.Data .* v.Data; % 计算或保存理想制动力乘速度所得的吸收功率，单位W。
rollingPower_W = P.rollingForce_N .* v.Data; % 计算或保存滚动阻力乘速度所得的耗散功率，单位W。
metrics.brakeEnergy_J = trapz(v.Time(active), brakePower_W(active)); % 设置或记录运动期间制动功率的时间积分，单位J；使用梯形时间积分累计，而不是简单统计样本数量。
metrics.rollingEnergy_J = trapz(v.Time(active), rollingPower_W(active)); % 设置或记录运动期间滚阻功率的时间积分，单位J；使用梯形时间积分累计，而不是简单统计样本数量。
metrics.energyBalance_J = metrics.brakeEnergy_J + metrics.rollingEnergy_J; % 设置或记录制动器吸收能量与滚阻耗散能量之和，单位J，用于和初始动能核对。
metrics.initialKineticEnergy_J = P.initialKineticEnergy_J; % 设置或记录无人机初始平动动能，单位J；采用m×v0²/2核算能量。

% Keep generated data one level below this learning folder.
outputFolder = fullfile(fileparts(mfilename("fullpath")), "..","03_结果与分析"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为本次曲线、指标和MAT数据输出目录。
if ~isfolder(outputFolder) % 判断“~isfolder(outputFolder)”；只有条件成立才执行随后的这一分支，用于当前函数的边界或流程控制。
    mkdir(outputFolder); % 创建当前结果或验证文件夹，为随后保存图表、CSV和MAT数据准备目录。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

mainFigure = figure("Color", "w", "Position", [80 80 1050 760]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在mainFigure。
tiledlayout(2, 2, "TileSpacing", "compact", "Padding", "compact"); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(v.Time, v.Data, "b-", "LineWidth", 1.6); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
xline(P.targetStopTime_s, "k--", "Target 10 s"); % 在名义目标停车时刻画竖直参考线，用于和实际停车时间对照；该线不会强制模型在此时停止。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
ylabel("Speed (m/s)"); % 设置纵坐标标签“Speed (m/s)”，用于明确时间、张力、速度或角度的单位。
title("Aircraft speed"); % 设置当前子图标题“Aircraft speed”，注明所比较的物理量或验证工况。
xlim([0 P.simulationStopTime_s]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
ylim([0 21]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(x.Time, x.Data, "Color", [0.85 0.33 0.10], "LineWidth", 1.6); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
ylabel("Distance (m)"); % 设置纵坐标标签“Distance (m)”，用于明确时间、张力、速度或角度的单位。
title("Arresting distance"); % 设置当前子图标题“Arresting distance”，注明所比较的物理量或验证工况。
xlim([0 P.simulationStopTime_s]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot([0 P.simulationStopTime_s], ... % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    [P.tensionPerSide_N P.tensionPerSide_N], "b-", "LineWidth", 1.5); % 按当前数组或调用约定继续列出b-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot([0 P.simulationStopTime_s], ... % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    [P.tensionPerSide_N P.tensionPerSide_N], "r--", "LineWidth", 1.5); % 按当前数组或调用约定继续列出r--；LineWidth；保持此顺序可确保接口、图例或日志列对应。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
ylabel("Tension (N)"); % 设置纵坐标标签“Tension (N)”，用于明确时间、张力、速度或角度的单位。
title("Ideal cable tension per side"); % 设置当前子图标题“Ideal cable tension per side”，注明所比较的物理量或验证工况。
legend("Left", "Right", "Location", "best"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
xlim([0 P.simulationStopTime_s]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。

nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
yyaxis left; % 将后续曲线切换到左侧纵坐标轴，使电流A与转速r/min等不同单位可在同一子图分别标注。
plot([0 P.simulationStopTime_s], ... % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    [P.constantCurrent_A P.constantCurrent_A], "b-", "LineWidth", 1.5); % 按当前数组或调用约定继续列出b-；LineWidth；保持此顺序可确保接口、图例或日志列对应。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot([0 P.simulationStopTime_s], ... % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    [P.constantCurrent_A P.constantCurrent_A], "r--", "LineWidth", 1.5); % 按当前数组或调用约定继续列出r--；LineWidth；保持此顺序可确保接口、图例或日志列对应。
ylabel("Current (A)"); % 设置纵坐标标签“Current (A)”，用于明确时间、张力、速度或角度的单位。
ylim([0 max(0.8, 1.2*P.constantCurrent_A)]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
yyaxis right; % 将后续曲线切换到右侧纵坐标轴，使电流A与转速r/min等不同单位可在同一子图分别标注。
plot(a.Time, a.Data/P.gravity_mps2, "k-", "LineWidth", 1.3); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
ylabel("Acceleration (g)"); % 设置纵坐标标签“Acceleration (g)”，用于明确时间、张力、速度或角度的单位。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
title("Constant current and deceleration"); % 设置当前子图标题“Constant current and deceleration”，注明所比较的物理量或验证工况。
xlim([0 P.simulationStopTime_s]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。

exportgraphics(mainFigure, fullfile(outputFolder, ... % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
    "constant_current_arrest_results.png"), "Resolution", 220); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

energyFigure = figure("Color", "w", "Position", [130 130 900 500]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在energyFigure。
kineticEnergy_J = 0.5 * P.mass_kg .* v.Data.^2; % 计算或保存由瞬时速度计算的剩余平动动能，单位J。
plot(v.Time, kineticEnergy_J, "k-", "LineWidth", 1.7); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(v.Time, cumtrapz(v.Time, brakePower_W), "b-", "LineWidth", 1.5); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
plot(v.Time, cumtrapz(v.Time, rollingPower_W), "Color", ... % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    [0.85 0.33 0.10], "LineWidth", 1.5); % 按当前数组或调用约定继续列出LineWidth；保持此顺序可确保接口、图例或日志列对应。
grid on; % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
ylabel("Energy (J)"); % 设置纵坐标标签“Energy (J)”，用于明确时间、张力、速度或角度的单位。
title("Energy balance"); % 设置当前子图标题“Energy balance”，注明所比较的物理量或验证工况。
legend("Remaining kinetic energy", "Brake dissipation", ... % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
    "Rolling-resistance dissipation", "Location", "best"); % 按当前数组或调用约定继续列出Rolling-resistance dissipation；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Location；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出best；保持此顺序可确保接口、图例或日志列对应。
xlim([0 P.simulationStopTime_s]); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
exportgraphics(energyFigure, fullfile(outputFolder, ... % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
    "constant_current_energy_balance.png"), "Resolution", 220); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

results.time_s = v.Time; % 设置或记录保存仿真时间或控制器采样时间数组，单位s；两者采样网格可能不同。
results.speed_mps = v.Data; % 设置或记录保存纵向速度或对应参考速度时序，单位m/s。
results.position_m = x.Data; % 设置或记录保存纵向位置或以初始质心位置为零点的行程，单位m。
results.acceleration_mps2 = a.Data; % 设置或记录保存纵向加速度时序，单位m/s²；制动时通常为负。
results.tensionLeft_N = tensionLeft.Data; % 设置或记录保存对应索张力时序，单位N。
results.tensionRight_N = tensionRight.Data; % 设置或记录保存对应索张力时序，单位N。
results.brakeForce_N = brakeForce.Data; % 设置或记录总制动力时序，单位N。
results.currentLeft_A = currentLeft.Data; % 设置或记录对应侧实际或恒流模型电流时序，单位A。
results.currentRight_A = currentRight.Data; % 设置或记录对应侧实际或恒流模型电流时序，单位A。
results.drumSpeed_radps = drumSpeed.Data; % 设置或记录保存实际或参考卷筒角速度时序，单位rad/s。
save(fullfile(outputFolder, "constant_current_arrest_results.mat"), ... % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
    "P", "metrics", "results"); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

fprintf("Stop time (v <= %.3f m/s): %.4f s\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    P.stopThreshold_mps, metrics.stopTime_s); % 继续向前述数组或调用传入停车统计的速度阈值，单位m/s；首次达到该阈值才记录停车指标；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致。
fprintf("Stop distance: %.3f m\n", metrics.stopDistance_m); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Constant current per brake: %.6f A\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    metrics.constantCurrentPerSide_A); % 继续向前述数组或调用传入恒流基线每侧电流A，取仿真电流记录的首个样本；字段顺序与前面表头或格式串保持一致。
fprintf("Provisional 0-5 V command: %.3f V\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    metrics.provisionalCommand_V); % 继续向前述数组或调用传入暂定0～5 V模拟给定，单位V；线性电压电流映射仍需实物标定；字段顺序与前面表头或格式串保持一致。
fprintf("Cable tension per side: %.3f N\n", metrics.tensionPerSide_N); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Peak deceleration: %.4f m/s^2 (%.4f g)\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    metrics.peakDeceleration_mps2, metrics.peakDeceleration_g); % 继续向前述数组或调用传入纵向减速度最大幅值，单位m/s²；05限定在运动阶段统计；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入最大减速度除以重力加速度，换成无量纲g倍数；字段顺序与前面表头或格式串保持一致。
fprintf("Energy: initial %.2f J, brake %.2f J, rolling %.2f J, sum %.2f J\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    metrics.initialKineticEnergy_J, metrics.brakeEnergy_J, ... % 继续向前述数组或调用传入无人机初始平动动能，单位J；采用m×v0²/2核算能量；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入运动期间制动功率的时间积分，单位J；字段顺序与前面表头或格式串保持一致。
    metrics.rollingEnergy_J, metrics.energyBalance_J); % 继续向前述数组或调用传入运动期间滚阻功率的时间积分，单位J；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入制动器吸收能量与滚阻耗散能量之和，单位J，用于和初始动能核对；字段顺序与前面表头或格式串保持一致。
