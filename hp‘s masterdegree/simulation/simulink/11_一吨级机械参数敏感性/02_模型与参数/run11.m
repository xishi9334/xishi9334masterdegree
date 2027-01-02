function run11(ids) % 运行同距离力矩曲线及减半步长复核。
if nargin==0,ids=1:16;end % 前13组为单因素工况，后三组对每个参数的极端工况复核。
folder=fileparts(mfilename('fullpath'));cd(folder);addpath(folder,'-begin'); % 独立加载阶段11函数。
m='Sensitivity_Arrest_1t';open_system(m);base=detailed_arresting_params(); % 打开本阶段模型并读取参数。
res=fullfile(folder,'..','03_结果与对照'); % 所有原始与统计数据集中保存。
ws=get_param(m,'ModelWorkspace');original=ws.getVariable('P');restore=onCleanup(@()ws.assignin('P',original)); % 保存并在退出时恢复交互会话参数。
cases=readtable(fullfile(folder,'matrix.csv')); % 读取每侧物理参数和按停距预匹配的前馈平台。
order=[1:13 5 9 10]; % 复核最大惯量、最大刚度及最小索阻尼。
for j=ids % 各工况独立运行，起始状态相同。
 P=base;row=cases(order(j),:); % 从同一张力反馈基准开始。
 P.drumInertia_kgm2=row.J; % 双侧各自的卷筒惯量，千克平方米。
 P.cableStiffness_Npm=row.K; % 双侧各自的索刚度，牛每米。
 P.cableDamping_Nspm=row.C; % 双侧各自的索阻尼，牛秒每米。
 P.constantBrake_Nm=row.M; % 仅微调前馈平台以匹配70.20米，不修改反馈增益。
 P.maxStep_s=base.maxStep_s/(1+(j>13)); % 步长减半检查峰值是否可靠。
 assert(P.riseMode==3&&P.riseTime_s==.4); % 强制保持第10阶段的0.40秒反馈方案。
 ws.assignin('P',P); % 同步解释函数直接读取的工作区与仿真输入，防止默认曲线串入其他算例。
 in=Simulink.SimulationInput(m);in=in.setVariable('P',P,'Workspace',m); % 将本次参数限制在当前模型工作区。
 in=in.setModelParameter('MaxStep',num2str(P.maxStep_s,16),'StopTime','4.1','RelTol','1e-7','AbsTol','1e-9'); % 统一积分容差，留出首次过零余量。
 out=sim(in);data=out.sim_data;t=data.time;v=data.signals.values; % 读取原模型的28路动力学信号。
 assert(size(v,2)==28&&all(isfinite(v),'all')); % 先校验数据形状和数值。
 L=out.moment1;R=out.moment2; % 从左右制动执行器取出实际卷筒力矩。
 save(fullfile(res,sprintf('raw%d.mat',j)),'data','P','L','R'); % 保存原始时序与本次参数。
 k=find(v(:,2)<=0,1);assert(~isempty(k)&&k>1); % 只分析首次停车前信号。
 a=v(k-1,2)/(v(k-1,2)-v(k,2)); % 在速度过零两点之间线性插值。
 z=[t v];z=[z(1:k-1,:);z(k-1,:)+a*(z(k,:)-z(k-1,:))];z(end,3)=0; % 在停车时刻截断。
 t=z(:,1);x=z(:,2);vx=z(:,3);decel=-z(:,5);g=decel/P.gravity_mps2; % 纵向制动过载取正。
 TL=z(:,10);TR=z(:,11);wL=z(:,16);wR=z(:,17); % 单侧张力和卷筒转速。
 ML=torque10(L,t,P);MR=torque10(R,t,P); % 由卷筒力矩折回制动轴并核对命令曲线。
 assert(max(abs(TL-TR))<1e-3&&abs(x(end)-70.2)<.05); % 检查对称性和距离误差。
 D=table(t,x,vx,decel,g,TL,TR,wL,wR,ML,MR); % 所有列采用国际单位，过载为g倍数。
 writetable(D,fullfile(res,sprintf('case%d.csv',j))); % 导出易于复用的数据。
 fprintf('CASE%d M=%.2f t=%.7f x=%.7f g=%.7f T=%.4f work=%.3f\n',j,max(ML),t(end),x(end),max(g),max(TL),trapz(t,decel.*vx)*P.mass_kg); % 输出停车、峰值及做功。
end % 结束仿真批次。
if all(isfile(fullfile(res,compose('case%d.csv',1:13)))),plot11;end % 具备所有基本工况后重绘结果。
end % 返回调用端。
function M=torque10(ts,t,P) % 将单侧实际卷筒力矩同步到主日志。
[tt,idx]=unique(ts.Time);values=ts.Data(:)*P.transmissionEfficiency/P.speedRatio; % 轴侧力矩为卷筒力矩乘效率除速比。
if P.riseMode==3,assert(min(values)>-1e-6 && max(values)<=P.fbMax+1e-6 && max(abs(values-P.constantBrake_Nm*ramp09(ts.Time(:),P)))>1);else,assert(max(abs(values-P.constantBrake_Nm*ramp09(ts.Time(:),P)))<1e-5);end % 验证每个采样点的波形。
M=interp1(tt,values(idx),t,'linear','extrap'); % 仅用于输出同步，不反馈动力学。
end % 完成力矩核对。

