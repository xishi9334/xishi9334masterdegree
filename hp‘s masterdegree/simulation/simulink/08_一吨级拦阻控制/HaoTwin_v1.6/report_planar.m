function report_planar(S,traces,folder)
% 提取三组对照、网格图、代表工况时程与极端工况时程。
G=S(S.group=="grid",:);
names={'等效恒流','同目标张力 PID','差动张力纠偏'};
modes=[0 2 3];col=[.72 .33 .09; .22 .39 .70; .0 .47 .38];
C=table; H=table;
for j=1:3
 M=G(G.mode==modes(j),:);
 if j==1,C=M(:,{'offset_m','yaw0_deg'});end
 assert(isequal(C.offset_m,M.offset_m)&&isequal(C.yaw0_deg,M.yaw0_deg));
 for field={'y_m','yaw_deg','peakAbsY_m','peakYaw_deg','vy_mps','yawRate_dps','t_s','x_m','long_g','lat_g','sat_pct'}
   C.(sprintf('M%d_%s',modes(j),field{1}))=M.(field{1});
 end
 C.(sprintf('M%d_Tpeak_kN',modes(j)))=max(M.peakL_N,M.peakR_N)/1000;
 H=[H;table(modes(j),height(M),mean(abs(M.y_m)),mean(abs(M.yaw_deg)),mean(M.peakAbsY_m),mean(M.peakYaw_deg),...
 mean(M.x_m),mean(max(M.peakL_N,M.peakR_N))/1000,max(abs(M.y_m)),max(abs(M.yaw_deg)),max(M.long_g),max(M.lat_g),...
 'VariableNames',{'mode','N','meanAbsEndY_m','meanAbsEndYaw_deg','meanPeakY_m','meanPeakYaw_deg','meanX_m','meanPeakT_kN','worstEndY_m','worstEndYaw_deg','maxLong_g','maxLat_g'})]; %#ok<AGROW>
end
C.delta_absY_m=abs(C.M3_y_m)-abs(C.M2_y_m);
C.delta_absYaw_deg=abs(C.M3_yaw_deg)-abs(C.M2_yaw_deg);
C.delta_X_m=C.M3_x_m-C.M2_x_m;
C.delta_Tpeak_kN=C.M3_Tpeak_kN-C.M2_Tpeak_kN;
writetable(C,fullfile(folder,'paired.csv'));writetable(H,fullfile(folder,'mean.csv'));
figure1=figure('Visible','off','Color','w','Position',[10 10 1490 778]);
tl=tiledlayout(figure1,2,3,'TileSpacing','compact','Padding','compact');
title(tl,'纵向速度首次归零时的绝对偏差    |    相同指标共用色阶，颜色越深偏差越大','FontSize',16);
for k=1:2
 if k==1, vals=abs(G.y_m); unit='m'; else,vals=abs(G.yaw_deg);unit='°';end
 top=max(vals);
 for j=1:3
  x=unique(G.yaw0_deg);y=unique(G.offset_m);
  V=reshape(vals(G.mode==modes(j)),numel(x),numel(y))';
  a=nexttile(tl);imagesc(a,V,[0 max(top,.01)]);set(a,'YDir','normal','XTick',1:numel(x),'XTickLabel',x,...
   'YTick',1:numel(y),'YTickLabel',y,'FontSize',11);
  colormap(a,interp1([0 .5 1],[.93 .97 .98;.32 .66 .73;.04 .18 .28],linspace(0,1,200)));
  for ix=1:numel(x)
   for iy=1:numel(y)
    z=V(iy,ix);fg=[.04 .16 .24];if z>.55*top,fg=[1 1 1];end
    text(a,ix,iy,sprintf('%.2f',z),'Color',fg,'HorizontalAlignment','center','FontSize',10);
   end
  end
  if k==1,desc='横移';else,desc='偏航角';end
  title(a,[names{j} '   |   ' desc ' (' unit ')'],'FontSize',13);
  ylabel(a,'初始偏心距 (m)');xlabel(a,'初始偏航角 (°)');
 end
end
exportgraphics(figure1,fullfile(folder,'grid.png'),'Resolution',140);close(figure1);
for sel=[1 1.5]
 yaw=sel*4;ids=G.id(G.offset_m==sel & abs(G.yaw0_deg-yaw)<1e-8);
 f=figure('Visible','off','Color','w','Position',[10 10 1310 795]);
 tl=tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
 title(tl,sprintf('偏心 %.1f m   /   偏航 +%.0f°     |     1 t   ·   40 m/s',sel,yaw),'FontSize',17);
 labels={'重心横向位置 (m)','偏航角 (°)','左索张力 − 右索张力 (kN)','纵向减速度 (g)'};
 for k=1:4
  a=nexttile(tl);hold(a,'on');grid(a,'on');box(a,'off');a.FontSize=12;
  for j=1:3
   R=traces{ids(j)};
   switch k
    case 1,y=R.y_m;
    case 2,y=R.psi_deg;
    case 3,y=(R.TL_N-R.TR_N)/1000;
    case 4,y=R.long_g;
   end
   plot(a,R.t_s,y,'Color',col(j,:),'LineWidth',1.9);
  end
  yline(a,0,':','Color',[.3 .3 .3],'HandleVisibility','off');xlabel(a,'挂索后时间 (s)');ylabel(a,labels{k});
  if k==1,legend(a,names,'Location','best','Box','off','FontSize',10);end
 end
 exportgraphics(f,fullfile(folder,sprintf('case_%ddeg.png',yaw)),'Resolution',140);close(f);
 writetable(traces{ids(3)},fullfile(folder,sprintf('corrected_%ddeg.csv',yaw)));
end
end

