function plot_advanced_validation() % 从已有变化工况数据绘制持续扰动对比、参数敏感性和限流未停车结果。
folder=fileparts(mfilename('fullpath'));output=fullfile(folder,'..','04_验证与限制'); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为输出文件夹、子系统输出标识或结果输出，具体依所在函数上下文而定。
s=load(fullfile(output,'变化工况完整结果.mat')); colors=lines(6); % 读取已有MAT文件中的参数、指标或原始时序；不在此行重新执行仿真；返回值保存在s；取得互相可区分的RGB颜色，用不同颜色表示不同控制方法；结果保存为为不同方法分配的绘图颜色矩阵，每行一个RGB颜色。
fig=figure('Visible','off','Position',[100 100 1250 550]);tiledlayout(1,2); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；结果保存为当前创建的绘图窗口句柄；建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
for j=1:2 % 令j遍历“1:2”，逐项处理1:2。
 nexttile;hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
 for k=1:6 % 令k遍历“1:6”，逐项处理1:6。
  d=s.saved{k+12};M=s.rows{k+12}; % 计算或保存当前变化工况的完整时序；计算或保存当前变化工况的停车和峰值指标。
  if j==1,y=d.values(:,5);else,y=rad2deg(d.values(:,7));end % 当条件“j==1”成立时执行本行分支；当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
  plot(d.time,y,'Color',colors(k,:),'LineWidth',1.2); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
  plot(M.StopTime_s,interp1(d.time,y,M.StopTime_s),'o','Color',colors(k,:),'HandleVisibility','off'); % 在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
 end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
 grid on;xlabel('Time (s)'); % 打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位。
 if j==1,title('0.5 N CG side force: lateral position (m)');else,title('Yaw (deg); circles mark stopping');end % 当条件“j==1”成立时执行本行分支；设置当前子图标题“0.5 N CG side force: lateral position (m)”，注明所比较的物理量或验证工况；当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行；设置当前子图标题“Yaw (deg); circles mark stopping”，注明所比较的物理量或验证工况。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
legend(cellfun(@(x)x.Label,s.rows(13:18)),'Location','best'); % 给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
exportgraphics(fig,fullfile(output,'恒定扰动下横偏与偏航.png'),'Resolution',160);close(fig); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序；关闭已完成导出的图窗并释放显示资源，不删除已保存的图像和时序文件。
fig=figure('Visible','off','Position',[100 100 1100 500]);tiledlayout(1,2); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；结果保存为当前创建的绘图窗口句柄；建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
nexttile;hold on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；保留当前子图已有曲线，使下一次plot与其他方法叠加比较，而不是覆盖前一条曲线。
for k=19:20,d=s.saved{k};plot(d.time,d.values(:,2),'LineWidth',1.3);end % 令k遍历“19:20”，逐项处理19:20；计算或保存当前变化工况的完整时序；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示。
yline(0.10,'k--','Stop threshold');legend('Fixed PI','MPC','Location','best'); % 画出停车速度或软件保护阈值的水平参考线，使未停车或超阈值情况在图上可见；给不同方法、参考或实际信号添加图例，并指定位置，防止多条曲线含义混淆。
title('0.15 A current limit: no stop within 12 s');xlabel('Time (s)');ylabel('Speed (m/s)');grid on; % 设置当前子图标题“0.15 A current limit: no stop within 12 s”，注明所比较的物理量或验证工况；设置横坐标标签“Time (s)”，用于明确时间、张力、速度或角度的单位；设置纵坐标标签“Speed (m/s)”，用于明确时间、张力、速度或角度的单位；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
nexttile; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较。
bar(cellfun(@(x)x.PeakTension_N,s.rows(7:12)));yline(55,'r--','Software trip threshold'); % 用柱状图比较各方法的峰值指标；横轴顺序与控制方法编号一致，后续水平线用于对照保护阈值；画出停车速度或软件保护阈值的水平参考线，使未停车或超阈值情况在图上可见。
xticks(1:6);xticklabels({'PI','Smooth','GS','LQR','LQI','MPC'}); % 设置图窗布局、坐标刻度或显示样式，保证不同方法的绘图比较有清楚的标签与单位；设置图窗布局、坐标刻度或显示样式，保证不同方法的绘图比较有清楚的标签与单位。
title('Parameter mismatch: peak tension (N)');grid on; % 设置当前子图标题“Parameter mismatch: peak tension (N)”，注明所比较的物理量或验证工况；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
exportgraphics(fig,fullfile(output,'参数变化与电流受限.png'),'Resolution',160);close(fig); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序；关闭已完成导出的图窗并释放显示资源，不删除已保存的图像和时序文件。
end % 结束当前从已有变化工况数据绘制持续扰动对比、参数敏感性和限流未停车结果的语句块；返回上一层流程，不额外产生控制信号或数值状态。
