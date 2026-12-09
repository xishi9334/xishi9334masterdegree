function write_advanced_report() % 从已保存CSV生成Markdown和HTML报告，说明方法取舍、失败记录与验证边界。
% Reusable Markdown and browser report, generated from the saved CSV files.
folder=fileparts(mfilename('fullpath'));output=fullfile(folder,'..','03_对比结果'); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为输出文件夹、子系统输出标识或结果输出，具体依所在函数上下文而定。
file=fullfile(output,'六方法统一工况指标.csv');if ~isfile(file),return;end % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前读取、写入或核对的文件路径；先确认目标文件存在与否，再决定读取、构建或拒绝覆盖；判定条件为“~isfile(file)”；立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
T=readtable(file,'TextType','string','VariableNamingRule','preserve'); % 读取CSV指标表并保留字段名或字符串类型，供报告与已保存结果核对；返回值保存在T。
sections={};add('h1','双侧电磁拦阻六种控制方法对比报告'); % 计算或保存报告标题、段落、表格和图片节点的有序列表；向报告章节序列追加总标题，内容对应“双侧电磁拦阻六种控制方法对比报告”；此处组织文档，不重新计算动力学。
add('p','本报告由本分类的仿真指标CSV自动生成。所有方法共用相同的双侧非线性物理对象；表内为数学模型结果，参数仍有占位值。生成日期：'+string(datetime('now','Format','yyyy-MM-dd'))+'。'); % 向报告章节序列追加说明段落，内容对应“本报告由本分类的仿真指标CSV自动生成。所有方法共用相同的双侧非线性物…”；此处组织文档，不重新计算动力学。
add('h2','1 实现范围与公平比较'); % 向报告章节序列追加分节标题，内容对应“1 实现范围与公平比较”；此处组织文档，不重新计算动力学。
add('p','已实现固定前馈PI、参考平滑PI、增益调度PI、调度LQR纠偏、调度LQI纠偏与约束MPC。保留柔性索、卷筒、电流动态、制动力矩查表、平面运动和原软件保护。控制周期5 ms，MPC周期50 ms，采用独立离散状态并显式延迟一个控制周期。旧03模型保留；新固定PI作为本次统一离散对比基准。'); % 向报告章节序列追加说明段落，内容对应“已实现固定前馈PI、参考平滑PI、增益调度PI、调度LQR纠偏、调度L…”；此处组织文档，不重新计算动力学。
add('p','默认工况：20 kg、20 m/s、初始横偏0.50 m、偏航3°、名义100 m停车距离；完整仿真12 s。停车判据为速度首次≤0.10 m/s。停车处与仿真结束处不同，图中保留停车后的观察段。'); % 向报告章节序列追加说明段落，内容对应“默认工况：20 kg、20 m/s、初始横偏0.50 m、偏航3°、名…”；此处组织文档，不重新计算动力学。
add('p','当前SLX打开时自动加载本地P/C到模型独立工作区；START刷新参数并写入所选方法，SimulationInput明确覆盖目标模型工作区。解释执行函数显式读取所属模型P；左右extension_m输出为实际索伸长量m，28路物理日志末两路仍是放索量。参数与信号教学说明见总目录的参数与信号阅读指南。'); % 将最新参数来源及伸长量含义写入报告生成源，重新运行比较时也保留教学解释。
add('h2','2 默认工况结果'); % 向报告章节序列追加分节标题，内容对应“2 默认工况结果”；此处组织文档，不重新计算动力学。
headers={'方法','停车时间 s','停车距离 m','张力峰值 N','减速度峰值 m/s²','停车横偏 m','偏航峰值 °'}; % 计算或保存报告或结果表的列标题列表。
cells=cell(height(T),7); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为报告表格的单元格内容。
for k=1:height(T) % 令k遍历“1:height(T)”，逐项处理1:height(T。
 cells(k,:)={T.Label(k),fmt(T.StopTime_s(k),3),fmt(T.StopDistance_m(k),3),fmt(T.PeakTension_N(k),3), ... % 计算或保存报告表格的单元格内容；表达式在下一行继续。
 fmt(T.PeakDeceleration_mps2(k),3),fmt(T.StopLateral_m(k),4),fmt(T.MaxAbsYaw_deg(k),3)}; % 为当前方法表格行补齐最大减速度、停车横偏和最大偏航，分别按3、4、3位小数显示，底层数值不改变。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
addTable(headers,cells); % 把当前表头与逐方法结果单元格追加到报告节点中，后续分别转换成Markdown表格和HTML表格。
reduction=100*(1-T.PeakTension_N(2)/T.PeakTension_N(1)); % 计算或保存相对固定PI的张力峰值下降百分比。
add('p',sprintf('平滑PI的峰值张力较固定PI降低约%.2f%%。在当前名义工况下，增益调度并未进一步明显降低该峰值；它与平滑PI的差别需要结合变化工况判断。LQR减小末端横偏，但偏航峰值比基准大；LQI也有姿态代价，不能把横向回中单独作为最优结论。',reduction)); % 向报告章节序列追加说明段落，内容对应“平滑PI的峰值张力较固定PI降低约%.2f%%。在当前名义工况下，增益…”；此处组织文档，不重新计算动力学。
add('p','MPC同时考虑停车、侧向与姿态，并惩罚偏离原横向力引导的程度。当前结果以较低的张力和偏航峰值换取较长停车时间，未在所有指标上优于较简单的方案。'); % 向报告章节序列追加说明段落，内容对应“MPC同时考虑停车、侧向与姿态，并惩罚偏离原横向力引导的程度。当前结果…”；此处组织文档，不重新计算动力学。
add('image','六方法全过程对比.png');add('image','接索与张力环细节.png'); % 向报告章节序列追加图像引用，内容对应“六方法全过程对比.png”；此处组织文档，不重新计算动力学；向报告章节序列追加图像引用，内容对应“接索与张力环细节.png”；此处组织文档，不重新计算动力学。
add('h2','3 MPC实现与诊断'); % 向报告章节序列追加分节标题，内容对应“3 MPC实现与诊断”；此处组织文档，不重新计算动力学。
add('p','预测状态包含行程、纵向速度、横向状态、偏航状态及左右张力；预测内环用0.12 s一阶滞后近似。30步、50 ms对应1.5 s预测范围，沿预计前进位置更新索几何。张力参考幅值0～30 N及变化率80 N/s为硬约束；预测张力50 N、横偏1.2 m和偏航20°为软边界，使用无量纲松弛变量。停车距离是目标，不是硬终端保证。'); % 向报告章节序列追加说明段落，内容对应“预测状态包含行程、纵向速度、横向状态、偏航状态及左右张力；预测内环用0…”；此处组织文档，不重新计算动力学。
k=6; % 计算或保存当前方法或报告节点索引。
add('p',sprintf('默认工况记录%d次上层求解，失败%d次；QP平均耗时%.3f ms、最大%.3f ms，最大松弛%.3g，最大约束残差%.3g。耗时仅统计quadprog，不包含预测矩阵构建、Simulink调度及硬件执行；不能据此认定50 ms实时周期已得到保证。', ... % 向报告章节序列追加说明段落，内容对应“默认工况记录%d次上层求解，失败%d次；QP平均耗时%.3f ms、最…”；此处组织文档，不重新计算动力学。
 T.MpcSolves(k),T.MpcFailures(k),T.MpcMeanSolve_ms(k),T.MpcMaxSolve_ms(k),T.MpcMaxSlack(k),T.MpcMaxConstraintViolation(k))); % 继续向前述数组或调用传入按50 ms实际调度时刻统计的MPC上层调用次数，包含失败调用；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入退出标记非正的上层调用次数；必须与成功求解分开记录；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入quadprog平均或最大求解耗时，单位ms；不包含预测矩阵构造和整体调度耗时；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入quadprog平均或最大求解耗时，单位ms；不包含预测矩阵构造和整体调度耗时；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入MPC预测软边界共同松弛的最大值，无量纲；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入QP约束和变量边界的最大数值残差；用于判断优化结果是否可接受；字段顺序与前面表头或格式串保持一致。
add('image','MPC求解与约束诊断.png'); % 向报告章节序列追加图像引用，内容对应“MPC求解与约束诊断.png”；此处组织文档，不重新计算动力学。
validation=fullfile(folder,'..','04_验证与限制'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为04验证材料目录。
if isfile(fullfile(validation,'工况变化与受限能力.csv')) % 先确认目标文件存在与否，再决定读取、构建或拒绝覆盖；判定条件为“isfile(fullfile(validation,'工况变化与受限能力.csv'))”。
 R=readtable(fullfile(validation,'工况变化与受限能力.csv'),'TextType','string','VariableNamingRule','preserve'); % 读取CSV指标表并保留字段名或字符串类型，供报告与已保存结果核对；返回值保存在R。
 add('h2','4 工况变化与扰动'); % 向报告章节序列追加分节标题，内容对应“4 工况变化与扰动”；此处组织文档，不重新计算动力学。
 add('p','验证包含偏心镜像六方法、质量与柔性参数组合变化六方法、0.5 N恒定质心横向扰动六方法，以及0.15 A电流受限时的固定PI和MPC。控制增益和权重保留名义设计，不针对每个变化工况重新整定。'); % 向报告章节序列追加说明段落，内容对应“验证包含偏心镜像六方法、质量与柔性参数组合变化六方法、0.5 N恒定质…”；此处组织文档，不重新计算动力学。
 bias=R(R.Scenario=="恒定横向扰动力",:); % 计算或保存从变化工况表中筛选出的恒定0.5 N横向扰动结果行。
 cells=cell(height(bias),4); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为报告表格的单元格内容。
 for k=1:height(bias),cells(k,:)={bias.Label(k),fmt(bias.StopLateral_m(k),4),fmt(bias.MaxAbsYaw_deg(k),3),fmt(bias.StopDistance_m(k),3)};end % 令k遍历“1:height(bias)”，逐项处理1:height(bias；计算或保存报告表格的单元格内容。
 addTable({'0.5 N扰动下的方法','停车横偏 m','偏航峰值 °','停车距离 m'},cells); % 把当前表头与逐方法结果单元格追加到报告节点中，后续分别转换成Markdown表格和HTML表格。
 add('p','LQI在该恒定扰动下的末端横偏较小，但偏航峰值更大。MPC未加入扰动观测器或偏差消除积分，不能据其名义工况表现推断持续扰动下无静差。'); % 向报告章节序列追加说明段落，内容对应“LQI在该恒定扰动下的末端横偏较小，但偏航峰值更大。MPC未加入扰动观…”；此处组织文档，不重新计算动力学。
 stressed=R(R.Scenario=="质量与柔性参数变化",:); % 计算或保存从变化工况表中筛选出的质量、柔性、惯量与电流动态组合变化结果。
 add('p',sprintf('组合变化工况为质量24 kg、刚度1200 N/m、卷筒惯量0.0045 kg·m²、电流时间常数0.045 s。六方法峰值张力范围%.2f～%.2f N，均高于原55 N软件保护阈值，表明控制器不能替代缓冲与参数辨识。保护响应及持续时间保留在CSV中。',min(stressed.PeakTension_N),max(stressed.PeakTension_N))); % 向报告章节序列追加说明段落，内容对应“组合变化工况为质量24 kg、刚度1200 N/m、卷筒惯量0.004…”；此处组织文档，不重新计算动力学。
 add('p','0.15 A电流受限的两种受测方法均未在12 s内停车，停车时间和距离保存为NaN；不得用12 s或末端行程冒充停车结果。'); % 向报告章节序列追加说明段落，内容对应“0.15 A电流受限的两种受测方法均未在12 s内停车，停车时间和距离…”；此处组织文档，不重新计算动力学。
 add('image','../04_验证与限制/恒定扰动下横偏与偏航.png'); % 向报告章节序列追加图像引用，内容对应“../04_验证与限制/恒定扰动下横偏与偏航.png”；此处组织文档，不重新计算动力学。
 add('image','../04_验证与限制/参数变化与电流受限.png'); % 向报告章节序列追加图像引用，内容对应“../04_验证与限制/参数变化与电流受限.png”；此处组织文档，不重新计算动力学。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if isfile(fullfile(validation,'MPC预测误差与失败回退.csv')) % 先确认目标文件存在与否，再决定读取、构建或拒绝覆盖；判定条件为“isfile(fullfile(validation,'MPC预测误差与失败回退.csv'))”。
 E=readtable(fullfile(validation,'MPC预测误差与失败回退.csv'),'TextType','string','VariableNamingRule','preserve'); % 读取CSV指标表并保留字段名或字符串类型，供报告与已保存结果核对；返回值保存在E。
 add('h2','5 预测误差与求解失败'); % 向报告章节序列追加分节标题，内容对应“5 预测误差与求解失败”；此处组织文档，不重新计算动力学。
 cells=cell(height(E),5); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为报告表格的单元格内容。
 for k=1:height(E),cells(k,:)={E.Scenario(k),fmt(E.StopTime_s(k),3),fmt(E.StopDistance_m(k),3),fmt(E.StopLateral_m(k),4),sprintf('%d/%d',E.MpcFailures(k),E.MpcSolves(k))};end % 令k遍历“1:height(E)”，逐项处理1:height(E；计算或保存报告表格的单元格内容。
 addTable({'附加工况','停车时间 s','停车距离 m','停车横偏 m','失败次数/调用次数'},cells); % 把当前表头与逐方法结果单元格追加到报告节点中，后续分别转换成Markdown表格和HTML表格。
 add('p','强制QP失败时，控制器使用有幅值和斜率限制的原几何分配回退，退出标记为−99。回退成功停车不等于MPC求解成功。0.06 s与0.24 s预测滞后只改变控制器内部预测，不改变真实对象；这两点检查不能代替系统辨识。部分运行的QP最大耗时超过50 ms，当前实现仅作为MIL算法研究。'); % 向报告章节序列追加说明段落，内容对应“强制QP失败时，控制器使用有幅值和斜率限制的原几何分配回退，退出标记为…”；此处组织文档，不重新计算动力学。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
add('h2','6 验证结论与后续使用'); % 向报告章节序列追加分节标题，内容对应“6 验证结论与后续使用”；此处组织文档，不重新计算动力学。
add('p','算法数值检查19项通过；系统测试包含默认六方法、20个变化工况、六个步长细化工况与三个MPC附加工况，共35次已保存的最终配置仿真。镜像符号检查与所有数值边界检查通过。最大积分步长由0.001 s减到0.0005 s时，各方法指标差异在既定数值容差内。未停车工况按能力边界保留，不冒充通过停车性能要求。'); % 向报告章节序列追加说明段落，内容对应“算法数值检查19项通过；系统测试包含默认六方法、20个变化工况、六个步…”；此处组织文档，不重新计算动力学。
add('p','当前建议先学习并使用平滑PI作为简单基线，再评估调度PI与LQR的工况收益；需要抵抗持续横向扰动时研究LQI；需要显式协调约束时研究MPC。实际工程选择还需对索、惯量、执行器与传感器进行辨识。没有完成运行中算法无扰切换、噪声/丢包试验、SIL/PIL、嵌入式实时运行或实物验证。'); % 向报告章节序列追加说明段落，内容对应“当前建议先学习并使用平滑PI作为简单基线，再评估调度PI与LQR的工况…”；此处组织文档，不重新计算动力学。
add('p','重新运行六方法比较会更新本报告的名义指标；变化工况和附加验证结果以其已有CSV为准，改变参数后应重新执行完整validate。算法说明与设计规格位于01_方法原理，全部原始时序保存在本分类MAT文件中。'); % 向报告章节序列追加说明段落，内容对应“重新运行六方法比较会更新本报告的名义指标；变化工况和附加验证结果以其已…”；此处组织文档，不重新计算动力学。
md="";html=""; % 计算或保存逐段拼接的Markdown报告正文；计算或保存逐段拼接的HTML报告正文。
for k=1:numel(sections) % 令k遍历“1:numel(sections)”，逐项处理报告标题、段落、表格和图片节点的有序列表。
 s=sections{k}; % 计算或保存当前报告节点，包含类型及相应段落、图片或表格内容。
 switch s.kind % 按照报告节点类型分派标题、段落、图片和表格的渲染逻辑，保证两种报告内容顺序一致。
  case 'h1',md=md+"# "+s.text+newline+newline;html=html+"<h1>"+esc(s.text)+"</h1>"; % 匹配报告内容类型“h1”，按该节点类别生成对应Markdown与HTML内容。
  case 'h2',md=md+"## "+s.text+newline+newline;html=html+"<h2>"+esc(s.text)+"</h2>"; % 匹配报告内容类型“h2”，按该节点类别生成对应Markdown与HTML内容。
  case 'p',md=md+s.text+newline+newline;html=html+"<p>"+esc(s.text)+"</p>"; % 匹配报告内容类型“p”，按该节点类别生成对应Markdown与HTML内容。
  case 'image',md=md+"![仿真结果]("+s.text+")"+newline+newline;html=html+"<img alt='仿真结果' src='"+s.text+"'>"; % 匹配报告内容类型“image”，按该节点类别生成对应Markdown与HTML内容。
  case 'table' % 匹配报告内容类型“table”，按该节点类别生成对应Markdown与HTML内容。
   md=md+"| "+strjoin(string(s.headers)," | ")+" |"+newline+"| "+strjoin(repmat("---",1,numel(s.headers))," | ")+" |"+newline; % 计算或保存逐段拼接的Markdown报告正文。
   html=html+"<table><thead><tr>"; % 计算或保存逐段拼接的HTML报告正文。
   for j=1:numel(s.headers),html=html+"<th>"+esc(string(s.headers{j}))+"</th>";end % 令j遍历“1:numel(s.headers)”，逐项处理s.headers；计算或保存逐段拼接的HTML报告正文。
   html=html+"</tr></thead><tbody>"; % 计算或保存逐段拼接的HTML报告正文。
   for r=1:size(s.cells,1) % 令r遍历“1:size(s.cells”，逐项处理1:size(s.cells。
    md=md+"| "+strjoin(string(s.cells(r,:))," | ")+" |"+newline;html=html+"<tr>"; % 计算或保存逐段拼接的Markdown报告正文；计算或保存逐段拼接的HTML报告正文。
    for j=1:size(s.cells,2),html=html+"<td>"+esc(string(s.cells{r,j}))+"</td>";end % 令j遍历“1:size(s.cells”，逐项处理1:size(s.cells；计算或保存逐段拼接的HTML报告正文。
    html=html+"</tr>"; % 计算或保存逐段拼接的HTML报告正文。
   end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
   md=md+newline;html=html+"</tbody></table>"; % 计算或保存逐段拼接的Markdown报告正文；计算或保存逐段拼接的HTML报告正文。
 end % 结束当前类型选择的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
css="body{font-family:'Microsoft YaHei',sans-serif;max-width:1120px;margin:40px auto;padding:0 25px;line-height:1.85;color:#233147}h1{font-size:30px}h2{margin-top:35px;border-bottom:1px solid #cbd5e1}table{border-collapse:collapse;width:100%;font-size:14px;margin:20px 0}td,th{border:1px solid #cbd5e1;padding:8px;text-align:left}th{background:#edf2f7}img{max-width:100%;margin:15px 0}@media print{body{font-size:10pt;margin:0}h2{break-after:avoid}tr,img{break-inside:avoid}}"; % 计算或保存HTML报告的样式定义，控制字体、表格、图片与打印布局。
writeFile(fullfile(output,'00_控制方法对比报告.md'),md); % 调用UTF-8文本写入辅助函数，按指定分类路径保存结构日志、检查记录或生成的报告内容。
writeFile(fullfile(output,'00_控制方法对比报告.html'),"<!doctype html><html lang='zh-CN'><meta charset='utf-8'><title>双侧拦阻控制方法对比报告</title><style>"+css+"</style><body>"+html+"</body></html>"); % 调用UTF-8文本写入辅助函数，按指定分类路径保存结构日志、检查记录或生成的报告内容。
fprintf('CONTROL_REPORT_UPDATED\n'); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
function add(kind,text),sections{end+1}=struct('kind',kind,'text',string(text));end % 向报告章节列表追加标题、段落或图片等内容节点；同一物理行还完成其简短实现并结束该函数。
function addTable(headers,cells),sections{end+1}=struct('kind','table','headers',{headers},'cells',{cells});end % 向报告内容列表追加表头及数据单元格，供两种格式共同渲染；同一物理行还完成其简短实现并结束该函数。
end % 结束当前向报告内容列表追加表头及数据单元格，供两种格式共同渲染的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function s=fmt(x,n),s=string(sprintf(['%.' num2str(n) 'f'],x));end % 按指定小数位数格式化指标，供报告表格显示，不改变底层数值；同一物理行还完成其简短实现并结束该函数。
function s=esc(s),s=replace(replace(replace(string(s),'&','&amp;'),'<','&lt;'),'>','&gt;');end % 把HTML特殊字符转义，防止正文被浏览器误当作标签或实体；同一物理行还完成其简短实现并结束该函数。
function writeFile(file,text) % 以UTF-8保存生成的Markdown或HTML文件，并保证文件句柄关闭。
f=fopen(file,'w','n','UTF-8');assert(f>0);cleanup=onCleanup(@()fclose(f)); %#ok<NASGU>；逐行说明：以指定编码打开输出文本文件，返回文件句柄；失败时需要检查句柄是否为正；结果保存为QP目标函数线性项列向量，或UTF-8文件句柄；依据所在调用区分；对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过；注册退出时自动执行的清理回调，即使出错也能关闭文件或恢复资源；结果保存为离开当前函数时自动执行资源清理的对象，通常负责关闭文件句柄。
fprintf(f,'%s',text); % 向已打开的UTF-8文本文件写入当前报告或检查内容，使用%s保留文字的实际换行。
end % 结束当前以UTF-8保存生成的Markdown或HTML文件，并保证文件句柄关闭的语句块；返回上一层流程，不额外产生控制信号或数值状态。
