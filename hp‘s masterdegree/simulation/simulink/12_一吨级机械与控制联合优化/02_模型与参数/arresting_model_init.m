function arresting_model_init(model,refresh,installCallbacks) % 为指定模型建立独立参数工作区，防止不同阶段共用基础工作区P时串用常数。
model=char(model); % 统一字符串与字符向量输入，保证SID与配置目标拼接为单个模型名称。
if nargin<2,refresh=false;end % 普通编译保留当前模型参数；只有显式刷新或刚打开模型时重新读取参数文件。
if nargin<3,installCallbacks=false;end % 只有重建模型时安装持久回调，日常打开和仿真不需要模型编辑工具。
folder=fileparts(get_param(model,'FileName')); % 由已打开模型的实际文件位置确定配套程序目录，不依赖MATLAB当前文件夹。
addpath(folder,'-begin'); % 将本模型的配套函数目录置于搜索路径前端，确保调用同阶段参数与几何函数。
cd(folder); % 切换到本模型程序目录；MATLAB当前目录优先于搜索路径，避免工程根目录旧同名函数抢先被调用。
packageFolder=fileparts(fileparts(folder)); % 由本阶段程序目录定位总学习目录，保留01～05现有相对结构。
cacheRoot=fullfile(packageFolder,'99_仿真缓存'); % 将自动生成文件集中归入独立缓存分类，不再散落到模型程序目录。
if refresh % 仅在打开模型或START刷新时配置目录，避免在模型编译回调期间更改生成设置。
 cacheConfig=Simulink.fileGenControl('getConfig'); % 先读取会话现有目录，同一学习目录的其他模型已配置过时无需重复设置。
 if ~strcmp(cacheConfig.CacheFolder,fullfile(cacheRoot,'运行缓存'))||~strcmp(cacheConfig.CodeGenFolder,fullfile(cacheRoot,'代码生成')) % 只有目录不同才更新，避免打开多个模型时重复触发生成路径变更。
 Simulink.fileGenControl('set','CacheFolder',fullfile(cacheRoot,'运行缓存'),'CodeGenFolder',fullfile(cacheRoot,'代码生成'),'createDir',true); % 将本次MATLAB会话的自动生成文件集中存放，不改变模型方程或控制参数。
 end % 结束生成目录变更判定。
end % 结束缓存目录设置，后续编译仅读取已配置的目录。
switch model % 按实际模型名称选择唯一的参数入口，不从基础工作区猜测参数属于哪个阶段。
 case 'ConstCurrent_Arrest_20kg',parameterFunction='const_current_arrest_params'; % 01：20kg恒流基线，含恒流电流和滚阻常数。
 case {'EM_Arresting_Prelim','EM_Arresting_PID'},parameterFunction='em_arresting_params'; % 02：论文尺度PI/PID，共用24000kg对象参数。
 case {'Detailed_Dual_Brake_Arresting','FullScale_Arresting_1t','Torque_Arrest_1t','Ramp_Arrest_1t','Feedback_Arrest_1t','Sensitivity_Arrest_1t','Joint_Arrest_1t'},parameterFunction='detailed_arresting_params'; % 03：平面双侧索路与执行器参数。
 case {'EM_Arresting_PI_20kg','EM_Arresting_PID_20kg'},parameterFunction='em_arresting_20kg_params'; % 04：20kg版PI/PID，避免误用论文质量。
 case 'Arresting_Advanced_Control',parameterFunction='advanced_params'; % 05：进阶算法共用物理对象及测试扰动力。
 otherwise,error('Arresting:UnknownModel','Unsupported model: %s',model); % 未登记模型立即停止，避免静默加载其他阶段的参数。
end % 结束模型与参数函数的对应关系选择。
expected=fullfile(folder,[parameterFunction '.m']); % 配套参数必须来自当前SLX所在目录，保证学习文件夹可独立移动。
assert(strcmpi(which(parameterFunction),expected),'Arresting:ParameterPath','Parameter function must resolve locally: %s',expected); % 拒绝同名参数函数从其他文件夹覆盖本阶段定义。
workspace=get_param(model,'ModelWorkspace'); % 取得本模型专用工作区；相同名称P在不同模型中互不覆盖。
if refresh||~workspace.hasVariable('P') % 新打开或显式刷新时读取默认参数；仿真编译期间不覆盖SimulationInput注入的参数。
 workspace.assignin('P',feval(parameterFunction)); % 在本模型工作区建立P，使常数块、增益块与初始状态都解析到本模型参数。
end % 结束物理参数的按需加载。
if strcmp(model,'Arresting_Advanced_Control')&&(refresh||~workspace.hasVariable('C')) % 只有05需要控制配置C；同样保留仿真期间的显式覆盖。
 workspace.assignin('C',advanced_control_config(workspace.getVariable('P'))); % 根据本模型的物理参数生成名义算法配置并存入独立工作区。
end % 结束进阶控制配置的按需加载。
if installCallbacks % 在构建结束时登记相同初始化规则，保证以后重建SLX也不会恢复共用基础参数的问题。
 toolkit=fullfile(getenv('USERPROFILE'),'.matlab','agentic-toolkits','simulink','tools');addpath(genpath(toolkit)); % 为重建步骤加载本机模型编辑工具，日常使用已保存SLX不执行此行。
 gate=library.settingsLookup();assert(~gate.found||gate.gatePass); % 检查块库配置允许继续，未配置自定义库时使用标准Simulink块。
 model_read(model,'root','0'); % 在修改回调前读取当前模型，确认作用范围是本模型根层。
 prefix=sprintf('addpath(fileparts(get_param(''%s'',''FileName'')),''-begin'');',model); % 从SLX的实际位置找到初始化函数，使整个阶段文件夹可以移动。
 params=struct('PostLoadFcn',[prefix sprintf('arresting_model_init(''%s'',true);',model)],'InitFcn',[prefix sprintf('arresting_model_init(''%s'',false);',model)]); % 打开时刷新默认值，编译时仅补齐缺失值，从而保留显式仿真覆盖。
 op=struct('op','configure','target',['config:' model],'params',params); % 创建只修改模型回调的操作，不调整块位置或改变控制算法。
 result=model_edit(model,'root',jsonencode({op}),'incremental');assert(contains(result,'status: ok')); % 通过model_edit登记回调并要求操作成功，避免构建出仅完成一部分的模型。
 blocks=find_system(model,'LookUnderMasks','all','Type','Block'); % 构建时遍历真实块路径，找出仍依赖基础工作区的解释执行函数。
 for k=1:numel(blocks) % 逐块检查表达式；普通常量和增益块由模型工作区自动解析，无需改名。
  try,expression=get_param(blocks{k},'MATLABFcn');catch,continue;end % 仅处理具有MATLABFcn参数的解释执行块，其他类型直接跳过。
  if ~contains(expression,',P)'),continue;end % 已显式读取模型参数的表达式无需重复改写。
  expression=strrep(expression,',P)',sprintf(',arresting_model_data(''%s''))',model)); % 将函数参数P改为显式从当前模型工作区取得，避免解释执行块运行时读取基础P。
  parent=get_param(blocks{k},'Parent');scope=['blk_' get_param(parent,'SID')]; % 通过查询得到真实父子系统的SID，不猜测块路径。
  if strcmp(parent,model),scope='root';end % 父级恰好是模型根层时使用工具的root作用域。
  model_read(model,scope,'0');id=['blk_' get_param(blocks{k},'SID')]; % 编辑前读取所在层，并取得目标块在当前模型中的唯一标识。
  op=struct('op','configure','target',id,'params',struct('MATLABFcn',expression)); % 只配置表达式，保持端口、物理方程与输出维度不变。
  result=model_edit(model,scope,jsonencode({op}),'incremental'); % 使用模型编辑工具修改该子系统内的目标表达式。
  model_read(model,scope,'0');model_check(model,scope,'["all"]');assert(contains(result,'status: ok')); % 编辑后立即检查结构与连线，并要求操作完整成功。
 end % 结束解释执行块参数来源修正。
 model_read(model,'root','0');model_check(model,'root','["all"]'); % 再次核对模型结构与端口连接，将诊断结果交给构建者查看。
end % 结束仅供模型构建使用的回调安装。
end % 结束初始化；不向基础工作区写P或C，也不改变动力学方程。
