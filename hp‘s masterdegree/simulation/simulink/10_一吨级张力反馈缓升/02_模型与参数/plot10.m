function plot10 % 依据当前四组主工况日志绘图，保留左右独立数据。
folder=fileparts(mfilename('fullpath'));res=fullfile(folder,'..','03_结果与对照'); % 使用本阶段数据目录。
names={'恒力矩','线性缓升','三次S形缓升','张力反馈缓升'};colors=[.27 .32 .41;.85 .36 .09;0 .47 .48;.55 .12 .66]; % 统一不同面板中的工况颜色。
fig=figure('Visible','off','Position',[50 50 1350 960],'Color','w'); % 使用独立画布，避免覆盖已有图窗。
tiledlayout(3,2,'TileSpacing','compact','Padding','compact'); % 左右对照时间、载荷和控制输入。
labels={'挂索后行程 / m','机体纵向速度 / (m/s)','单侧制动轴力矩 / (N·m)','全程纵向制动过载 / g','左侧张力 / kN','右侧张力 / kN'}; % 确定量纲和侧别。
for j=1:4,D{j}=readtable(fullfile(res,sprintf('case%d.csv',j)));end % 每组数据均截取至首次停车。
for k=1:6 % 遍历六个物理量。
 nexttile;hold on;grid on; % 允许同一面板叠加三个工况。
 for j=1:4 % 依次绘制恒定、线性、S形、反馈。
  d=D{j};A=[d.x d.vx d.ML d.g d.TL/1000 d.TR/1000]; % 将牛顿转换为千牛。
  plot(d.t,A(:,k),'LineWidth',1.6,'Color',colors(j,:),'DisplayName',names{j}); % 按实测时间戳绘制。
 end % 完成四条曲线。
 if any(k==[3 5 6]),xlim([0 .6]);else,xlim([0 3.6]);end % 对控制与张力放大前600毫秒。
 xlabel('挂索后时间 / s');title(labels{k}); % 标注物理量与时间。
 if k==1,legend('Location','southeast');end % 在首个面板放置统一图例。
end % 结束面板循环。
sgtitle('1 t 正中挂索 · 40 m/s · 同距离制动力矩对照（缓升 0.40 s）'); % 总标题标明工况边界。
exportgraphics(fig,fullfile(res,'四工况动力学对比.png'),'Resolution',150);close(fig); % 保存可复现的对比图。
end % 结束绘图。

