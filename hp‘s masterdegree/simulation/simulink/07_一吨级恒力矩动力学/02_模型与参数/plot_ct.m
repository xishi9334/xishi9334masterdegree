function plot_ct % 以当前计算结果重画各工况对照，包含首次停车前的全部时间点。
here=fileparts(mfilename('fullpath'));result=fullfile(here,'..','03_结果与对照'); % 找到本阶段的结果目录。
R=readtable(fullfile(here,'..','01_理论基准','reference.csv')); % 使用总计划中的反算轨迹，避免把它当作模型输入。
fig=figure('Visible','off','Position',[50 50 1320 880],'Color','w'); % 生成便于阅读的白底图。
tiledlayout(2,2,'TileSpacing','compact','Padding','compact'); % 两行两列依次展示运动、载荷。
names={'挂索后行程 / m','纵向速度 / (m/s)','纵向制动过载 / g','单侧张力 / kN'}; % 标明四幅图的纵轴单位。
colors=[0.06 0.36 0.51;0.81 0.30 0.09;0.06 0.52 0.41]; % 区分峰值、等功和匹配距离的三个固定输入。
ids=[1 2 4];Rvalues=[R.x_m R.v_mps R.decel_g R.tension_N/1000]; % 仅把第3次减半步长计算用作数值复核。
for j=1:4 % 遍历四个物理量。
 nexttile;hold on;grid on; % 启用网格并允许多曲线叠加。
 plot(R.time_s,Rvalues(:,j),'k--','LineWidth',1.6,'DisplayName','理论反算（变力矩）'); % 虚线为理论参考。
 for n=1:3 % 按相同顺序放置三条仿真曲线。
  D=readtable(fullfile(result,sprintf('case%d.csv',ids(n)))); % 读取首次停车前的动力学结果。
  data=[D.x D.vx D.g D.TL/1000];q=load(fullfile(result,sprintf('raw%d.mat',ids(n))),'P'); % 获取物理列及真实运行力矩。
  plot(D.t,data(:,j),'Color',colors(n,:),'LineWidth',1.55,'DisplayName',sprintf('%.2f N·m',q.P.constantBrake_Nm)); % 实线仅绘至本工况停车。
 end % 结束工况循环。
 title(names{j});xlabel('挂索后时间 / s');xlim([0 3.6]); % 所有面板对齐时间范围。
 if j==1,legend('Location','southeast');end % 首图展示图例。
 if j==4,title('单侧张力 / kN（左右重合）');end % 对称工况中两条曲线完全重合。
end % 完成四个对照面板。
sgtitle('1 t 正中挂索｜40 m/s｜每侧制动轴恒力矩与理论反算对照'); % 标出工况口径。
exportgraphics(fig,fullfile(result,'恒力矩与理论对照.png'),'Resolution',160);close(fig); % 保存图并释放资源。
end % 结束绘图。
