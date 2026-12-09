function plot_advanced_results(results,C,folder)
colors=lines(6); labels=C.labels;
fig=figure('Visible','off','Position',[80 80 1400 950]);
layout=tiledlayout(fig,3,2,'TileSpacing','compact');
indices=[2 1 9 5 7 13]; titles=["Speed (m/s)","Travel (m)","Left tension (N)","Lateral position (m)","Yaw (deg)","Left current (A)"];
for j=1:6
 nexttile(layout); hold on;
 for k=1:6
  y=results{k}.values(:,indices(j)); if j==5,y=rad2deg(y);end
  plot(results{k}.time,y,'Color',colors(k,:),'LineWidth',1.1);
 end
 title(titles(j));xlabel('Time (s)');grid on;
 if j==1,legend(labels,'Location','best','FontSize',9);end
end
exportgraphics(fig,fullfile(folder,'六方法全过程对比.png'),'Resolution',160);close(fig);
fig=figure('Visible','off','Position',[80 80 1400 900]); layout=tiledlayout(fig,2,2);
for j=1:4
 nexttile(layout);hold on;
 for k=1:6
  d=results{k};
  if j==1,plot(d.time,d.values(:,9),'Color',colors(k,:));xlim([0 0.3]);title('Capture tension (N)');
  elseif j==2,plot(d.controllerTime,d.controller(:,3),'Color',colors(k,:));title('Left tension reference (N)');
  elseif j==3,plot(d.time,d.values(:,9)-d.values(:,11),'Color',colors(k,:));title('Left tension error (N)');
  else,plot(d.time,d.values(:,9)-d.values(:,10),'Color',colors(k,:));title('Left minus right tension (N)');end
 end
 grid on;xlabel('Time (s)');
end
legend(labels,'Location','best'); exportgraphics(fig,fullfile(folder,'接索与张力环细节.png'),'Resolution',160);close(fig);
d=results{6}; fig=figure('Visible','off','Position',[100 100 1200 750]); layout=tiledlayout(fig,2,2);
for j=1:4
 nexttile(layout);plot(d.controllerTime,d.controller(:,8+j));grid on;xlabel('Time (s)');
 names=["QP exit flag","QP solve time (ms)","Normalized soft-constraint slack","QP constraint residual"];
 title(names(j));
end
exportgraphics(fig,fullfile(folder,'MPC求解与约束诊断.png'),'Resolution',160);close(fig);
end
