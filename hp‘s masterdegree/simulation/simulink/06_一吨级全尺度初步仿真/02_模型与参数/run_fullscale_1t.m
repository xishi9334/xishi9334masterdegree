function metrics=run_fullscale_1t
folder=fileparts(mfilename('fullpath')); % 根据运行文件定位本阶段模型目录。
cd(folder); addpath(folder,'-begin'); % 确保几何与控制函数来自当前阶段。
model='FullScale_Arresting_1t'; open_system(fullfile(folder,[model '.slx'])); % 打开一吨级独立模型。
P=detailed_arresting_params(); % 取得完整的一吨级等效对象参数。
resultFolder=fullfile(folder,'..','03_结果与检查'); if ~isfolder(resultFolder), mkdir(resultFolder); end % 集中保存三模式运行结果。
runs=cell(3,1); records=cell(3,1); % 分别保存完整日志和汇总指标。
for mode=0:2 % 依次对照恒定制动、纵向张力闭环和主动纠偏。
 P.controlMode=mode; % 设置本次运行的控制方式。
 input=Simulink.SimulationInput(model); % 创建当前模型的独立仿真配置。
 input=input.setVariable('P',P,'Workspace',model); % 将参数限定在该模型工作区，避免与其他阶段串用。
 output=sim(input); data=output.sim_data; t=data.time; v=data.signals.values; % 运行完整12秒工况，读取28路统一日志。
 assert(all(isfinite(v),'all'),'Nonfinite simulation output'); % 发现非有限数值立即停止验算。
 runs{mode+1}=data; idx=find(v(:,2)<=P.stopDetectionSpeed_mps,1); % 记录完整结果并搜索停车判定时刻。
 record=struct('mode',mode,'stopTime_s',NaN,'stopDistance_m',NaN); % 未达到停车门限时保留缺失指标，防止误报停车。
 if ~isempty(idx), record.stopTime_s=t(idx); record.stopDistance_m=v(idx,1); end % 按统一速度门限计算停车时间及距离。
 record.finalSpeed_mps=v(end,2); record.peakTension_N=max(v(:,9:10),[],'all'); % 记录末速及双侧最大张力。
 record.finalLateral_m=v(end,5); record.finalYaw_deg=rad2deg(v(end,7)); % 记录剩余横偏及偏航。
 record.peakFaultCode=max(v(:,22)); record.initialEnergy_J=P.initialEnergy_J; % 保存保护触发状态及名义初始动能。
 record.brakeWorkOnAircraft_J=-trapz(t,v(:,19).*v(:,2)+v(:,20).*v(:,6)); % 积分索合力对质心的平动功，包含纵横向分量。
 records{mode+1}=record; fprintf('MODE_OK %d stop=%.6f distance=%.6f peak=%.6f fault=%g\n',mode,record.stopTime_s,record.stopDistance_m,record.peakTension_N,record.peakFaultCode); % 将关键结果写入运行日志。
end % 结束三模式完整工况对照。
metrics=struct2table([records{:}]); writetable(metrics,fullfile(resultFolder,'三模式初步指标.csv')); % 写入可直接查看的CSV指标表。
save(fullfile(resultFolder,'一吨级三模式完整结果.mat'),'runs','metrics','P'); % 保存原始时序、参数和指标以便复核。
fig=figure('Visible','off'); tiledlayout(2,2); % 建立四幅对照图。
columns=[2 9 5 7]; names={'纵向速度 / m/s','左侧张力 / N','横向位置 / m','偏航角 / rad'}; % 指定统一日志中的绘图通道及单位。
for n=1:4 % 分别绘制四类响应。
 nexttile; hold on; % 在当前子图叠加三种模式。
 for k=1:3, data=runs{k}; plot(data.time,data.signals.values(:,columns(n))); end % 按真实采样时刻绘制完整响应。
 xlabel('时间 / s'); ylabel(names{n}); grid on; % 显示时间、物理量单位和辅助网格。
end % 结束四幅响应图绘制。
legend('恒定制动','纵向闭环','差动纠偏'); exportgraphics(fig,fullfile(resultFolder,'三模式初步响应.png'),'Resolution',150); close(fig); % 保存中文对照图并关闭图窗。
end % 返回三模式指标表。

