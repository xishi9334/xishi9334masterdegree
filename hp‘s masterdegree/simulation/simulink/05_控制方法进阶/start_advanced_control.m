function info=start_advanced_control(method,action) % 05入口；选择方法0～5，并执行打开、单方法运行、六方法比较或验证。
% Open/run one method, compare all six, or repeat validation.
% start_advanced_control(2)        opens scheduled-PI configuration.
% start_advanced_control(5,'run')  runs constrained MPC only.
% start_advanced_control(0,'compare') compares all methods.
root=fileparts(mfilename('fullpath'));folder=fullfile(root,'02_模型与程序'); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前学习分类或模型工程的根目录；用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前程序所在文件夹的绝对路径。
addpath(root,'-begin');addpath(folder,'-begin');cd(folder); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径；切换当前工作目录，使后续相对路径与当前阶段一致。
P=advanced_params();C=advanced_control_config(P); % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为当前模型物理、控制和统计参数结构P；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C。
if nargin<1 || isempty(method) % 根据实际输入参数数量补上默认值或显示选择菜单；判定条件为“nargin<1 || isempty(method)”。
 choice=menu('选择控制方法',cellstr(C.labels)); % 显示学习阶段或算法选择菜单；用户取消时返回0；结果保存为菜单选择序号；0表示取消，选择后减1转换成方法编号。
 if choice==0,info=struct();return;end % 当条件“choice==0”成立时执行本行分支；计算或保存入口返回的阶段、方法、程序目录与结果目录信息结构；立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
 method=choice-1; % 将菜单从1开始的选择序号换成0～5算法编号，确保数组显示名称与实际方法对应。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if nargin<2,action="open";end % 当条件“nargin<2”成立时执行本行分支；计算或保存用户请求的操作名称，默认open只打开模型，run/compare/validate分别执行相应运行流程。
validateattributes(method,{'numeric'},{'scalar','integer','>=',0,'<=',5}); % 检查输入为规定范围内的单个整数阶段或方法编号，在访问对应数组前拒绝越界和不合法类型。
action=string(action);assert(any(action==["open","run","compare","validate"]),'Unknown action'); % 转换为MATLAB字符串，便于拼接名称、报告和文件路径；结果保存为用户请求的操作名称，默认open只打开模型，run/compare/validate分别执行相应运行流程；对当前必要条件执行断言，失败时报告“Unknown action”；只有满足条件才继续保存、运行或记录验证通过。
C.method=method; % 设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
model='Arresting_Advanced_Control';file=fullfile(folder,[model '.slx']); % 计算或保存当前要运行或编辑的Simulink模型名称；用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前读取、写入或核对的文件路径。
if bdIsLoaded(model),assert(strcmpi(get_param(model,'FileName'),file),'Close the model opened from a different folder first.');end % 当条件“bdIsLoaded(model)”成立时执行本行分支；核对已打开的同名模型是否来自本阶段目录；路径不一致时停止，防止仿真或保存到错误副本。
assignin('base','P',P);assignin('base','C',C); % 把已加载的P放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据；把已加载的C放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据。
fprintf('Control method %d: %s\n',method,C.labels(method+1)); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
output=fullfile(root,'03_对比结果'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为输出文件夹、子系统输出标识或结果输出，具体依所在函数上下文而定。
if action=="open" % 根据用户要求选择打开、单独仿真、比较或验证流程；判定条件为“action=="open"”。
 open_system(file); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
 arresting_model_init(model,true);workspace=get_param(model,'ModelWorkspace');workspace.assignin('P',P);workspace.assignin('C',C); % 将入口选定算法和参数写入本模型工作区，覆盖打开时的默认算法，避免显示与运行方法不一致。
elseif action=="compare" % 仅在前面分支未满足时继续判断“action=="compare"”，选择对应工况或绘图处理。
 run_advanced_comparison(); % 在相同对象和默认工况下依次运行六方法，保存完整时序、指标、图表与报告。
elseif action=="validate" % 仅在前面分支未满足时继续判断“action=="validate"”，选择对应工况或绘图处理。
 run_advanced_validation(); % 保留名义控制设计，验证镜像、参数变化、持续扰动、限流和步长细化。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
 [data,metrics]=simulate_advanced_control(P,C); % 运行当前P、C对应的一次05完整模型仿真并返回原始时序与指标；按函数签名分别取回data,metrics，~表示忽略该项输出。
 save(fullfile(output,sprintf('单方法_%d_完整结果.mat',method)),'P','C','data','metrics'); % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
 writetable(struct2table(metrics),fullfile(output,sprintf('单方法_%d_指标.csv',method))); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
 fig=figure('Position',[100 100 1100 750]);tiledlayout(2,2); % 创建绘图窗口并指定大小、可见性，生成曲线时不改变仿真算法；结果保存为当前创建的绘图窗口句柄；建立指定行列数的子图网格，compact缩小图间空白，方便同屏比较速度、张力、姿态或能量。
 nexttile;plot(data.time,data.values(:,[2 3]));title('Speed and reference (m/s)');grid on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；设置当前子图标题“Speed and reference (m/s)”，注明所比较的物理量或验证工况；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
 nexttile;plot(data.time,data.values(:,[9 10 11 12]));title('Tension and references (N)');grid on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；设置当前子图标题“Tension and references (N)”，注明所比较的物理量或验证工况；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
 nexttile;plot(data.time,data.values(:,5));title('Lateral position (m)');grid on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；设置当前子图标题“Lateral position (m)”，注明所比较的物理量或验证工况；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
 nexttile;plot(data.time,rad2deg(data.values(:,7)));title('Yaw (deg)');grid on; % 切换到下一个或指定子图区域，随后绘制对应物理量，与其他指标使用同一图窗比较；在当前子图绘制时间；横纵坐标由左侧数组指定，颜色、线宽和缩放仅用于比较显示；设置当前子图标题“Yaw (deg)”，注明所比较的物理量或验证工况；打开或设置图中网格，便于读取时间与幅值；不参与任何数值计算。
 exportgraphics(fig,fullfile(output,sprintf('单方法_%d_曲线.png',method)),'Resolution',160); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
 disp(struct2table(metrics)); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
info=struct('Stage',5,'Method',method,'Folder',folder,'ResultsFolder',output); % 计算或保存入口返回的阶段、方法、程序目录与结果目录信息结构。
end % 结束当前05入口；选择方法0～5，并执行打开、单方法运行、六方法比较或验证的语句块；返回上一层流程，不额外产生控制信号或数值状态。
