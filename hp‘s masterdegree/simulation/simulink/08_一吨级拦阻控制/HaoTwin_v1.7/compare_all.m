function compare_all()
A=load('results/runs.mat');B=load('results/soft.mat');
make_view(A.S,A.traces,'results');
B.S.id=B.S.id+height(A.S);
S=[A.S;B.S];traces=[A.traces;B.traces];
make_view(S,traces,'results');
G=S(S.group=="grid",:);G.absY=abs(G.y_m);G.absPsi=abs(G.yaw_deg);
writetable(G,'results/three_modes.csv');
big=G.offset_m>=1 & abs(G.yaw0_deg)>3.99;
writetable(G(big,:),'results/large.csv');
keys={'absY','absPsi','lat_g','earlyLat_g','lateLat_g','rmsLat_g','long_g','peakAbsY_m','x_m','reverse_deg','hit100_kN','peak_kN','rise10_kNps','impulse100_Ns','sat_pct','near_pct'};
Q=table;
for i=1:2
 for j=4:6
  a=G(G.mode==j & (i==1|big),:);b=array2table(mean(a{:,keys},1,'omitnan'),'VariableNames',keys);
  b.mode=j;b.n=height(a);Q=[Q;b];
 end
end
writetable(Q,'results/stats3.csv');
C=[.73 .28 .13;0 .46 .4;.26 .33 .73];
f=figure('Visible','off','Color','w','Position',[10 10 1260 900]);
tl=tiledlayout(f,3,2,'Padding','compact','TileSpacing','compact');
title(tl,'大偏心挂索    /    偏心 1.5 m，初始偏航 +6°，质量 1 t，初速 40 m/s','FontSize',16);
ids=G.id(G.offset_m==1.5 & abs(G.yaw0_deg-6)<1e-7);
labs={'重心横移 (m)','横向加速度 (g)','较高侧张力 (kN)','两侧张力累计积分 (N·s)','偏航角 (°)','纵向减速度 (g)'};
for k=1:6
 ax=nexttile(tl);hold(ax,'on');grid(ax,'on');ax.FontSize=11;
 for j=1:3
  R=traces{ids(j)};V=[R.y_m R.lat_g max(R.TL_N,R.TR_N)/1000 cumtrapz(R.t_s,R.TL_N+R.TR_N) R.psi_deg R.long_g];
  ls={'-','--','-.'};plot(ax,R.t_s,V(:,k),ls{j},'Color',C(j,:),'LineWidth',1.8);
 end
 xlim(ax,[0 3.6]);xlabel(ax,'挂索后时间 (s)');ylabel(ax,labs{k});
 if k==1,legend(ax,{'GA','NMPC','软启动 NMPC'},'Box','off','Location','southwest');end
 if k==3,xlim(ax,[0 .25]);xline(ax,.1,':','100 ms');end
 if k==4,xlim(ax,[0 .1]);end
end
exportgraphics(f,'results/three.png','Resolution',135);close(f)
end
