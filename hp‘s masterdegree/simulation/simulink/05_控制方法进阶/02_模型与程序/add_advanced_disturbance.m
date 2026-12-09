function add_advanced_disturbance() % 在05质心横向力输入处添加默认零值的测试扰动力，供持续扰动验证使用。
% Add a transparent CG side-force input for steady-disturbance validation.
folder=fileparts(mfilename('fullpath')); addpath(folder); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
addpath(genpath('C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools')); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
gate=library.settingsLookup();assert(~gate.found||gate.gatePass); % 查询自定义库及块策略配置，只有未配置自定义库或检查允许后才继续建模；结果保存为已安装工具的自定义库与块策略查询结果；验证当前工具库检查允许继续：未使用自定义库，或其配置与策略检查已满足。
m='Arresting_Advanced_Control';open_system(fullfile(folder,[m '.slx'])); % 计算或保存05模型名称；在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
disp(model_read(m,'root','0')); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
if ~isempty(find_system(m,'SearchDepth',1,'Name','Test_Lateral_Disturbance')),return;end % 当条件“~isempty(find_system(m,'SearchDepth',1,'Name','Test_Lateral_Distu…”成立时执行本行分支；立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
plant=find_system(m,'SearchDepth',1,'Name','Step01_UAV_Planar_Dynamics'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为无人机平面动力学子系统名称或查询路径。
loads=find_system(m,'SearchDepth',1,'Name','Step15_Force_Resolution'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为合力与尾钩力矩分解子系统名称或查询路径。
p=['blk_' get_param(plant{1},'SID')]; f=['blk_' get_param(loads{1},'SID')]; % 计算或保存无人机平面动力学块的blk_SID标识；计算或保存索合力分解块的blk_SID标识。
ops={struct('op','add_block','type','Constant','name','Test_Lateral_Disturbance','ref','dist', ... % 计算或保存准备交给model_edit批量执行的结构操作列表；表达式在下一行继续。
 'params',struct('Value','P.externalLateralForce_N')), ... % 补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续向前述数组或调用传入施加在质心处的额外横向测试力，单位N；默认0，不直接施加尾钩偏航力矩；字段顺序与前面表头或格式串保持一致。
 struct('op','add_block','type','Sum','name','Cable_And_Test_Force','ref','sum','params',struct('Inputs','++')), ... % 向操作列表追加建块描述：建立所给名称和类型的标准块，并附带输入规则等参数；实际模型修改在后续model_edit中批量执行。
 struct('op','connect','target',[f '.y2 -> #sum.u1']), ... % 向操作列表追加源输出到目标输入的连接描述；#sum等名称只引用同一次编辑中刚创建的块。
 struct('op','connect','target','#dist.y1 -> #sum.u2'), ... % 向操作列表追加源输出到目标输入的连接描述；#sum等名称只引用同一次编辑中刚创建的块。
 struct('op','connect','target',['#sum.y1 -> ' p '.u2'])}; % 向操作列表追加源输出到目标输入的连接描述；#sum等名称只引用同一次编辑中刚创建的块。
result=model_edit(m,'root',jsonencode(ops),'incremental');disp(result); % 批量执行已描述的建块、接线或配置操作，并返回新SID及错误、警告信息；结果保存为模型编辑工具返回的状态、创建SID及警告信息；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
if contains(string(result),'status: partial') % 判断“contains(string(result),'status: partial')”；只有条件成立才执行随后的这一分支，用于在05质心横向力输入处添加默认零值的测试扰动力，供持续扰动验证使用。
 disp(model_read(m,'root','0'));disp(model_check(m,'root','["all"]')); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
 error('Disturbance edit partial'); % 主动抛出错误并停止当前流程，避免在模型路径、编辑状态或验证条件不满足时继续执行。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
check=model_check(m,'root','["unconnected_ports","unconnected_lines"]');disp(check); % 执行未连接端口、悬空线或相关结构检查，结果不能代替物理性能验证；结果保存为模型端口与连线检查结果文本；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
assert(~contains(string(check),'has_errors')); % 要求模型端口和连线检查没有结构错误；该检查通过仍不等同于物理参数或控制性能已验证。
save_system(m,fullfile(folder,[m '.slx'])); % 将当前模型结构与布局保存到指定SLX路径；这是构建或维护步骤，不应在日常比较时反复重建。
print(['-s' m],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png')); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
close_system(m,0); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件。
end % 结束当前在05质心横向力输入处添加默认零值的测试扰动力，供持续扰动验证使用的语句块；返回上一层流程，不额外产生控制信号或数值状态。
