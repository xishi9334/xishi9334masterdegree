function plot_hao(runs,folder)
A=readtable('benchmark.csv');
f=figure('Color','w','Visible','off','Position',[30 30 1370 875]);
c=onCleanup(@()close(f));
tl=tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
title(tl,'双侧拦阻仿真    |    1 000 kg    ·    40 m/s','FontSize',18,'FontWeight','bold');
ids={'constant','feedforward','pid'};cl=[.75 .36 .10; .27 .48 .78; .00 .42 .36];
labels={'恒转矩指令','前馈','前馈 + PID','v1.3 参考'};
for k=1:4
 ax=nexttile(tl);hold(ax,'on');
 for j=1:3
    R=runs.(ids{j});
    switch k
        case 1, y=R.v; ref=A.v_mps;lab='纵向速度  (m/s)';
        case 2, y=R.x; ref=A.x_m;lab='挂索后位移  (m)';
        case 3, y=R.gLong;ref=A.decel_g;lab='纵向减速度  (g)';
        case 4, y=R.TL/1000; ref=A.tension_N/1000; lab='左索张力  (kN)';
    end
    plot(ax,R.t,y,'Color',cl(j,:),'LineWidth',1.8);
 end
 plot(ax,A.time_s,ref,'--','Color',[.18 .20 .24],'LineWidth',1.3);
 grid(ax,'on');box(ax,'off');xlabel(ax,'挂索后时间  (s)');ylabel(ax,lab);ax.FontSize=12;
 if k==4,xlim(ax,[0 .85]);title(ax,'挂索初段局部放大','FontSize',13);end
 if k==1,legend(ax,labels,'Location','northeast','FontSize',10,'Box','off');end
end
exportgraphics(f,fullfile(folder,'comparison.png'),'Resolution',145);
end
