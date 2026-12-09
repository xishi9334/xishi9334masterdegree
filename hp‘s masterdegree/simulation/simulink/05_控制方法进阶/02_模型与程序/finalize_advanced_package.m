function finalize_advanced_package() % 更新05模型说明、执行连通性及代码解析检查，并重画预览和结果报告。
folder=fileparts(mfilename('fullpath'));addpath(folder); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
addpath(genpath('C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools')); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
gate=library.settingsLookup();assert(~gate.found||gate.gatePass); % 查询自定义库及块策略配置，只有未配置自定义库或检查允许后才继续建模；结果保存为已安装工具的自定义库与块策略查询结果；验证当前工具库检查允许继续：未使用自定义库，或其配置与策略检查已满足。
P=advanced_params();C=advanced_control_config(P);C.method=2; % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为当前模型物理、控制和统计参数结构P；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C；设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
assignin('base','P',P);assignin('base','C',C); % 把已加载的P放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据；把已加载的C放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据。
m='Arresting_Advanced_Control';file=fullfile(folder,[m '.slx']);open_system(file); % 计算或保存05模型名称；用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前读取、写入或核对的文件路径；在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
disp(model_read(m,'root','0')); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
b=find_system(m,'SearchDepth',1,'Name','Step04_Advanced_Controller'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为通过模型查询取得的块路径或S函数运行时对象。
op=struct('op','configure','target',['blk_' get_param(b{1},'SID')], ... % 计算或保存单个model_edit操作描述结构；表达式在下一行继续。
 'params',struct('BackgroundColor','yellow')); % 继续设置模块显示底色，仅用于区分控制、物理和保护功能；与上一行调用共同组成完整块或模型配置。
disp(model_edit(m,'root',['[' jsonencode(op) ']'],'incremental')); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
annotations=find_system(m,'FindAll','on','SearchDepth',1,'Type','annotation'); % 通过Simulink查询取得真实块路径、端口或图元句柄，避免猜测块名；结果保存为当前模型层级的文字注释句柄列表。
if ~isempty(annotations) % 判断“~isempty(annotations)”；只有条件成立才执行随后的这一分支，用于更新05模型说明、执行连通性及代码解析检查，并重画预览和结果报告。
 set_param(annotations(1),'Text',sprintf(['Advanced dual-brake arresting control comparison\n' ... % 配置所查询模型图元的实际属性；本行的对象与参数值见左侧调用。
 'C.method: 0 Fixed PI | 1 Smooth PI | 2 Scheduled PI | 3 LQR | 4 LQI | 5 Constrained MPC\n' ... % 补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
 'Inner control 5 ms; MPC 50 ms; nonlinear physical plant inherited from stage03\n' ... % 补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
 'Use START_05 or start_advanced_control. Parameters: advanced_params / advanced_control_config.'])); % 补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
check=model_check(m,'root','["unconnected_ports","unconnected_lines"]');disp(check); % 执行未连接端口、悬空线或相关结构检查，结果不能代替物理性能验证；结果保存为模型端口与连线检查结果文本；在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
assert(~contains(string(check),'has_errors')); % 要求模型端口和连线检查没有结构错误；该检查通过仍不等同于物理参数或控制性能已验证。
out=fullfile(folder,'..','04_验证与限制'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为最终验证与连通性日志目录。
f=fopen(fullfile(out,'最终模型连通性检查.txt'),'w','n','UTF-8');fprintf(f,'%s',string(check));fclose(f); % 以指定编码打开输出文本文件，返回文件句柄；失败时需要检查句柄是否为正；结果保存为QP目标函数线性项列向量，或UTF-8文件句柄；依据所在调用区分；向已打开的UTF-8文本文件写入当前报告或检查内容，使用%s保留文字的实际换行；关闭已打开的文件句柄，确保文字已刷新写入并释放文件占用。
files=dir(fullfile(folder,'*.m'));count=0; % 查询匹配路径的文件清单，供代码检查或模型文件遍历使用；返回值保存在files；计算或保存已处理连接或文件的计数器。
for k=1:numel(files) % 令k遍历“1:numel(files)”，对匹配的每个MATLAB文件执行检查或数据读取。
 diagnostics=checkcode(fullfile(folder,files(k).name),'-id'); % 计算或保存MATLAB代码检查结果或重算的MPC诊断字段，按具体调用来源区分。
 assert(~any(strcmp({diagnostics.id},'PARSE')),'Parse error');count=count+1; % 若MATLAB代码检查器报告解析错误就立即停止；风格建议不在此行当作语法失败；计算或保存已处理连接或文件的计数器。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
save_system(m,file); % 将当前模型结构与布局保存到指定SLX路径；这是构建或维护步骤，不应在日常比较时反复重建。
print(['-s' m],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png')); % 把当前曲线或模型图导出为指定PNG，并按给定分辨率保存；导出图是展示材料，不替代原始MAT时序。
plot_advanced_validation();write_advanced_report(); % 从已有变化工况数据绘制持续扰动对比、参数敏感性和限流未停车结果；从已保存CSV生成Markdown和HTML报告，说明方法取舍、失败记录与验证边界。
close_system(m,0); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件。
fprintf('FINAL_PACKAGE_CHECK_OK: %d MATLAB files; connectivity healthy; reports regenerated\n',count); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
end % 结束当前更新05模型说明、执行连通性及代码解析检查，并重画预览和结果报告的语句块；返回上一层流程，不额外产生控制信号或数值状态。
