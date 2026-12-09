function plot_advanced_validation()
folder=fileparts(mfilename('fullpath'));output=fullfile(folder,'..','04_验证与限制');
s=load(fullfile(output,'变化工况完整结果.mat')); colors=lines(6);
fig=figure('Visible','off','Position',[100 100 1250 550]);tiledlayout(1,2);
for j=1:2
 nexttile;hold on;
 for k=1:6
  d=s.saved{k+12};M=s.rows{k+12};
  if j==1,y=d.values(:,5);else,y=rad2deg(d.values(:,7));end
  plot(d.time,y,'Color',colors(k,:),'LineWidth',1.2);
  plot(M.StopTime_s,interp1(d.time,y,M.StopTime_s),'o','Color',colors(k,:),'HandleVisibility','off');
 end
 grid on;xlabel('Time (s)');
 if j==1,title('0.5 N CG side force: lateral position (m)');else,title('Yaw (deg); circles mark stopping');end
end
legend(cellfun(@(x)x.Label,s.rows(13:18)),'Location','best');
exportgraphics(fig,fullfile(output,'恒定扰动下横偏与偏航.png'),'Resolution',160);close(fig);
fig=figure('Visible','off','Position',[100 100 1100 500]);tiledlayout(1,2);
nexttile;hold on;
for k=19:20,d=s.saved{k};plot(d.time,d.values(:,2),'LineWidth',1.3);end
yline(0.10,'k--','Stop threshold');legend('Fixed PI','MPC','Location','best');
title('0.15 A current limit: no stop within 12 s');xlabel('Time (s)');ylabel('Speed (m/s)');grid on;
nexttile;
bar(cellfun(@(x)x.PeakTension_N,s.rows(7:12)));yline(55,'r--','Software trip threshold');
xticks(1:6);xticklabels({'PI','Smooth','GS','LQR','LQI','MPC'});
title('Parameter mismatch: peak tension (N)');grid on;
exportgraphics(fig,fullfile(output,'参数变化与电流受限.png'),'Resolution',160);close(fig);
end
