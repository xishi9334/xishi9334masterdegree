function plot_advanced_results(results,C,folder) % 绘制六方法全过程、接索局部及MPC诊断，图中保留停车后的观察段。
colors=lines(6); labels=C.labels; % 取得互相可区分的RGB颜色，用不同颜色表示不同控制方法；结果保存为为不同方法分配的绘图颜色矩阵，每行一个RGB颜色；计算或保存显示用的方法或模式名称列表。
fig=figure('Visible','off','Position',[80 80 1400 950]); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；结果保存为当前创建的绘图窗口句柄。
layout=tiledlayout(fig,3,2,'TileSpacing','compact'); % 在当前图窗建立多子图布局，便于在相同工况下比较多个物理量；结果保存为当前图窗的分块绘图布局句柄。
indices=[2 1 9 5 7 13]; titles=["Speed (m/s)","Travel (m)","Left tension (N)","Lateral position (m)","Yaw (deg)","Left current (A)"]; % 计算或保存要从物理日志中选择的通道序号；计算或保存各子图显示的物理量及其单位标题。
for j=1:6 % 令j遍历“1:6”，逐项处理1:6。
 nexttile(layout); hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
 for k=1:6 % 令k遍历“1:6”，逐项处理1:6。
  y=results{k}.values(:,indices(j)); if j==5,y=rad2deg(y);end % 计算或保存本子图选取的物理量时序，偏航图需由rad转成°；判断“j==5”；只有条件成立才执行随后的这一分支，用于绘制六方法全过程、接索局部及MPC诊断，图中保留停车后的观察段；计算或保存本子图选取的物理量时序，偏航图需由rad转成°。
  plot(results{k}.time,y,'Color',colors(k,:),'LineWidth',1.1); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
 end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
 title(titles(j));xlabel('Time (s)');grid on; % 设置当前子图标题，注明所比较的物理量或验证工况；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
 if j==1,legend(labels,'Location','best','FontSize',9);end % 当条件“j==1”成立时执行本行分支；给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
exportgraphics(fig,fullfile(folder,'六方法全过程对比.png'),'Resolution',160);close(fig); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序；关闭已完成导出的图窗并释放显示资源，不删除已保存的图像和时序文件。
fig=figure('Visible','off','Position',[80 80 1400 900]); layout=tiledlayout(fig,2,2); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；结果保存为当前创建的绘图窗口句柄；在当前图窗建立多子图布局，便于在相同工况下比较多个物理量；结果保存为当前图窗的分块绘图布局句柄。
for j=1:4 % 令j遍历“1:4”，逐项处理1:4。
 nexttile(layout);hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
 for k=1:6 % 令k遍历“1:6”，逐项处理1:6。
  d=results{k}; % 计算或保存当前方法对应的完整物理和控制时序。
  if j==1,plot(d.time,d.values(:,9),'Color',colors(k,:));xlim([0 0.3]);title('Capture tension (N)'); % 当条件“j==1”成立时执行本行分支；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；限制当前图的坐标显示范围；只影响图窗视野，不裁掉MAT文件中的原始数据，也不改变计算指标；设置当前子图标题“Capture tension (N)”，注明所比较的物理量或验证工况。
  elseif j==2,plot(d.controllerTime,d.controller(:,3),'Color',colors(k,:));title('Left tension reference (N)'); % 仅在前面分支未满足时继续判断“j==2,plot(d.controllerTime,d.controller(:,3),'Color',colors(k,:))…”，选择对应工况或绘图处理。
  elseif j==3,plot(d.time,d.values(:,9)-d.values(:,11),'Color',colors(k,:));title('Left tension error (N)'); % 仅在前面分支未满足时继续判断“j==3,plot(d.time,d.values(:,9)-d.values(:,11),'Color',colors(k,:)…”，选择对应工况或绘图处理。
  else,plot(d.time,d.values(:,9)-d.values(:,10),'Color',colors(k,:));title('Left minus right tension (N)');end % 前面的条件均不成立时进入此备用分支；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；设置当前子图标题“Left minus right tension (N)”，注明所比较的物理量或验证工况。
 end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
 grid on;xlabel('Time (s)'); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
legend(labels,'Location','best'); exportgraphics(fig,fullfile(folder,'接索与张力环细节.png'),'Resolution',160);close(fig); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆；把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序；关闭已完成导出的图窗并释放显示资源，不删除已保存的图像和时序文件。
d=results{6}; fig=figure('Visible','off','Position',[100 100 1200 750]); layout=tiledlayout(fig,2,2); % 计算或保存当前方法对应的完整物理和控制时序；创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；结果保存为当前创建的绘图窗口句柄；在当前图窗建立多子图布局，便于在相同工况下比较多个物理量；结果保存为当前图窗的分块绘图布局句柄。
for j=1:4 % 令j遍历“1:4”，逐项处理1:4。
 nexttile(layout);plot(d.controllerTime,d.controller(:,8+j));grid on;xlabel('Time (s)'); % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制时间、控制诊断；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
 names=["QP exit flag","QP solve time (ms)","Normalized soft-constraint slack","QP constraint residual"]; % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表。
 title(names(j)); % 设置当前子图标题，注明所比较的物理量或验证工况。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
exportgraphics(fig,fullfile(folder,'MPC求解与约束诊断.png'),'Resolution',160);close(fig); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序；关闭已完成导出的图窗并释放显示资源，不删除已保存的图像和时序文件。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
