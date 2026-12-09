function organize_advanced_wiring() % 把测量、日志及逆向反馈长线换成无延迟Goto/From标签，并整理显式物理通路。
% Same-step Goto/From routing only: no algorithm, state or sample-time change.
folder=fileparts(mfilename('fullpath'));addpath(folder); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
addpath(genpath('C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools')); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
gate=library.settingsLookup();assert(~gate.found||gate.gatePass); % 查询自定义库及块策略配置，只有未配置自定义库或检查允许后才继续建模；结果保存为已安装工具的自定义库与块策略查询结果；验证当前工具库检查允许继续：未使用自定义库，或其配置与策略检查已满足。
m='Arresting_Advanced_Control';file=fullfile(folder,[m '.slx']);open_system(file); % 计算或保存本次整理的05模型名称；用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前读取、写入或核对的文件路径；在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
disp(model_read(m,'root','0')); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
if ~isempty(find_system(m,'SearchDepth',1,'Name','Route_Source_1')),return;end % 当条件“~isempty(find_system(m,'SearchDepth',1,'Name','Route_Source_1'))”成立时执行本行分支；立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
names={'Measured_State','Step04_Advanced_Controller','Commands_And_References', ... % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表；表达式在下一行继续。
 'Step10_Safety_Limiter','Step11_Left_Brake_Actuator','Step12_Right_Brake_Actuator', ... % 按当前数组或调用约定继续列出Step10_Safety_Limiter；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step11_Left_Brake_Actuator；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step12_Right_Brake_Actuator；保持此顺序可确保接口、图例或日志列对应。
 'Step13_Left_Cable_Drum','Step14_Right_Cable_Drum','Step15_Force_Resolution', ... % 按当前数组或调用约定继续列出Step13_Left_Cable_Drum；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step14_Right_Cable_Drum；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step15_Force_Resolution；保持此顺序可确保接口、图例或日志列对应。
 'Step01_UAV_Planar_Dynamics','Step02_Cable_Geometry','Step03_Sensors','Step16_Data_Logging', ... % 按当前数组或调用约定继续列出Step01_UAV_Planar_Dynamics；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step02_Cable_Geometry；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step03_Sensors；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step16_Data_Logging；保持此顺序可确保接口、图例或日志列对应。
 'Test_Lateral_Disturbance','Cable_And_Test_Force','Travel_From_CG','Controller_Diagnostics'}; % 按当前数组或调用约定继续列出Test_Lateral_Disturbance；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Cable_And_Test_Force；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Travel_From_CG；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Controller_Diagnostics；保持此顺序可确保接口、图例或日志列对应。
positions={[80 80 85 560],[250 180 550 350],[720 80 725 560], ... % 计算或保存按模块顺序保存的矩形显示位置列表；表达式在下一行继续。
 [1000 70 1230 450],[1550 80 1780 360],[1550 650 1780 930], ... % 为安全层、左制动器和右制动器指定初始显示矩形，坐标为像素，数值不进入动力学。
 [2100 80 2330 360],[2100 650 2330 930],[2650 250 2900 650], ... % 为左右索卷筒和合力分解块指定初始显示位置，便于按物理信号主通路阅读。
 [3250 250 3500 650],[3800 220 4050 690],[4350 200 4600 700],[5000 70 5260 1350], ... % 给无人机、几何、测量和日志模块预留显示区域；后续自动布局可以调整位置，但不会改变这些模块的计算。
 [3000 790 3160 820],[3160 420 3190 475],[4500 1050 4620 1090],[650 1110 850 1160]}; % 补齐测试扰动力、横向求和、行程偏置和诊断日志的显示矩形，结束与模块名列表一一对应的位置列表。
handles=zeros(numel(names),1); % 按指定尺寸预分配全零数组或初始状态，避免使用未初始化数据；结果保存为主模块句柄列表，用于在结构编辑后恢复可读布局。
for k=1:numel(names) % 令k遍历“1:numel(names)”，按已固定的名称顺序构建接口或提取信号，保持端口和日志编号一致。
 b=find_system(m,'SearchDepth',1,'Name',names{k});handles(k)=get_param(b{1},'Handle'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为通过模型查询取得的块路径或S函数运行时对象；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为主模块句柄列表，用于在结构编辑后恢复可读布局。
 set_param(handles(k),'Position',positions{k}); % 配置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；本行的对象与参数值见左侧调用。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
blocks=find_system(m,'SearchDepth',1,'Type','Block'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为通过模型查询取得的块路径列表，避免靠拼接猜测块名。
ops={};routes=struct('source',{},'sourcePort',{},'destination',{},'destinationPort',{},'tag',{},'fromName',{}); % 计算或保存准备交给model_edit批量执行的结构操作列表；计算或保存每条被标签替换的长连线所对应的源、目标和标签记录。
tags=containers.Map;count=0; % 计算或保存已创建的源端口到Goto标签映射，避免为同一源重复创建标签；计算或保存已处理连接或文件的计数器。
for k=1:numel(blocks) % 令k遍历“1:numel(blocks)”，逐项处理通过模型查询取得的块路径列表，避免靠拼接猜测块名。
 if strcmp(blocks{k},m),continue;end % 当条件“strcmp(blocks{k},m)”成立时执行本行分支。
 b=blocks{k};type=get_param(b,'BlockType');if ismember(type,{'Goto','From','Terminator'}),continue;end % 计算或保存通过模型查询取得的块路径或S函数运行时对象。
 ph=get_param(b,'PortHandles');bp=get_param(b,'Position');dstName=get_param(b,'Name'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；返回值保存在ph；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为目标块在图中的矩形位置[left top right bottom]；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为目标块的名称，用于识别测量打包和日志输入。
 for j=1:numel(ph.Inport) % 令j遍历“1:numel(ph.Inport)”，逐项处理ph.Inport。
  line=get_param(ph.Inport(j),'Line');if line==-1,continue;end % 读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为当前目标端口所连接的信号线句柄。
  sh=get_param(line,'SrcPortHandle');src=get_param(sh,'Parent');sp=get_param(src,'Position'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为信号源输出端口的句柄；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为源端口所属块或源端口句柄；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为源块在图中的矩形位置。
  if ~ismember(dstName,{'Measured_State','Step16_Data_Logging'}) && bp(1)>sp(3),continue;end % 当条件“~ismember(dstName,{'Measured_State','Step16_Data_Logging'}) && bp…”成立时执行本行分支。
  sourcePort=get_param(sh,'PortNumber');sid=get_param(src,'SID');key=[sid '_' num2str(sourcePort)]; % 读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为信号源块输出端口编号；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为Simulink模块稳定标识SID；计算或保存用于按源SID和端口唯一识别某路信号的键。
  count=count+1; % 计算或保存已处理连接或文件的计数器。
  tag=['S' key]; % 计算或保存Goto/From共用的信号标签，匹配名称即可无延迟传递信号。
  if ~isKey(tags,key) % 判断“~isKey(tags,key)”；只有条件成立才执行随后的这一分支，用于把测量、日志及逆向反馈长线换成无延迟Goto/From标签，并整理显式物理通路。
   tag=semanticTag(src,sourcePort,sid);tags(key)=tag; % 计算或保存Goto/From共用的信号标签，匹配名称即可无延迟传递信号；计算或保存已创建的源端口到Goto标签映射，避免为同一源重复创建标签。
   ref=['source' num2str(count)]; % 计算或保存本次操作内用于引用新块的别名，或基准数据，按所在函数区分。
   ops{end+1}=struct('op','add_block','type','Goto','name',['Route_Source_' num2str(count)],'ref',ref, ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
    'params',struct('GotoTag',tag,'TagVisibility','local')); % 继续设置Goto与From匹配的唯一信号标签；Goto标签可见范围，local只在当前模型层级内匹配；与上一行调用共同组成完整块或模型配置。
   ops{end+1}=struct('op','connect','target',['blk_' sid '.y' num2str(sourcePort) ' -> #' ref '.u1']); % 计算或保存准备交给model_edit批量执行的结构操作列表。
  else,tag=tags(key);end % 前面的条件均不成立时进入此备用分支；计算或保存Goto/From共用的信号标签，匹配名称即可无延迟传递信号。
  fromName=['Route_' regexprep(dstName,'[^a-zA-Z0-9_]','_') '_' num2str(j)];ref=['sink' num2str(count)]; % 计算或保存目标端口对应From标签块的可读名称；计算或保存本次操作内用于引用新块的别名，或基准数据，按所在函数区分。
  ops{end+1}=struct('op','add_block','type','From','name',fromName,'ref',ref,'params',struct('GotoTag',tag)); % 计算或保存准备交给model_edit批量执行的结构操作列表。
  ops{end+1}=struct('op','connect','target',['#' ref '.y1 -> blk_' get_param(b,'SID') '.u' num2str(j)]); % 计算或保存准备交给model_edit批量执行的结构操作列表。
  routes(end+1)=struct('source',src,'sourcePort',sourcePort,'destination',b,'destinationPort',j,'tag',tag,'fromName',fromName); %#ok<AGROW>；逐行说明：计算或保存每条被标签替换的长连线所对应的源、目标和标签记录。
 end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
result=model_edit(m,'root',jsonencode(ops),'incremental');disp(result); % 批量执行已描述的建块、接线或配置操作，并返回新SID及错误、警告信息；结果保存为模型编辑工具返回的状态、创建SID及警告信息；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
if contains(string(result),'status: partial') % 判断“contains(string(result),'status: partial')”；只有条件成立才执行随后的这一分支，用于把测量、日志及逆向反馈长线换成无延迟Goto/From标签，并整理显式物理通路。
 disp(model_read(m,'root','0'));disp(model_check(m,'root','["all"]'));error('Routing partial'); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算；主动抛出错误并停止当前流程，避免在模型路径、编辑状态或验证条件不满足时继续执行。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
assert(~contains(string(result),'status: error')); % 对当前必要条件执行断言，失败时报告“status: error”；只有满足条件才继续保存、运行或记录验证通过。
% User requested readable positioning: align the main physical chain and
% keep each tag beside its original source/destination port.
for k=1:numel(handles),set_param(handles(k),'Position',positions{k});end % 令k遍历“1:numel(handles)”，逐项处理主模块句柄列表，用于在结构编辑后恢复可读布局；配置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；本行的对象与参数值见左侧调用。
gotoBlocks=find_system(m,'SearchDepth',1,'BlockType','Goto'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为根层Goto信号来源块列表。
for k=1:numel(gotoBlocks) % 令k遍历“1:numel(gotoBlocks)”，逐项处理根层Goto信号来源块列表。
 tag=get_param(gotoBlocks{k},'GotoTag');r=routes(find(strcmp({routes.tag},tag),1)); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为Goto/From共用的信号标签，匹配名称即可无延迟传递信号；计算或保存当前长连线的来源、目标端口与标签记录。
 ph=get_param(r.source,'PortHandles');xy=get_param(ph.Outport(r.sourcePort),'Position'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；返回值保存在ph；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为源端口或目标端口的屏幕坐标[x y]。
 set_param(gotoBlocks{k},'Position',[xy(1)+25 xy(2)-9 xy(1)+165 xy(2)+9]); % 配置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；本行的对象与参数值见左侧调用。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
for k=1:numel(routes) % 令k遍历“1:numel(routes)”，逐条处理原信号连接与命名标签的对应关系。
 r=routes(k);b=find_system(m,'SearchDepth',1,'Name',r.fromName); % 计算或保存当前长连线的来源、目标端口与标签记录；通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为通过模型查询取得的块路径或S函数运行时对象。
 ph=get_param(r.destination,'PortHandles');xy=get_param(ph.Inport(r.destinationPort),'Position'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；返回值保存在ph；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为源端口或目标端口的屏幕坐标[x y]。
 set_param(b{1},'Position',[xy(1)-170 xy(2)-9 xy(1)-25 xy(2)+9]); % 配置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；本行的对象与参数值见左侧调用。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
% Place observed-unused outputs immediately beside their source.
terms=find_system(m,'SearchDepth',1,'BlockType','Terminator'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为未使用信号的Terminator块列表。
for k=1:numel(terms) % 令k遍历“1:numel(terms)”，逐项处理未使用信号的Terminator块列表。
 ph=get_param(terms{k},'PortHandles');line=get_param(ph.Inport,'Line'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；返回值保存在ph；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为当前目标端口所连接的信号线句柄。
 src=get_param(line,'SrcPortHandle');xy=get_param(src,'Position'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为源端口所属块或源端口句柄；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为源端口或目标端口的屏幕坐标[x y]。
 set_param(terms{k},'Position',[xy(1)+25 xy(2)-5 xy(1)+45 xy(2)+5]); % 配置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；本行的对象与参数值见左侧调用。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
lines=find_system(m,'FindAll','on','SearchDepth',1,'Type','line'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为当前作用域的信号线句柄列表。
roots=lines(arrayfun(@(h)get_param(h,'LineParent')==-1,lines)); % 取得互相可区分的RGB颜色，用不同颜色表示不同控制方法；结果保存为没有父分支的信号主干句柄，防止路由时使用失效的旧分支句柄。
for h=roots(:)',Simulink.BlockDiagram.routeLine(h);end % 令h遍历“roots(:)'”，逐项处理roots(:)'；重新布置指定信号主干的显示折线路径；应先固定主干句柄，避免旧分支句柄在路由后失效。
Simulink.BlockDiagram.arrangeSystem(m,'FullLayout','true'); % 自动整理当前作用域模块和显式连线的位置，只改变图的显示布局；反馈计算与采样周期不因此改变。
check=model_check(m,'root','["unconnected_ports","unconnected_lines"]');disp(check); % 执行未连接端口、悬空线或相关结构检查，结果不能代替物理性能验证；结果保存为模型端口与连线检查结果文本；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
assert(~contains(string(check),'has_errors')); % 要求模型端口和连线检查没有结构错误；该检查通过仍不等同于物理参数或控制性能已验证。
out=fullfile(folder,'..','04_验证与限制'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为仿真输出或当前函数输出，具体按所在函数接口解释。
f=fopen(fullfile(out,'最终模型连通性检查.txt'),'w','n','UTF-8');fprintf(f,'%s',string(check));fclose(f); % 以指定编码打开输出文本文件，返回文件句柄；失败时需要检查句柄是否为正；结果保存为QP目标函数线性项列向量，或UTF-8文件句柄；依据所在调用区分；向已打开的UTF-8文本文件写入当前报告或检查内容，使用%s保留文字的实际换行；关闭已打开的文件句柄，确保文字已刷新写入并释放文件占用。
routeRows=cell(numel(routes),5); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为输出到CSV的标签与原端口连接对照记录。
for k=1:numel(routes) % 令k遍历“1:numel(routes)”，逐条处理原信号连接与命名标签的对应关系。
 r=routes(k);routeRows(k,:)={get_param(r.source,'Name'),r.sourcePort,get_param(r.destination,'Name'),r.destinationPort,r.tag}; % 计算或保存当前长连线的来源、目标端口与标签记录；计算或保存输出到CSV的标签与原端口连接对照记录。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
writetable(cell2table(routeRows,'VariableNames',{'Source','SourcePort','Destination','DestinationPort','Tag'}),fullfile(out,'长连线标签对照.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
save_system(m,file); % 将当前模型结构与布局保存到指定SLX路径；这是构建或维护步骤，不应在日常比较时反复重建。
print(['-s' m],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png')); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
close_system(m,0);fprintf('NAMED_SIGNAL_ROUTING_OK: %d long connections replaced without delays\n',numel(routes)); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件；把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function tag=semanticTag(src,port,sid) % 根据源块SID、输出名称与端口号生成可追溯且符合命名规则的信号标签。
name=get_param(src,'Name'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为当前信号、工况、块或指标字段的名称。
if strcmp(get_param(src,'BlockType'),'SubSystem') % 判断“strcmp(get_param(src,'BlockType'),'SubSystem')”；只有条件成立才执行随后的这一分支，用于根据源块SID、输出名称与端口号生成可追溯且符合命名规则的信号标签。
 out=find_system(src,'SearchDepth',1,'BlockType','Outport'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为源子系统中查询到的输出端口块集合。
 for k=1:numel(out) % 令k遍历“1:numel(out)”，逐项处理源子系统中查询到的输出端口块集合。
  if str2double(get_param(out{k},'Port'))==port,name=get_param(out{k},'Name');break;end % 当条件“str2double(get_param(out{k},'Port'))==port”成立时执行本行分支；读取模型、块、端口或连线的实际属性，不在本行改变算法；结果保存为当前信号、工况、块或指标字段的名称。
 end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
tag=matlab.lang.makeValidName(['S' sid '_' name '_' num2str(port)]); % 将来源名称规范为合法标签标识，以便Goto与From按名匹配；结果保存为Goto/From共用的信号标签，匹配名称即可无延迟传递信号。
end % 结束当前根据源块SID、输出名称与端口号生成可追溯且符合命名规则的信号标签的语句块；返回上一层流程，不额外产生控制信号或数值状态。
