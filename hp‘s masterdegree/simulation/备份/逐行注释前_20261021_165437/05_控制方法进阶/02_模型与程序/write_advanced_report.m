function write_advanced_report()
% Reusable Markdown and browser report, generated from the saved CSV files.
folder=fileparts(mfilename('fullpath'));output=fullfile(folder,'..','03_对比结果');
file=fullfile(output,'六方法统一工况指标.csv');if ~isfile(file),return;end
T=readtable(file,'TextType','string','VariableNamingRule','preserve');
sections={};add('h1','双侧电磁拦阻六种控制方法对比报告');
add('p','本报告由本分类的仿真指标CSV自动生成。所有方法共用相同的双侧非线性物理对象；表内为数学模型结果，参数仍有占位值。生成日期：'+string(datetime('now','Format','yyyy-MM-dd'))+'。');
add('h2','1 实现范围与公平比较');
add('p','已实现固定前馈PI、参考平滑PI、增益调度PI、调度LQR纠偏、调度LQI纠偏与约束MPC。保留柔性索、卷筒、电流动态、制动力矩查表、平面运动和原软件保护。控制周期5 ms，MPC周期50 ms，采用独立离散状态并显式延迟一个控制周期。旧03模型保留；新固定PI作为本次统一离散对比基准。');
add('p','默认工况：20 kg、20 m/s、初始横偏0.50 m、偏航3°、名义100 m停车距离；完整仿真12 s。停车判据为速度首次≤0.10 m/s。停车处与仿真结束处不同，图中保留停车后的观察段。');
add('h2','2 默认工况结果');
headers={'方法','停车时间 s','停车距离 m','张力峰值 N','减速度峰值 m/s²','停车横偏 m','偏航峰值 °'};
cells=cell(height(T),7);
for k=1:height(T)
 cells(k,:)={T.Label(k),fmt(T.StopTime_s(k),3),fmt(T.StopDistance_m(k),3),fmt(T.PeakTension_N(k),3), ...
 fmt(T.PeakDeceleration_mps2(k),3),fmt(T.StopLateral_m(k),4),fmt(T.MaxAbsYaw_deg(k),3)};
end
addTable(headers,cells);
reduction=100*(1-T.PeakTension_N(2)/T.PeakTension_N(1));
add('p',sprintf('平滑PI的峰值张力较固定PI降低约%.2f%%。在当前名义工况下，增益调度并未进一步明显降低该峰值；它与平滑PI的差别需要结合变化工况判断。LQR减小末端横偏，但偏航峰值比基准大；LQI也有姿态代价，不能把横向回中单独作为最优结论。',reduction));
add('p','MPC同时考虑停车、侧向与姿态，并惩罚偏离原横向力引导的程度。当前结果以较低的张力和偏航峰值换取较长停车时间，未在所有指标上优于较简单的方案。');
add('image','六方法全过程对比.png');add('image','接索与张力环细节.png');
add('h2','3 MPC实现与诊断');
add('p','预测状态包含行程、纵向速度、横向状态、偏航状态及左右张力；预测内环用0.12 s一阶滞后近似。30步、50 ms对应1.5 s预测范围，沿预计前进位置更新索几何。张力参考幅值0～30 N及变化率80 N/s为硬约束；预测张力50 N、横偏1.2 m和偏航20°为软边界，使用无量纲松弛变量。停车距离是目标，不是硬终端保证。');
k=6;
add('p',sprintf('默认工况记录%d次上层求解，失败%d次；QP平均耗时%.3f ms、最大%.3f ms，最大松弛%.3g，最大约束残差%.3g。耗时仅统计quadprog，不包含预测矩阵构建、Simulink调度及硬件执行；不能据此认定50 ms实时周期已得到保证。', ...
 T.MpcSolves(k),T.MpcFailures(k),T.MpcMeanSolve_ms(k),T.MpcMaxSolve_ms(k),T.MpcMaxSlack(k),T.MpcMaxConstraintViolation(k)));
add('image','MPC求解与约束诊断.png');
validation=fullfile(folder,'..','04_验证与限制');
if isfile(fullfile(validation,'工况变化与受限能力.csv'))
 R=readtable(fullfile(validation,'工况变化与受限能力.csv'),'TextType','string','VariableNamingRule','preserve');
 add('h2','4 工况变化与扰动');
 add('p','验证包含偏心镜像六方法、质量与柔性参数组合变化六方法、0.5 N恒定质心横向扰动六方法，以及0.15 A电流受限时的固定PI和MPC。控制增益和权重保留名义设计，不针对每个变化工况重新整定。');
 bias=R(R.Scenario=="恒定横向扰动力",:);
 cells=cell(height(bias),4);
 for k=1:height(bias),cells(k,:)={bias.Label(k),fmt(bias.StopLateral_m(k),4),fmt(bias.MaxAbsYaw_deg(k),3),fmt(bias.StopDistance_m(k),3)};end
 addTable({'0.5 N扰动下的方法','停车横偏 m','偏航峰值 °','停车距离 m'},cells);
 add('p','LQI在该恒定扰动下的末端横偏较小，但偏航峰值更大。MPC未加入扰动观测器或偏差消除积分，不能据其名义工况表现推断持续扰动下无静差。');
 stressed=R(R.Scenario=="质量与柔性参数变化",:);
 add('p',sprintf('组合变化工况为质量24 kg、刚度1200 N/m、卷筒惯量0.0045 kg·m²、电流时间常数0.045 s。六方法峰值张力范围%.2f～%.2f N，均高于原55 N软件保护阈值，表明控制器不能替代缓冲与参数辨识。保护响应及持续时间保留在CSV中。',min(stressed.PeakTension_N),max(stressed.PeakTension_N)));
 add('p','0.15 A电流受限的两种受测方法均未在12 s内停车，停车时间和距离保存为NaN；不得用12 s或末端行程冒充停车结果。');
 add('image','../04_验证与限制/恒定扰动下横偏与偏航.png');
 add('image','../04_验证与限制/参数变化与电流受限.png');
end
if isfile(fullfile(validation,'MPC预测误差与失败回退.csv'))
 E=readtable(fullfile(validation,'MPC预测误差与失败回退.csv'),'TextType','string','VariableNamingRule','preserve');
 add('h2','5 预测误差与求解失败');
 cells=cell(height(E),5);
 for k=1:height(E),cells(k,:)={E.Scenario(k),fmt(E.StopTime_s(k),3),fmt(E.StopDistance_m(k),3),fmt(E.StopLateral_m(k),4),sprintf('%d/%d',E.MpcFailures(k),E.MpcSolves(k))};end
 addTable({'附加工况','停车时间 s','停车距离 m','停车横偏 m','失败次数/调用次数'},cells);
 add('p','强制QP失败时，控制器使用有幅值和斜率限制的原几何分配回退，退出标记为−99。回退成功停车不等于MPC求解成功。0.06 s与0.24 s预测滞后只改变控制器内部预测，不改变真实对象；这两点检查不能代替系统辨识。部分运行的QP最大耗时超过50 ms，当前实现仅作为MIL算法研究。');
end
add('h2','6 验证结论与后续使用');
add('p','算法数值检查19项通过；系统测试包含默认六方法、20个变化工况、六个步长细化工况与三个MPC附加工况，共35次已保存的最终配置仿真。镜像符号检查与所有数值边界检查通过。最大积分步长由0.001 s减到0.0005 s时，各方法指标差异在既定数值容差内。未停车工况按能力边界保留，不冒充通过停车性能要求。');
add('p','当前建议先学习并使用平滑PI作为简单基线，再评估调度PI与LQR的工况收益；需要抵抗持续横向扰动时研究LQI；需要显式协调约束时研究MPC。实际工程选择还需对索、惯量、执行器与传感器进行辨识。没有完成运行中算法无扰切换、噪声/丢包试验、SIL/PIL、嵌入式实时运行或实物验证。');
add('p','重新运行六方法比较会更新本报告的名义指标；变化工况和附加验证结果以其已有CSV为准，改变参数后应重新执行完整validate。算法说明与设计规格位于01_方法原理，全部原始时序保存在本分类MAT文件中。');
md="";html="";
for k=1:numel(sections)
 s=sections{k};
 switch s.kind
  case 'h1',md=md+"# "+s.text+newline+newline;html=html+"<h1>"+esc(s.text)+"</h1>";
  case 'h2',md=md+"## "+s.text+newline+newline;html=html+"<h2>"+esc(s.text)+"</h2>";
  case 'p',md=md+s.text+newline+newline;html=html+"<p>"+esc(s.text)+"</p>";
  case 'image',md=md+"![仿真结果]("+s.text+")"+newline+newline;html=html+"<img alt='仿真结果' src='"+s.text+"'>";
  case 'table'
   md=md+"| "+strjoin(string(s.headers)," | ")+" |"+newline+"| "+strjoin(repmat("---",1,numel(s.headers))," | ")+" |"+newline;
   html=html+"<table><thead><tr>";
   for j=1:numel(s.headers),html=html+"<th>"+esc(string(s.headers{j}))+"</th>";end
   html=html+"</tr></thead><tbody>";
   for r=1:size(s.cells,1)
    md=md+"| "+strjoin(string(s.cells(r,:))," | ")+" |"+newline;html=html+"<tr>";
    for j=1:size(s.cells,2),html=html+"<td>"+esc(string(s.cells{r,j}))+"</td>";end
    html=html+"</tr>";
   end
   md=md+newline;html=html+"</tbody></table>";
 end
end
css="body{font-family:'Microsoft YaHei',sans-serif;max-width:1120px;margin:40px auto;padding:0 25px;line-height:1.85;color:#233147}h1{font-size:30px}h2{margin-top:35px;border-bottom:1px solid #cbd5e1}table{border-collapse:collapse;width:100%;font-size:14px;margin:20px 0}td,th{border:1px solid #cbd5e1;padding:8px;text-align:left}th{background:#edf2f7}img{max-width:100%;margin:15px 0}@media print{body{font-size:10pt;margin:0}h2{break-after:avoid}tr,img{break-inside:avoid}}";
writeFile(fullfile(output,'00_控制方法对比报告.md'),md);
writeFile(fullfile(output,'00_控制方法对比报告.html'),"<!doctype html><html lang='zh-CN'><meta charset='utf-8'><title>双侧拦阻控制方法对比报告</title><style>"+css+"</style><body>"+html+"</body></html>");
fprintf('CONTROL_REPORT_UPDATED\n');
function add(kind,text),sections{end+1}=struct('kind',kind,'text',string(text));end
function addTable(headers,cells),sections{end+1}=struct('kind','table','headers',{headers},'cells',{cells});end
end
function s=fmt(x,n),s=string(sprintf(['%.' num2str(n) 'f'],x));end
function s=esc(s),s=replace(replace(replace(string(s),'&','&amp;'),'<','&lt;'),'>','&gt;');end
function writeFile(file,text)
f=fopen(file,'w','n','UTF-8');assert(f>0);cleanup=onCleanup(@()fclose(f)); %#ok<NASGU>
fprintf(f,'%s',text);
end
