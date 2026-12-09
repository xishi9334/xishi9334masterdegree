%% Compare PI and filtered PID for 20 kg, 20 m/s, nominal 10 s stopping.
% Run this script or start_arresting_demo(4,"run"). No SLX is rebuilt/saved.
stageFolder = fileparts(mfilename('fullpath')); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为本阶段模型与参数目录。
addpath(stageFolder,'-begin'); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
P = em_arresting_20kg_params(); % 载入04小型对称速度环的独立参数，防止套用02的大质量参数；结果保存为当前模型物理、控制和统计参数结构P。
[piData,piMetrics] = simulate_pi_pid_20kg(P,"PI"); % 运行04选定PI或PID，不覆盖已有模型结构，并返回统一信号及指标；按函数签名分别取回piData,piMetrics，~表示忽略该项输出。
[pidData,pidMetrics] = simulate_pi_pid_20kg(P,"PID"); % 运行04选定PI或PID，不覆盖已有模型结构，并返回统一信号及指标；按函数签名分别取回pidData,pidMetrics，~表示忽略该项输出。
checks=validate_pi_pid_20kg(P,piData,pidData,piMetrics,pidMetrics); % 计算或保存逐项检查名称及通过标记组成的验证表。

metricNames=["StopTime_s";"StopDistance_m";"PeakTension_N"; ... % 计算或保存按表格行顺序排列的指标字段名；表达式在下一行继续。
    "PeakDeceleration_mps2";"SpeedRMSE_mps";"PeakAbsTorque_Nm"; ... % 按当前数组或调用约定继续列出纵向减速度最大幅值，单位m/s²；05限定在运动阶段统计；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出速度跟踪均方根误差，单位m/s；旧02按样本均值，新04/05按时间积分；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出控制转矩绝对值的最大值，单位N·m；保持此顺序可确保接口、图例或日志列对应。
    "SettledPeakMeanRatio";"BrakeSaturation_percent"]; % 按当前数组或调用约定继续列出稳态时间窗内的峰值张力与平均张力之比，无量纲；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出有效运动区间制动转矩达到负向限幅的时间百分比；保持此顺序可确保接口、图例或日志列对应。
piValues=zeros(numel(metricNames),1); pidValues=piValues; % 按指定尺寸预分配全零数组或初始状态，避免使用未初始化数据；结果保存为与指标字段名顺序对应的PI数值列；计算或保存同顺序的PID数值列。
for k=1:numel(metricNames) % 令k遍历“1:numel(metricNames)”，逐项处理按表格行顺序排列的指标字段名。
    piValues(k)=piMetrics.(metricNames(k)); % 计算或保存与指标字段名顺序对应的PI数值列。
    pidValues(k)=pidMetrics.(metricNames(k)); % 计算或保存同顺序的PID数值列。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
changePercent=100*(pidValues-piValues)./piValues; % 计算或保存逐项计算PID相对PI的变化百分比；正值表示数值增加，不自动等同于性能改善。
comparisonTable=table(metricNames,piValues,pidValues,changePercent, ... % 按列组织变量并设置表头，便于后续保存CSV与逐项查看；返回值保存在comparisonTable。
    VariableNames=["Metric","PI","PID","PID_vs_PI_percent"]); % 计算或保存给结果表逐列指定的字段标题；Metric、PI、PID及相对百分比应与输入数值列对应。
disp(comparisonTable); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
outputFolder=fullfile(stageFolder,'..','03_结果与分析'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为本次曲线、指标和MAT数据输出目录。
if ~isfolder(outputFolder), mkdir(outputFolder); end % 当条件“~isfolder(outputFolder)”成立时执行本行分支；创建当前结果或验证文件夹，为随后保存图表、CSV和MAT数据准备目录。
writetable(comparisonTable,fullfile(outputFolder,'pi_pid_20kg_metrics.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
writetable(checks,fullfile(outputFolder,'validation_checks.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。

comparisonFigure=figure('Color','w','Position',[80 40 1120 960]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在comparisonFigure。
tiledlayout(4,1,'TileSpacing','compact','Padding','compact'); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
nexttile; plot(piData.time_s,piData.referenceSpeed_mps,'k--','LineWidth',1.4); % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制速度、参考、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; plot(piData.time_s,piData.speed_mps,'b-','LineWidth',1.1); % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线；在当前子图绘制速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
plot(pidData.time_s,pidData.speed_mps,'r-','LineWidth',1.1); % 在当前子图绘制速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; xlim([0 P.stopTime]); ylabel('Speed (m/s)'); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置纵坐标标签“Speed (m/s)”，用于明确时间、张力、速度或角度的单位。
legend('Reference','PI','PID','Location','northeast'); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title('20 kg UAV, 20 m/s: PI and PID on the same assumed plant'); % 设置当前子图标题“20 kg UAV, 20 m/s: PI and PID on the same assumed plant”，注明所比较的物理量或验证工况。
nexttile; plot(piData.time_s,piData.tension_N,'b-','LineWidth',1.1); % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; plot(pidData.time_s,pidData.tension_N,'r-','LineWidth',1.1); % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线；在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; xlim([0 P.stopTime]); ylabel('One-side tension (N)'); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置纵坐标标签“One-side tension (N)”，用于明确时间、张力、速度或角度的单位。
title('Cable force: initial impact remains despite speed-loop control'); % 设置当前子图标题“Cable force: initial impact remains despite speed-loop …”，注明所比较的物理量或验证工况。
nexttile; plotMovingDeceleration(piData,piMetrics,'b'); hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
plotMovingDeceleration(pidData,pidMetrics,'r'); % 用红色绘制PID在实际运动区间内的减速度；停车后的加速度输出不被当作持续制动减速度统计。
grid on; xlim([0 P.stopTime]); ylabel('Deceleration (m/s^2)'); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置纵坐标标签“Deceleration (m/s^2)”，用于明确时间、张力、速度或角度的单位。
title('Moving interval only; post-stop integrator clamp is not a contact model'); % 设置当前子图标题“Moving interval only; post-stop integrator clamp is not…”，注明所比较的物理量或验证工况。
nexttile; plot(piData.time_s,piData.torque_Nm,'b-','LineWidth',1.1); % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制转矩、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; plot(pidData.time_s,pidData.torque_Nm,'r-','LineWidth',1.1); % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线；在当前子图绘制转矩、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
yline(P.torqueMin,'k:'); grid on; xlim([0 P.stopTime]); % 画出停车速度或软件保护阈值的水平参考线，使未停车或超阈值情况在图上可见；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标。
xlabel('Time (s)'); ylabel('Torque (N m)'); % 设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Torque (N m)”，用于明确时间、张力、速度或角度的单位。
title('Ideal opposing torque, -3 to 0 N m per side; no current dynamics'); % 设置当前子图标题“Ideal opposing torque, -3 to 0 N m per side; no current…”，注明所比较的物理量或验证工况。
exportgraphics(comparisonFigure,fullfile(outputFolder,'pi_pid_20kg_comparison.png'), ... % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
    'Resolution',200); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

detailFigure=figure('Color','w','Position',[110 50 1120 900]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；返回值保存在detailFigure。
tiledlayout(3,2,'TileSpacing','compact','Padding','compact'); % 建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
nexttile; plot(piData.time_s,piData.tension_N,'b-'); hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(pidData.time_s,pidData.tension_N,'r-'); grid on; % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 .6]); xlabel('Time (s)'); ylabel('One-side tension (N)'); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“One-side tension (N)”，用于明确时间、张力、速度或角度的单位。
title('Engagement zoom'); legend('PI','PID','Location','best'); % 设置当前子图标题“Engagement zoom”，注明所比较的物理量或验证工况；给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
nexttile; plot(piData.time_s,piData.speed_mps-piData.referenceSpeed_mps,'b-'); % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制速度、参考、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; plot(pidData.time_s,pidData.speed_mps-pidData.referenceSpeed_mps,'r-'); % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线；在当前子图绘制速度、参考、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
grid on; xlim([0 P.stopTime]); ylabel('Speed error (m/s)'); title('Tracking error'); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置纵坐标标签“Speed error (m/s)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Tracking error”，注明所比较的物理量或验证工况。
nexttile; plot(piData.time_s,piData.position_m,'b-'); hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制位置、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(pidData.time_s,pidData.position_m,'r-'); yline(P.xFinal,'k:'); % 在当前子图绘制位置、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；画出停车速度或软件保护阈值的水平参考线，使未停车或超阈值情况在图上可见。
grid on; xlim([0 P.stopTime]); ylabel('Position (m)'); title('Stopping distance'); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置纵坐标标签“Position (m)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Stopping distance”，注明所比较的物理量或验证工况。
nexttile; plot(piData.time_s,piData.referenceDrumSpeed_radps,'k--'); % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制速度、参考、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
hold on; plot(piData.time_s,piData.drumSpeed_radps,'b-'); % 保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线；在当前子图绘制速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
plot(pidData.time_s,pidData.drumSpeed_radps,'r-'); grid on; % 在当前子图绘制速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); ylabel('Drum speed (rad/s)'); title('Drum speed loop'); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置纵坐标标签“Drum speed (rad/s)”，用于明确时间、张力、速度或角度的单位；设置当前子图标题“Drum speed loop”，注明所比较的物理量或验证工况。
nexttile; plot(piData.time_s,piData.extension_m,'b-'); hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(pidData.time_s,pidData.extension_m,'r-'); grid on; % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([0 P.stopTime]); xlabel('Time (s)'); ylabel('Extension (m)'); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Extension (m)”，用于明确时间、张力、速度或角度的单位。
title('Effective geometric length minus payout'); % 设置当前子图标题“Effective geometric length minus payout”，注明所比较的物理量或验证工况。
nexttile; plot(piData.time_s,piData.tension_N,'b-'); hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
plot(pidData.time_s,pidData.tension_N,'r-'); grid on; % 在当前子图绘制张力、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
xlim([.5 9]); xlabel('Time (s)'); ylabel('One-side tension (N)'); % 限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“One-side tension (N)”，用于明确时间、张力、速度或角度的单位。
title('Post-engagement force (0.5 to 9 s)'); % 设置当前子图标题“Post-engagement force (0.5 to 9 s)”，注明所比较的物理量或验证工况。
exportgraphics(detailFigure,fullfile(outputFolder,'pi_pid_20kg_details.png'), ... % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
    'Resolution',200); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。

parameter=string(fieldnames(P)); % 转换为MATLAB字符串，便于拼接名称、报告和文件路径；返回值保存在parameter。
value=arrayfun(@(k)string(P.(parameter(k))), (1:numel(parameter))'); % 计算或保存把参数快照每项数值转换成文字后的字符串列。
parameterTable=table(parameter,value); % 按列组织变量并设置表头，便于后续保存CSV与逐项查看；返回值保存在parameterTable。
writetable(parameterTable,fullfile(outputFolder,'parameters_20kg.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
save(fullfile(outputFolder,'pi_pid_20kg_results.mat'), ... % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
    'P','piData','pidData','piMetrics','pidMetrics','comparisonTable','checks'); % 补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态；补齐前述保存或显示调用的变量名、数据值、文件路径或格式选项；仅控制记录和展示，不重新计算物理状态。
fprintf('NUMERICAL_CHECKS_OK: %d/%d\n',sum(checks.Passed),height(checks)); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf('Actual stop: PI %.5f s / %.3f m; PID %.5f s / %.3f m\n', ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    piMetrics.StopTime_s,piMetrics.StopDistance_m,pidMetrics.StopTime_s,pidMetrics.StopDistance_m); % 继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；字段顺序与前面表头或格式串保持一致。
fprintf('Results: %s\n',outputFolder); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。

function plotMovingDeceleration(data,metrics,color) % 定义当前文件的局部辅助函数plotMovingDeceleration；输入输出顺序由函数签名约定。
mask=data.time_s<=metrics.StopTime_s; % 计算或保存选取有效时间或信号样本的逻辑掩码。
plot(data.time_s(mask),-data.acceleration_mps2(mask), ... % 在当前子图绘制加速度、时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
    'Color',color,'LineWidth',1.1); % 按当前数组或调用约定继续列出Color；LineWidth；保持此顺序可确保接口、图例或日志列对应。
end % 结束当前plotMovingDeceleration的语句块；返回上一层流程，不额外产生控制信号或数值状态。
