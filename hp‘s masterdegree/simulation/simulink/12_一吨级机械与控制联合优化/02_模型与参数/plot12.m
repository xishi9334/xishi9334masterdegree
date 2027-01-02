function plot12 % 汇总7组独立物理工况与最多2组细步长复核。
here=fileparts(mfilename('fullpath'));res=fullfile(here,'..','03_结果与对照'); % 定位阶段12的时序结果。
A=readtable(fullfile(here,'matrix.csv'));idx=[1:7 1 2]; % 最后二次为复核，使用对应主工况配置。
B=cell(9,1); % 按算例保存统计结果。
for j=1:9 % 逐组读取CSV，保留实际仿真时间戳。
 file=fullfile(res,sprintf('case%d.csv',j));if ~isfile(file),continue;end % 允许只统计已经完成的复核算例。
 D=readtable(file);T=D.TL/1000;t=D.t;g=D.g; % 左索单位转换为千牛，过载为g的倍数。
 [peak,it]=max(T);[over,ig]=max(g); % 找到全程峰值及各自发生时刻。
 early=t<=.1;later=t>.1; % 前100毫秒与后续阶段分开，检查是否有峰值转移。
 [tt,ii]=unique(t);gridTime=(0:.0001:.095)'; % 以0.1毫秒间隔布置5毫秒滑动窗口。
 slope=max((interp1(tt,T(ii),gridTime+.005)-interp1(tt,T(ii),gridTime))/.005); % 用5毫秒平均增长率作为冲击的补充指标。
 v=A(idx(j),:); % 提取此工况的物理参数和匹配平台。
 B{j}=[j idx(j) v.J v.K v.C v.M v.R D.x(end) t(end) max(T(early)) max(g(early)) slope peak max(D.TR)/1000 t(it) over t(ig) max(T(later)) max(g(t<=.2)) max(D.ML) max(abs(D.TL-D.TR)) trapz(t,D.decel.*D.vx)]; % 记录停距、加载率、双侧峰、实际力矩与整机功积分；质量1000kg使最后一列数值为kJ。
end % 完成统计。
M=vertcat(B{:}); % 按算例号汇总，缺失的复核行不参与。
names={'run','case_id','J_kgm2','K_Npm','C_Nspm','feed_Nm','rise_s','distance_m','stop_s','T100_kN','g100','slope_kNps','left_kN','right_kN','tT_s','peak_g','tg_s','Tafter100_kN','g200','maxBrake_Nm','deltaT_N','energy_kJ'}; % 给出各列物理量和单位。
writetable(array2table(M,'VariableNames',names),fullfile(res,'summary.csv')); % 输出可用Excel读取的汇总表。
fig=figure('Visible','off','Color','w','Position',[50 50 1450 880]); % 创建六幅时序对照图。
tiledlayout(2,3,'Padding','compact','TileSpacing','compact'); % 首行看挂索，次行看后续响应。
names={'基准','折中','张力优先','过载优先','初期张力优先'}; % 与工况顺序一致。
cols={'TL','g','ML','TR','g','vx'}; % 选择时序信号。
units={'左侧张力 / kN','纵向过载 / g','单侧制动轴力矩 / N·m','右侧张力 / kN','纵向过载 / g','速度 / (m/s)'}; % 标明单位。
sc=[.001 1 1 .001 1 1];limits=[.2 .2 .55 1 3.5 3.5]; % 张力换算千牛并设置时间范围。
for i=1:6 % 按顺序绘制每个子图。
 nexttile;hold on;grid on; % 启用网格。
 for j=1:5 % 读取同一组主方案。
  D=readtable(fullfile(res,sprintf('case%d.csv',j))); % 读取停车前日志。
  plot(D.t,D.(cols{i})*sc(i),'LineWidth',1.6); % 绘制真实采样时序。
 end % 完成工况叠加。
 xlim([0 limits(i)]);xlabel('时间 / s');ylabel(units{i}); % 设置对应横纵轴。
 if i==1,legend(names,'Location','best');end % 共用图例。
 if i<3,xline(.1,':','100 ms','HandleVisibility','off');end % 标记早期窗口。
end % 完成六幅图。
sgtitle('1 t · 40 m/s · 约 70.2 m ｜机械与控制参数联合优化'); % 概括工况。
exportgraphics(fig,fullfile(res,'联合优化.png'),'Resolution',150);close(fig); % 刷新图像。
end % 汇总结束。
