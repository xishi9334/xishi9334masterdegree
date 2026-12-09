%% Compare three control modes in the same detailed physical plant
modelName = "Detailed_Dual_Brake_Arresting"; % 计算或保存当前模型的唯一名称。
rootFolder = fileparts(mfilename("fullpath")); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为相应模型和程序所在目录。
Pbase = detailed_arresting_params(); % 读取03或05精细对象的集中参数，原始占位值不会在此自动变成实测值；结果保存为三模式共用的物理参数基准。
set(groot,"defaultAxesToolbarVisible","off"); % 设置图窗布局、坐标刻度或显示样式，保证不同方法的绘图比较有清楚的标签与单位。

if ~isfile(fullfile(rootFolder,modelName + ".slx")) % 先确认目标文件存在与否，再决定读取、构建或拒绝覆盖；判定条件为“~isfile(fullfile(rootFolder,modelName + ".slx"))”。
    run(fullfile(rootFolder,"build_detailed_dual_arresting_model.m")); % 运行当前阶段选中的完整脚本；路径由入口定位，可能执行仿真与保存结果，构建脚本则会重建模型。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

channelNames = ["travel_m","vx_mps","vRef_mps","ax_mps2","y_m", ... % 计算或保存精细模型28个日志通道的标准字段名称列表，读取MAT时必须保持相同顺序；表达式在下一行继续。
    "vy_mps","psi_rad","yawRate_radps","tensionLeft_N","tensionRight_N", ... % 按当前数组或调用约定继续列出vy_mps；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出psi_rad；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出yawRate_radps；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存对应索张力时序，单位N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存对应索张力时序，单位N；保持此顺序可确保接口、图例或日志列对应。
    "tensionRefLeft_N","tensionRefRight_N","currentLeft_A","currentRight_A", ... % 按当前数组或调用约定继续列出tensionRefLeft_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tensionRefRight_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出对应侧实际或恒流模型电流时序，单位A；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出对应侧实际或恒流模型电流时序，单位A；保持此顺序可确保接口、图例或日志列对应。
    "omegaLeft_radps","omegaRight_radps","tempLeft_degC","tempRight_degC", ... % 按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tempLeft_degC；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tempRight_degC；保持此顺序可确保接口、图例或日志列对应。
    "forceX_N","forceY_N","forceYRef_N","faultCode","engagementBlend", ... % 按当前数组或调用约定继续列出forceX_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出forceY_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出forceYRef_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出faultCode；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出engagementBlend；保持此顺序可确保接口、图例或日志列对应。
    "allocationError_N","voltageLeft_V","voltageRight_V", ... % 按当前数组或调用约定继续列出allocationError_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出voltageLeft_V；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出voltageRight_V；保持此顺序可确保接口、图例或日志列对应。
    "payoutLeft_m","payoutRight_m"]; % 按当前数组或调用约定继续列出payoutLeft_m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出payoutRight_m；保持此顺序可确保接口、图例或日志列对应。
modeValues = [0 1 2]; % 计算或保存原精细模型要比较的模式编号[0,1,2]，分别为恒流、纵向闭环和差动纠偏。
modeLabels = ["恒流基线","纵向张力闭环","纵向张力闭环 + 差动纠偏"]; % 计算或保存与原三种模式一一对应的中文显示名称。
colors = [0.45 0.45 0.45; 0.00 0.45 0.74; 0.85 0.33 0.10]; % 计算或保存为不同方法分配的绘图颜色矩阵，每行一个RGB颜色。

results = repmat(struct(),numel(modeValues),1); % 复制模板结构或数值数组，保证后续逐方法写入的数据形状一致；结果保存为多种控制模式或方法的完整仿真结果集合。
metrics = repmat(struct(),numel(modeValues),1); % 复制模板结构或数值数组，保证后续逐方法写入的数据形状一致；结果保存为当前仿真指标结构或各方法的指标集合。
for k = 1:numel(modeValues) % 令k遍历“1:numel(modeValues)”，逐项处理原精细模型要比较的模式编号[0,1,2]，分别为恒流、纵向闭环和差动纠偏。
    P = Pbase; % 计算或保存当前模型物理、控制和统计参数结构P。
    P.controlMode = modeValues(k); % 设置或记录旧双侧模型控制模式：0恒流、1纵向闭环、2纵向闭环加差动纠偏。
    in = Simulink.SimulationInput(modelName); % 创建独立仿真输入对象，后续参数覆盖只作用于此次运行而不永久保存到模型；返回值保存在in。
    in = in.setVariable("P",P,'Workspace',in.ModelName); % 通过SimulationInput向本模型专用工作区注入P，仅在本次运行有效，避免基础工作区或其他阶段参数覆盖。
    in = in.setModelParameter("StopTime",num2str(P.simulationStopTime_s), ... % 通过SimulationInput设置此次运行的停止时间、最大步长或误差容差，保持模型文件原配置不被反复改写；续行补齐其余选项。
        "MaxStep",num2str(P.maxStep_s)); % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；继续向前述数组或调用传入变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；字段顺序与前面表头或格式串保持一致。
    out = sim(in); % 运行已配置的SimulationInput并取得SimulationOutput，包含时间与命名信号日志；结果保存为仿真输出或当前函数输出，具体按所在函数接口解释。

    results(k).mode = modeValues(k); % 在当前模式对应的第k个结果结构中记录将本次控制模式编号或中文名称存入结果，确保时序和指标可以对应；索引k确保三种模式的结果不会相互覆盖。
    results(k).label = modeLabels(k); % 在当前模式对应的第k个结果结构中记录将本次控制模式编号或中文名称存入结果，确保时序和指标可以对应；索引k确保三种模式的结果不会相互覆盖。
    results(k).time_s = out.sim_data.time; % 在当前模式对应的第k个结果结构中记录保存仿真时间或控制器采样时间数组，单位s；两者采样网格可能不同；索引k确保三种模式的结果不会相互覆盖。
    values = out.sim_data.signals.values; % 计算或保存sim_data中按约定列顺序保存的物理信号数值矩阵。
    for j = 1:numel(channelNames) % 令j遍历“1:numel(channelNames)”，逐项处理精细模型28个日志通道的标准字段名称列表，读取MAT时必须保持相同顺序。
        results(k).(channelNames(j)) = values(:,j); % 计算或保存多种控制模式或方法的完整仿真结果集合。
    end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

    stopIndex = find(results(k).vx_mps <= P.stopDetectionSpeed_mps,1,"first"); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；结果保存为首次满足停车速度阈值的样本索引。
    if isempty(stopIndex) % 停车索引为空意味着没有达到停车判据；后续按本脚本原有约定处理，不应擅自解释为已停车；判定条件为“isempty(stopIndex)”。
        stopIndex = numel(results(k).time_s); % 取得实际元素个数，作为循环上限、样本长度或维度检查依据；结果保存为首次满足停车速度阈值的样本索引。
        metrics(k).stoppedWithinSimulation = false; % 在当前模式对应的第k个结果结构中记录是否在仿真范围内真正达到停车速度判据；未达到不能冒充已经停车；索引k确保三种模式的结果不会相互覆盖。
    else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
        metrics(k).stoppedWithinSimulation = true; % 在当前模式对应的第k个结果结构中记录是否在仿真范围内真正达到停车速度判据；未达到不能冒充已经停车；索引k确保三种模式的结果不会相互覆盖。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
    metrics(k).mode = modeValues(k); % 在当前模式对应的第k个结果结构中记录将本次控制模式编号或中文名称存入结果，确保时序和指标可以对应；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).label = modeLabels(k); % 在当前模式对应的第k个结果结构中记录将本次控制模式编号或中文名称存入结果，确保时序和指标可以对应；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).stopTime_s = results(k).time_s(stopIndex); % 在当前模式对应的第k个结果结构中记录达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).stopDistance_m = results(k).travel_m(stopIndex); % 在当前模式对应的第k个结果结构中记录停车索引对应行程m；未停车时保存末样本行程，必须结合stoppedWithinSimulation=false解读；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).peakDeceleration_mps2 = -min(results(k).ax_mps2); % 在当前模式对应的第k个结果结构中记录纵向减速度最大幅值，单位m/s²；05限定在运动阶段统计；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).peakDeceleration_g = metrics(k).peakDeceleration_mps2/P.gravity_mps2; % 在当前模式对应的第k个结果结构中记录最大减速度除以重力加速度，换成无量纲g倍数；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).peakTension_N = max([results(k).tensionLeft_N;results(k).tensionRight_N]); % 在当前模式对应的第k个结果结构中记录统计区间内最大索张力，单位N；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).peakCurrent_A = max([results(k).currentLeft_A;results(k).currentRight_A]); % 在当前模式对应的第k个结果结构中记录左右实际线圈电流中的最大值，单位A；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).maxAbsLateralPosition_m = max(abs(results(k).y_m)); % 在当前模式对应的第k个结果结构中记录本脚本全仿真记录的最大绝对横偏m；不同于05截取到停车判据的统计区间；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).finalLateralPosition_m = results(k).y_m(stopIndex); % 在当前模式对应的第k个结果结构中记录停车判据时刻的横向位置，单位m；保留正负方向；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).maxAbsYaw_deg = max(abs(rad2deg(results(k).psi_rad))); % 在当前模式对应的第k个结果结构中记录偏航角最大绝对值，单位°；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).finalYaw_deg = rad2deg(results(k).psi_rad(stopIndex)); % 在当前模式对应的第k个结果结构中记录停车时的偏航角，单位°；保留正负号；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).peakBrakeTemperature_degC = max([results(k).tempLeft_degC;results(k).tempRight_degC]); % 在当前模式对应的第k个结果结构中记录左右制动器温度记录中的峰值，单位°C；索引k确保三种模式的结果不会相互覆盖。
    metrics(k).maxAllocationError_N = max(results(k).allocationError_N); % 在当前模式对应的第k个结果结构中记录所记录期望合力与张力参考投影合力之差的最大值，单位N；索引k确保三种模式的结果不会相互覆盖。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

% Keep generated data one level below this learning folder.
outputFolder = fullfile(rootFolder,"..","03_结果与分析"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为本次曲线、指标和MAT数据输出目录。
if ~isfolder(outputFolder), mkdir(outputFolder); end % 当条件“~isfolder(outputFolder)”成立时执行本行分支；创建当前结果或验证文件夹，为随后保存图表、CSV和MAT数据准备目录。

comparisonFigure = figure("Color","w","Position",[60 40 1250 880]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在comparisonFigure。
tiledlayout(3,2,"TileSpacing","compact","Padding","compact"); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
plotComparison(results,"vx_mps","Speed (m/s)","Longitudinal speed",colors); % 按指定日志字段把三种旧控制模式叠加绘图，标题和纵轴单位由参数指定；未在本行重新仿真。
hold on; plot(results(3).time_s,results(3).vRef_mps,"k--","LineWidth",1.0); % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
plotComparison(results,"travel_m","Travel (m)","Arresting distance",colors); % 按指定日志字段把三种旧控制模式叠加绘图，标题和纵轴单位由参数指定；未在本行重新仿真。
plotComparison(results,"y_m","Lateral position (m)","Lateral correction",colors); % 按指定日志字段把三种旧控制模式叠加绘图，标题和纵轴单位由参数指定；未在本行重新仿真。
plotComparison(results,"psi_rad","Yaw angle (rad)","Yaw response",colors); % 按指定日志字段把三种旧控制模式叠加绘图，标题和纵轴单位由参数指定；未在本行重新仿真。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(results(3).time_s,results(3).tensionLeft_N,"b-","LineWidth",1.3); hold on; % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(results(3).time_s,results(3).tensionRight_N,"r-","LineWidth",1.3); % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
plot(results(3).time_s,results(3).tensionRefLeft_N,"b--","LineWidth",0.9); % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
plot(results(3).time_s,results(3).tensionRefRight_N,"r--","LineWidth",0.9); % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; xlabel("Time (s)"); ylabel("Tension (N)"); title("Mode 2 tension tracking"); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Tension (N)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Mode 2 tension tracking”，注明所比较的物理量或验证工况。
legend("T_L","T_R","T_{L,ref}","T_{R,ref}","Location","best"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(results(3).time_s,results(3).currentLeft_A,"b-","LineWidth",1.3); hold on; % 在当前子图绘制电流、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(results(3).time_s,results(3).currentRight_A,"r-","LineWidth",1.3); % 在当前子图绘制电流、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; xlabel("Time (s)"); ylabel("Current (A)"); title("Mode 2 brake currents"); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Current (A)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Mode 2 brake currents”，注明所比较的物理量或验证工况。
legend("Left","Right","Location","best"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
exportgraphics(comparisonFigure,fullfile(outputFolder,"three_mode_comparison.png"),"Resolution",220); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。

detailFigure = figure("Color","w","Position",[100 70 1250 780]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在detailFigure。
tiledlayout(2,2,"TileSpacing","compact","Padding","compact"); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
stopPlotIndex = find(results(3).vx_mps <= Pbase.stopDetectionSpeed_mps,1,"first"); % 取得满足条件的样本、字段或调度位置；first表示只取首次满足者；返回值保存在stopPlotIndex。
if isempty(stopPlotIndex), stopPlotIndex = numel(results(3).time_s); end % 当条件“isempty(stopPlotIndex)”成立时执行本行分支；取得实际元素个数，作为循环上限、样本长度或维度检查依据；返回值保存在stopPlotIndex。
plot(results(3).travel_m(1:stopPlotIndex),results(3).y_m(1:stopPlotIndex), ... % 在当前子图绘制所选通道时序；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    "LineWidth",1.5); grid on; % 按当前数组或调用约定继续列出LineWidth；保持此顺序可确保接口、图例或日志列对应。
xlabel("Longitudinal travel (m)"); ylabel("Lateral position (m)"); title("Ground-plane correction path"); % 设置横坐标标签“Longitudinal travel (m)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Lateral position (m)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Ground-plane correction path”，注明所比较的物理量或验证工况。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(results(3).time_s,results(3).forceYRef_N,"k--","LineWidth",1.1); hold on; % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(results(3).time_s,results(3).forceY_N,"m-","LineWidth",1.4); grid on; % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); ylabel("Lateral force (N)"); title("Requested and achieved lateral force"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Lateral force (N)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Requested and achieved lateral force”，注明所比较的物理量或验证工况。
legend("Reference","Actual","Location","best"); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(results(3).time_s,results(3).omegaLeft_radps*60/(2*pi),"b-","LineWidth",1.3); hold on; % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(results(3).time_s,results(3).omegaRight_radps*60/(2*pi),"r-","LineWidth",1.3); grid on; % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); ylabel("Drum speed (r/min)"); title("Drum speeds"); legend("Left","Right"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Drum speed (r/min)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Drum speeds”，注明所比较的物理量或验证工况；给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plot(results(3).time_s,results(3).tempLeft_degC,"b-","LineWidth",1.3); hold on; % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(results(3).time_s,results(3).tempRight_degC,"r-","LineWidth",1.3); grid on; % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlabel("Time (s)"); ylabel("Estimated temperature (degC)"); title("Placeholder thermal model"); legend("Left","Right"); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Estimated temperature (degC)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Placeholder thermal model”，注明所比较的物理量或验证工况；给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
exportgraphics(detailFigure,fullfile(outputFolder,"active_correction_detail.png"),"Resolution",220); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。

save(fullfile(outputFolder,"detailed_comparison_results.mat"), ... % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
    "Pbase","channelNames","results","metrics"); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

fprintf("\nDetailed dual-brake arresting comparison\n"); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("Mode | stop time(s) | distance(m) | peak T(N) | peak I(A) | final y(m) | final yaw(deg)\n"); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
for k=1:numel(metrics) % 令k遍历“1:numel(metrics)”，逐项处理当前仿真指标结构或各方法的指标集合。
    fprintf(" %d   | %10.3f | %11.3f | %9.3f | %9.3f | %10.3f | %14.3f\n", ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
        metrics(k).mode,metrics(k).stopTime_s,metrics(k).stopDistance_m, ... % 继续向前述数组或调用传入将本次控制模式编号或中文名称存入结果，确保时序和指标可以对应；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入停车索引对应行程m；未停车时保存末样本行程，必须结合stoppedWithinSimulation=false解读；字段顺序与前面表头或格式串保持一致。
        metrics(k).peakTension_N,metrics(k).peakCurrent_A, ... % 继续向前述数组或调用传入统计区间内最大索张力，单位N；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入左右实际线圈电流中的最大值，单位A；字段顺序与前面表头或格式串保持一致。
        metrics(k).finalLateralPosition_m,metrics(k).finalYaw_deg); % 继续向前述数组或调用传入停车判据时刻的横向位置，单位m；保留正负方向；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入停车时的偏航角，单位°；保留正负号；字段顺序与前面表头或格式串保持一致。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function plotComparison(results,fieldName,yLabelText,titleText,colors) % 按指定字段绘制各控制模式的时序，并使用统一标签和图例。
nexttile; hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
for idx=1:numel(results) % 令idx遍历“1:numel(results)”，逐项处理多种控制模式或方法的完整仿真结果集合。
    plot(results(idx).time_s,results(idx).(fieldName), ... % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
        "Color",colors(idx,:),"LineWidth",1.4); % 按当前数组或调用约定继续列出Color；LineWidth；保持此顺序可确保接口、图例或日志列对应。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
grid on; xlabel("Time (s)"); ylabel(yLabelText); title(titleText); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签，用于明确时间、张力、速度或角度的单位；设置当前子图标题，注明所比较的物理量或验证工况。
lg = legend(string({results.label}),"Location","best"); % 计算或保存当前多模式对比图的图例句柄。
lg.AutoUpdate = "off"; % 固定已经生成的图例，防止之后加入参考线时自动新增或改变方法标签。
end % 结束当前按指定字段绘制各控制模式的时序，并使用统一标签和图例的语句块；返回上一层流程，不额外产生控制信号或数值状态。
