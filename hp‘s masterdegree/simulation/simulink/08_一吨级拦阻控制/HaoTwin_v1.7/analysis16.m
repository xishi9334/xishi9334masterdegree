function analysis16(S,traces,folder)
% 用已保存的结果重建对照表、图片与离线页面。
G=S(S.group=="grid",:);A=G(G.mode==3,:);B=G(G.mode==4,:);
assert(height(A)==28 && isequal([A.offset_m A.yaw0_deg],[B.offset_m B.yaw0_deg]));
T=A(:,{'offset_m','yaw0_deg'});
keys={'y_m','yaw_deg','yawRate_dps','reverse_deg','peakYaw_deg','rmsYaw_deg','peakAbsY_m','sat_pct','near_pct','diff_pct','low_pct','hit100_kN','peak_kN','rise10_kNps','long_g','lat_g','x_m','t_s','peakRate_dps'};
H=table;
for j=1:numel(keys)
 k=keys{j};a=A.(k);b=B.(k);
 if j<=3,a=abs(a);b=abs(b);k=['abs_' k];end
 T.(['old_' k])=a;T.(['new_' k])=b;
 h=table(string(k),sum(isfinite(a)),mean(a,'omitnan'),mean(b,'omitnan'),sum(b<a-1e-6),sum(b>a+1e-6),max(a),max(b),...
 'VariableNames',{'metric','count','old_mean','new_mean','lower','higher','old_max','new_max'});
 H=[H;h]; %#ok<AGROW>
end
writetable(T,fullfile(folder,'paired.csv'));writetable(H,fullfile(folder,'means.csv'));
writetable(S(S.group=="check",:),fullfile(folder,'checks.csv'));
make_view(S,traces,folder);
cols=[.72 .3 .13;0 .46 .42];
for offset=[1 1.5]
 ang=offset*4;ids=G.id(G.offset_m==offset & abs(G.yaw0_deg-ang)<1e-7);
 fig=figure('Visible','off','Color','white','Position',[20 20 1300 900]);
 tl=tiledlayout(fig,3,2,'Padding','compact','TileSpacing','compact');
 title(tl,sprintf('偏心 %.1f m   /   初始偏航 +%d°        1 t   ·   40 m/s',offset,ang),'FontSize',17);
 labs={'偏航角 (°)','重心横移 (m)','较高侧制动指令 (N·m)','目标半张力差 (kN)','较高侧张力 (kN)','纵向减速度 (g)'};
 for k=1:6
  ax=nexttile(tl);hold(ax,'on');grid(ax,'on');box(ax,'off');ax.FontSize=11;
  for j=1:2
   R=traces{ids(j)};V=[R.psi_deg R.y_m max(R.cmdL_Nm,R.cmdR_Nm) (R.refL_N-R.refR_N)/2000 max(R.TL_N,R.TR_N)/1000 R.long_g];
   plot(ax,R.t_s,V(:,k),'Color',cols(j,:),'LineWidth',1.9);
   if k==1,writetable(R,fullfile(folder,sprintf('case_%ddeg_M%d.csv',ang,j+2)));end
  end
  xlim(ax,[0 3.8]);xlabel(ax,'挂索后时间 (s)');ylabel(ax,labs{k});
  if k==1,legend(ax,{'原版 v1.5','优化 v1.6'},'Location','best','Box','off');end
  if k==3,ylim(ax,[0 855]);yline(ax,760,':','760','Color',[.35 .4 .45]);end
  if k==5,xlim(ax,[0 .5]);xlabel(ax,'挂索后前 0.5 s');end
 end
 exportgraphics(fig,fullfile(folder,sprintf('case_%ddeg.png',ang)),'Resolution',130);close(fig);
end
fig=figure('Visible','off','Color','w','Position',[10 10 1370 895]);
tl=tiledlayout(fig,3,2,'TileSpacing','compact','Padding','compact');
title(tl,'同一初始条件下的性能变化    /    原版减优化版，正值表示该指标降低','FontSize',16);
fields={'reverse_deg','sat_pct','abs_y_m','abs_yaw_deg','peak_kN','x_m'};
names={'反向偏航峰值 (°)','转矩触顶占比 (百分点)','末端横移绝对值 (m)','末端偏航绝对值 (°)','全程单侧峰值张力 (kN)','拦阻距离 (m)'};
for k=1:6
 ax=nexttile(tl);a=T.(['old_' fields{k}])-T.(['new_' fields{k}]);u=flip(reshape(a,7,4)',2);
 lim=max(abs(a),[],'omitnan');hold(ax,'on');
 for j=1:4
  for i=1:7
   z=u(j,i);c=[.02 .41 .38];if z<0,c=[.78 .27 .12];end
   bg=1-(1-c)*sqrt(abs(z)/lim);str=sprintf('%+.2f',z);if abs(z)<.005,str='0';end
   if isnan(z),bg=[.93 .94 .95];str='—';end
   rectangle(ax,'Position',[i-.5 j-.5 1 1],'FaceColor',bg,'EdgeColor','w');
   fg=[.08 .15 .19];if mean(bg)<.54,fg='w';end
   text(ax,i,j,str,'HorizontalAlignment','center','FontSize',11,'Color',fg);
  end
 end
 set(ax,'XLim',[.5 7.5],'YLim',[.5 4.5],'XTick',1:7,'XTickLabel',string(-6:2:6),'YTick',1:4,'YTickLabel',string(1.5:-.5:0),'TickLength',[0 0]);
 ylabel(ax,'初始偏心 (m)');xlabel(ax,'初始偏航 (°)');title(ax,names{k},'FontSize',13);
end
exportgraphics(fig,fullfile(folder,'grid.png'),'Resolution',130);close(fig);
end
