function plot11 % 汇总13组独立物理工况与最多3组细步长复核。
here=fileparts(mfilename('fullpath'));res=fullfile(here,'..','03_结果与对照'); % 定位阶段11的时序结果。
A=readtable(fullfile(here,'matrix.csv'));idx=[1:13 5 9 10]; % 最后三次为复核，使用对应主工况配置。
B=cell(16,1); % 按算例保存统计结果。
for j=1:16 % 逐组读取CSV，保留实际仿真时间戳。
 file=fullfile(res,sprintf('case%d.csv',j));if ~isfile(file),continue;end % 允许只统计已经完成的复核算例。
 D=readtable(file);T=D.TL/1000;t=D.t;g=D.g; % 左索单位转换为千牛，过载为g的倍数。
 [peak,it]=max(T);[over,ig]=max(g); % 找到全程峰值及各自发生时刻。
 early=t<=.1;later=t>.1; % 前100毫秒与后续阶段分开，检查是否有峰值转移。
 [tt,ii]=unique(t);gridTime=(0:.0001:.095)'; % 以0.1毫秒间隔布置5毫秒滑动窗口。
 slope=max((interp1(tt,T(ii),gridTime+.005)-interp1(tt,T(ii),gridTime))/.005); % 用5毫秒平均增长率作为冲击的补充指标。
 v=A(idx(j),:); % 提取此工况的物理参数和匹配平台。
 B{j}=[j idx(j) v.J v.K v.C v.M D.x(end) t(end) max(T(early)) max(g(early)) slope peak max(D.TR)/1000 t(it) over t(ig) max(T(later)) max(g(t<=.2)) max(D.ML) max(abs(D.TL-D.TR)) trapz(t,D.decel.*D.vx)]; % 记录停距、加载率、双侧峰、实际力矩与整机功积分；质量1000kg使最后一列数值为kJ。
end % 完成统计。
M=vertcat(B{:}); % 按算例号汇总，缺失的复核行不参与。
names={'run','case_id','J_kgm2','K_Npm','C_Nspm','feed_Nm','distance_m','stop_s','T100_kN','g100','slope_kNps','left_kN','right_kN','tT_s','peak_g','tg_s','Tafter100_kN','g200','maxBrake_Nm','deltaT_N','energy_kJ'}; % 给出各列物理量和单位。
writetable(array2table(M,'VariableNames',names),fullfile(res,'summary.csv')); % 输出可用Excel读取的汇总表。
fig=figure('Visible','off','Color','w','Position',[50 50 1370 850]); % 新建独立白底画布。
tiledlayout(2,3,'Padding','compact','TileSpacing','compact'); % 上排张力，下排过载。
groups=[2 3 1 4 5;6 7 1 8 9;10 11 1 12 13]; % 每组共享同一基准。
labels={'卷筒惯量 J / (kg·m²)','单侧索刚度 k / (kN/m)','单侧索阻尼 c / (N·s/m)'}; % 每列使用实际参数值。
for row=1:2 % 提取张力和过载两类响应。
 for col=1:3 % 三个机械参数分别画图。
  nexttile;hold on;grid on;sel=groups(col,:);p=M(sel,2+col); % 按参数从小到大排列。
  if col==2,p=p/1000;end % 刚度使用千牛每米。
  if row==1,a=9;b=12;ylabel('单侧张力 / kN');else,a=10;b=15;ylabel('纵向制动过载 / g');end % 切换统计口径。
  plot(p,M(sel,b),'-o','Color',[.08 .33 .55],'LineWidth',1.9); % 全程最大值用蓝色实线。
  plot(p,M(sel,a),'--s','Color',[.85 .36 .08],'LineWidth',1.6); % 初期峰值用橙色虚线。
  xline(p(3),':','基准','HandleVisibility','off');xlabel(labels{col});xticks(p); % 标出原始参数。
  if col==1,legend('全程峰值','前100 ms峰值','Location','best');end % 统一图例。
 end % 完成三个参数。
end % 完成两类指标。
sgtitle('1 t · 40 m/s · 0.40 s 张力反馈｜约70.2 m 停距下的单因素对照'); % 说明比较工况。
exportgraphics(fig,fullfile(res,'机械参数敏感性.png'),'Resolution',150);close(fig); % 输出图并关闭本函数画布。
end % 结束汇总。
