function build_advanced_control() % 用model_edit从03副本建立05共用模型；目标存在时拒绝覆盖以保护手工修改。
% All structural edits go through the installed model_edit tool.
folder=fileparts(mfilename('fullpath')); addpath(folder); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
recordFolder=fullfile(folder,'..','04_验证与限制','模型构建记录');if ~isfolder(recordFolder),mkdir(recordFolder);end % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为模型构建与读取日志的分类保存目录；判断“~isfolder(recordFolder)”；只有条件成立才执行随后的这一分支，用于用model_edit从03副本建立05共用模型；目标存在时拒绝覆盖以保护手工修改；创建当前结果或验证文件夹，为随后保存图表、CSV和MAT数据准备目录。
toolkit='C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools'; % 计算或保存本机Simulink模型编辑工具所在路径，仅重建和维护模型时需要。
assert(isfolder(toolkit),'Install Simulink Agentic Toolkit to rebuild; existing SLX runs without it.'); % 对当前必要条件执行断言，失败时报告“Install Simulink Agentic Toolkit to rebuild; existing SLX runs without it.”；只有满足条件才继续保存、运行或记录验证通过。
addpath(genpath(toolkit)); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
gate=library.settingsLookup(); assert(~gate.found || gate.gatePass); % 查询自定义库及块策略配置，只有未配置自定义库或检查允许后才继续建模；结果保存为已安装工具的自定义库与块策略查询结果；验证当前工具库检查允许继续：未使用自定义库，或其配置与策略检查已满足。
P=advanced_params(); C=advanced_control_config(P); % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为当前模型物理、控制和统计参数结构P；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C。
assignin('base','P',P); assignin('base','C',C); % 把已加载的P放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据；把已加载的C放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据。
model='Arresting_Advanced_Control'; target=fullfile(folder,[model '.slx']); % 计算或保存当前要运行或编辑的Simulink模型名称；用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为新模型目标路径或操作目标。
assert(~isfile(target),'SLX already exists. Back it up and remove it explicitly before rebuilding.'); % 拒绝覆盖已经存在的新模型目标文件；重建前必须先备份并显式移出旧SLX，保护手工布局和修改。
source=fullfile(folder,'构建来源','Detailed_Dual_Brake_Arresting.slx'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为构建来源模型或原始信号来源。
open_system(source); save_system('Detailed_Dual_Brake_Arresting',target); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真；将当前模型结构与布局保存到指定SLX路径；这是构建或维护步骤，不应在日常比较时反复重建。
open_system(model); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','model_read_before.txt'),model_read(model,'root','0')); % 调用UTF-8文本写入辅助函数，按指定分类路径保存结构日志、检查记录或生成的报告内容。
blocks=find_system(model,'SearchDepth',1,'Type','Block'); ids=containers.Map; % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为通过模型查询取得的块路径列表，避免靠拼接猜测块名；计算或保存现有模块名称到blk_SID标识的映射表。
for k=1:numel(blocks) % 令k遍历“1:numel(blocks)”，逐项处理通过模型查询取得的块路径列表，避免靠拼接猜测块名。
    if strcmp(blocks{k},model),continue;end % 当条件“strcmp(blocks{k},model)”成立时执行本行分支。
    ids(get_param(blocks{k},'Name'))=['blk_' get_param(blocks{k},'SID')]; % 计算或保存现有模块名称到blk_SID标识的映射表。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
remove={'Step04_Longitudinal_Reference','Step05_Lateral_Guidance','Step06_Tension_Allocator', ... % 计算或保存将由新版上层控制器替换的旧控制模块名称列表；表达式在下一行继续。
 'Step07_Left_Tension_PI','Step08_Right_Tension_PI','Step09_Mode_Selector','Control_Mode'}; % 按当前数组或调用约定继续列出Step07_Left_Tension_PI；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step08_Right_Tension_PI；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Step09_Mode_Selector；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Control_Mode；保持此顺序可确保接口、图例或日志列对应。
ops={}; % 计算或保存准备交给model_edit批量执行的结构操作列表。
for k=1:numel(remove), ops{end+1}=struct('op','delete','target',ids(remove{k})); end % 令k遍历“1:numel(remove)”，逐项处理将由新版上层控制器替换的旧控制模块名称列表；计算或保存准备交给model_edit批量执行的结构操作列表。
ops{end+1}=struct('op','add_block','type','Mux','name','Measured_State','ref','measure', ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 'params',struct('Inputs','12')); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；与上一行调用共同组成完整块或模型配置。
ops{end+1}=struct('op','create_subsystem','name','Step04_Advanced_Controller','ref','control', ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 'interface',struct('inputs',{{'measuredState'}},'outputs',{{'commandsAndReferences'}})); % 按当前数组或调用约定继续列出interface；inputs；measuredState；outputs；commandsAndReferences；保持此顺序可确保接口、图例或日志列对应。
ops{end+1}=struct('op','add_block','type','Demux','name','Commands_And_References','ref','demux', ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 'params',struct('Outputs','[1 1 1 1 1 1 1 1 8]')); % 继续设置解包后的输出通道数量或各组维度；与上一行调用共同组成完整块或模型配置。
ops{end+1}=struct('op','add_block','type','ToWorkspace','name','Controller_Diagnostics','ref','diag', ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 'params',struct('VariableName','controller_data','SaveFormat','Structure With Time','MaxDataPoints','inf')); % 继续设置工作区日志变量名称，供运行脚本按名提取；日志保存格式，决定读取时使用Time/Data还是Structure With Time；日志允许保存的最大样本数，inf表示不截断；与上一行调用共同组成完整块或模型配置。
ops{end+1}=struct('op','add_block','type','Bias','name','Travel_From_CG','ref','travel', ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 'params',struct('Bias','-P.initialCGX_m')); % 补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续向前述数组或调用传入根据初始偏航与尾钩力臂确定质心纵向初位置，使尾钩位于接索横跨线；字段顺序与前面表头或格式串保持一致。
ops{end+1}=struct('op','add_block','type','Terminator','name','Diagnostics_Observed','ref','term'); % 计算或保存准备交给model_edit批量执行的结构操作列表。
sens=ids('Step03_Sensors'); l=ids('Step13_Left_Cable_Drum'); r=ids('Step14_Right_Cable_Drum'); % 计算或保存状态和张力测量子系统名称别名；计算或保存左索卷筒块SID标识；计算或保存距离速度参考结果或偏航角速度，需按当前函数的赋值来源区分。
bl=ids('Step11_Left_Brake_Actuator'); br=ids('Step12_Right_Brake_Actuator'); % 计算或保存左制动器块SID标识；计算或保存右制动器块SID标识。
safe=ids('Step10_Safety_Limiter'); log=ids('Step16_Data_Logging'); plant=ids('Step01_UAV_Planar_Dynamics'); % 计算或保存安全限制子系统名称或SID；计算或保存28路统一日志子系统名称或SID；计算或保存无人机平面动力学子系统名称或查询路径。
for k=1:8, ops{end+1}=connect([sens '.y' num2str(k) ' -> #measure.u' num2str(k)]); end % 令k遍历“1:8”，逐项处理1:8；计算或保存准备交给model_edit批量执行的结构操作列表。
sources={[l '.y2'],[r '.y2'],[bl '.y3'],[br '.y3']}; % 计算或保存测量向量后四项的来源：左右卷筒角速度与左右制动器温度。
for k=1:4, ops{end+1}=connect([sources{k} ' -> #measure.u' num2str(k+8)]); end % 令k遍历“1:4”，逐项处理1:4；计算或保存准备交给model_edit批量执行的结构操作列表。
ops=[ops,{connect('#measure.y1 -> #control.u1'),connect('#control.y1 -> #demux.u1'), ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 connect('#control.y1 -> #diag.u1'),connect('#demux.y9 -> #term.u1'), ... % 将控制器整组输出送入独立诊断日志，并把解包后不用的诊断向量端接；诊断仍由整组日志保存，不是被丢弃。
 connect(['#demux.y1 -> ' safe '.u1']),connect(['#demux.y2 -> ' safe '.u2']), ... % 把控制器左右电流命令送入原安全层前两个输入口，保留独立保护和后续执行器动态。
 connect([plant '.y1 -> #travel.u1']),connect(['#travel.y1 -> ' log '.u1'])}]; % 将质心x经减去初始位置的偏置块换成相对行程，再接统一物理日志第1路，避免把质心初值当成停车距离。
outIndex=[3 4 5 6 7 8]; logIndex=[11 12 3 21 23 24]; % 计算或保存控制器Demux中要接入日志的输出通道编号；计算或保存相应信号在28路物理日志中要占用的端口编号。
for k=1:numel(outIndex) % 令k遍历“1:numel(outIndex)”，逐项处理控制器Demux中要接入日志的输出通道编号。
 ops{end+1}=connect(['#demux.y' num2str(outIndex(k)) ' -> ' log '.u' num2str(logIndex(k))]); % 计算或保存准备交给model_edit批量执行的结构操作列表。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
callback='arresting_model_init(''Arresting_Advanced_Control'',false);'; % 计算或保存模型初始化回调文字，运行时通过advanced_initialize取得P和C。
ops{end+1}=struct('op','configure','target',['config:' model], ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 'params',struct('InitFcn',callback,'StopTime','P.simulationStopTime_s','MaxStep','P.maxStep_s')); % 按当前数组或调用约定继续列出params；保持此顺序可确保接口、图例或日志列对应；继续向前述数组或调用传入仿真终止时间，单位s；应与依据速度阈值判定的实际停车时间区分；变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；字段顺序与前面表头或格式串保持一致。
result=model_edit(model,'root',jsonencode(ops),'incremental'); disp(result); % 批量执行已描述的建块、接线或配置操作，并返回新SID及错误、警告信息；结果保存为模型编辑工具返回的状态、创建SID及警告信息；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','model_edit_log.txt'),result); % 调用UTF-8文本写入辅助函数，按指定分类路径保存结构日志、检查记录或生成的报告内容。
assert(~contains(string(result),'status: partial')&&~contains(string(result),'status: error'),'Root edit failed'); % 对当前必要条件执行断言，失败时报告“Root edit failed”；只有满足条件才继续保存、运行或记录验证通过。
% Discover the new controller scope, then populate it in a separate edit.
b=find_system(model,'SearchDepth',1,'Name','Step04_Advanced_Controller'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为通过模型查询取得的块路径或S函数运行时对象。
scope=['blk_' get_param(b{1},'SID')]; disp(model_read(model,scope,'0')); % 计算或保存当前模型编辑作用域，通常为子系统路径或blk_SID；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
children=find_system(b{1},'SearchDepth',1,'Type','Block'); input=''; output=''; % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为当前子系统直接包含的块路径列表；计算或保存控制器子系统输入端口的blk_SID标识；计算或保存输出文件夹、子系统输出标识或结果输出，具体依所在函数上下文而定。
for k=1:numel(children) % 令k遍历“1:numel(children)”，逐项处理当前子系统直接包含的块路径列表。
 type=get_param(children{k},'BlockType'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；返回值保存在type。
 if strcmp(type,'Inport'),input=['blk_' get_param(children{k},'SID')];end % 当条件“strcmp(type,'Inport')”成立时执行本行分支；计算或保存控制器子系统输入端口的blk_SID标识。
 if strcmp(type,'Outport'),output=['blk_' get_param(children{k},'SID')];end % 当条件“strcmp(type,'Outport')”成立时执行本行分支；计算或保存输出文件夹、子系统输出标识或结果输出，具体依所在函数上下文而定。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
inner={struct('op','add_block','type','simulink/User-Defined Functions/Level-2 MATLAB S-Function','name','Discrete_Algorithms','ref','alg', ... % 计算或保存在控制器子系统内部执行的建块与接线操作列表；表达式在下一行继续。
 'params',struct('FunctionName','advanced_controller_sfun','Parameters','P,C')), ... % 继续设置Level 2 MATLAB S函数入口名称；传给S函数的参数列表，此处为物理参数P和控制配置C；与上一行调用共同组成完整块或模型配置。
 connect([input '.y1 -> #alg.u1']),connect(['#alg.y1 -> ' output '.u1'])}; % 在控制器子系统内部连接测量向量→离散算法S函数→输出向量，至此完整定义该子系统主通路。
result=model_edit(model,scope,jsonencode(inner),'incremental'); disp(result); % 批量执行已描述的建块、接线或配置操作，并返回新SID及错误、警告信息；结果保存为模型编辑工具返回的状态、创建SID及警告信息；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
if contains(string(result),'status: partial') % 判断“contains(string(result),'status: partial')”；只有条件成立才执行随后的这一分支，用于用model_edit从03副本建立05共用模型；目标存在时拒绝覆盖以保护手工修改。
 disp(model_read(model,scope,'1'));disp(model_check(model,scope,'["all"]')); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
assert(~contains(string(result),'status: partial')&&~contains(string(result),'status: error'),'Controller edit failed'); % 对当前必要条件执行断言，失败时报告“Controller edit failed”；只有满足条件才继续保存、运行或记录验证通过。
disp(model_read(model,scope,'1')); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
% Terminate pre-existing unused physical outputs, preserving their values.
allBlocks=find_system(model,'Type','Block'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为整个模型中查询到的块路径集合。
rootOps={}; % 计算或保存为根层未使用输出添加终端的操作列表。
for k=1:numel(allBlocks) % 令k遍历“1:numel(allBlocks)”，逐项处理整个模型中查询到的块路径集合。
 if ~strcmp(get_param(allBlocks{k},'Parent'),model),continue;end % 当条件“~strcmp(get_param(allBlocks{k},'Parent'),model)”成立时执行本行分支。
 ports=get_param(allBlocks{k},'PortHandles'); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；返回值保存在ports。
 for j=1:numel(ports.Outport) % 令j遍历“1:numel(ports.Outport)”，逐项处理ports.Outport。
  if get_param(ports.Outport(j),'Line')==-1 % 判断“get_param(ports.Outport(j),'Line')==-1”；只有条件成立才执行随后的这一分支，用于用model_edit从03副本建立05共用模型；目标存在时拒绝覆盖以保护手工修改。
   ref=['unused_' num2str(k) '_' num2str(j)]; % 计算或保存本次操作内用于引用新块的别名，或基准数据，按所在函数区分。
   rootOps{end+1}=struct('op','add_block','type','Terminator','name',ref,'ref',ref); % 计算或保存为根层未使用输出添加终端的操作列表。
   rootOps{end+1}=connect(['blk_' get_param(allBlocks{k},'SID') '.y' num2str(j) ' -> #' ref '.u1']); % 计算或保存为根层未使用输出添加终端的操作列表。
  end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
 end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if ~isempty(rootOps),disp(model_edit(model,'root',jsonencode(rootOps),'incremental'));end % 当条件“~isempty(rootOps)”成立时执行本行分支；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
check=model_check(model,'root','["unconnected_ports","unconnected_lines"]'); disp(check); % 执行未连接端口、悬空线或相关结构检查，结果不能代替物理性能验证；结果保存为模型端口与连线检查结果文本；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','connectivity_checks.txt'),check); % 调用UTF-8文本写入辅助函数，按指定分类路径保存结构日志、检查记录或生成的报告内容。
assert(~contains(string(check),'status: has_errors'),'Connectivity check failed'); % 要求模型端口和连线检查没有结构错误；该检查通过仍不等同于物理参数或控制性能已验证。
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','model_read_after.txt'),model_read(model,'root','1')); % 调用UTF-8文本写入辅助函数，按指定分类路径保存结构日志、检查记录或生成的报告内容。
arresting_model_init(model,true,true); % 保存05模型前安装从本地目录加载P/C的回调，保留SimulationInput指定的模型工作区覆盖。
save_system(model,target); % 将当前模型结构与布局保存到指定SLX路径；这是构建或维护步骤，不应在日常比较时反复重建。
add_advanced_disturbance(); % 在05质心横向力输入处添加默认零值的测试扰动力，供持续扰动验证使用。
organize_advanced_wiring(); % 把测量、日志及逆向反馈长线换成无延迟Goto/From标签，并整理显式物理通路。
open_system(target); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
print(['-s' model],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png')); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
fprintf('ADVANCED_MODEL_BUILT %s\n',target); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
end % 结束当前用model_edit从03副本建立05共用模型；目标存在时拒绝覆盖以保护手工修改的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function op=connect(target),op=struct('op','connect','target',target);end % 创建model_edit的端口连接操作描述，实际接线由工具在之后批量执行；同一物理行还完成其简短实现并结束该函数。
function writeText(file,t) % 定义当前文件的局部辅助函数writeText；输入输出顺序由函数签名约定。
f=fopen(file,'w','n','UTF-8'); assert(f>0); cleanup=onCleanup(@()fclose(f)); %#ok<NASGU>；逐行说明：以指定编码打开输出文本文件，返回文件句柄；失败时需要检查句柄是否为正；结果保存为QP目标函数线性项列向量，或UTF-8文件句柄；依据所在调用区分；对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过；注册退出时自动执行的清理回调，即使出错也能关闭文件或恢复资源；结果保存为离开当前函数时自动执行资源清理的对象，通常负责关闭文件句柄。
fprintf(f,'%s',string(t)); % 向已打开的UTF-8文本文件写入当前报告或检查内容，使用%s保留文字的实际换行。
end % 结束当前writeText的语句块；返回上一层流程，不额外产生控制信号或数值状态。
