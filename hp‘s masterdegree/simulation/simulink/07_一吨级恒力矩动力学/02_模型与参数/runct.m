function runct(ids) % 分别运行理论峰值、等功力矩及步长减半复核。
if nargin==0,ids=1:4;end % 默认重跑全部四组；传入编号可以单独复核。
folder=fileparts(mfilename('fullpath'));cd(folder);addpath(folder,'-begin'); % 使用本版本配套函数。
model='Torque_Arrest_1t';load_system(model); % 从独立目录加载模型。
base=detailed_arresting_params();result=fullfile(folder,'..','03_结果与对照'); % 获取默认参数与结果路径。
torque=[base.constantBrake_Nm base.energyBrake_Nm base.constantBrake_Nm 556.59]; % 分别设置两种物理输入、主工况重复值和距离匹配值。
step=base.maxStep_s*[1 1 0.5 1]; % 第三组仅将最大积分步长折半。
for j=ids % 各算例独立仿真。
 P=base;P.constantBrake_Nm=torque(j); % 覆盖该次计算的制动轴阻力矩。
 in=Simulink.SimulationInput(model);in=in.setVariable('P',P,'Workspace',model); % 本次参数只在模型工作区生效。
 in=in.setModelParameter('MaxStep',num2str(step(j),16),'StopTime',num2str(P.simulationStopTime_s),'RelTol','1e-7','AbsTol','1e-9'); % 固定误差容限与观察时长。
 out=sim(in);data=out.sim_data;t=data.time;v=data.signals.values; % 提取原模型28列信号及求解器时间戳。
 assert(all(isfinite(v),'all')&&size(v,2)==28); % 拒绝非有限值或列定义变化。
 save(fullfile(result,sprintf('raw%d.mat',j)),'data','P','step'); % 保留包括过零尾段在内的全部信号。
 k=find(v(:,2)<=0,1);assert(~isempty(k)&&k>1,'Increase simulation horizon'); % 从正速度跨越到零的位置。
 a=v(k-1,2)/(v(k-1,2)-v(k,2)); % 在两侧样本间求零速分数。
 z=[t v];z=[z(1:k-1,:);z(k-1,:)+a*(z(k,:)-z(k-1,:))];z(end,3)=0; % 将正式比较截到首次过零。
 t=z(:,1);x=z(:,2);vx=z(:,3);decel=-z(:,5);g=decel/P.gravity_mps2; % 取沿航向的正制动过载。
 TL=z(:,10);TR=z(:,11);wL=z(:,16);wR=z(:,17);sL=z(:,28);sR=z(:,29); % 提取左右张力、卷筒角速度及放索距离。
 D=table(t,x,vx,decel,g,TL,TR,wL,wR,sL,sR); % 形成同步时序表，SI单位，g表示纵向过载倍数。
 writetable(D,fullfile(result,sprintf('case%d.csv',j))); % 保存每次仿真的可读数据。
 fprintf('CASE%d M=%.8f t=%.8f x=%.8f g=%.8f TL=%.6f TR=%.6f work=%.5f\n',j,torque(j),t(end),x(end),max(g),max(TL),max(TR),trapz(t,decel.*vx)*P.mass_kg); % 写入停机和能量检查结果。
end % 结束指定工况计算。
if all(isfile(fullfile(result,{'case1.csv','case2.csv','case4.csv'}))),plot_ct;end % 汇总三个物理工况的轨迹。
end % 完成仿真。

