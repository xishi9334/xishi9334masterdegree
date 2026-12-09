function info = start_arresting_demo(stage, action) % 总学习入口；选择01～05、定位相应文件夹、载入正确参数并打开或运行模型。
%START_ARRESTING_DEMO Open or run one self-contained learning stage.
%   start_arresting_demo(1)        opens the 20 kg constant-current model.
%   start_arresting_demo(2)        opens both paper PI/PID models.
%   start_arresting_demo(3)        opens the detailed dual-brake model.
%   start_arresting_demo(4)        opens both adapted 20 kg PI/PID models.
%   start_arresting_demo(1,"run")  simulates and plots stage 1.
%   start_arresting_demo(2,"run")  compares PI and PID on the same plant.
%   start_arresting_demo(3,"run")  compares all three detailed control modes.
%   start_arresting_demo(4,"run")  compares PI/PID for 20 kg, 20 m/s.
%   start_arresting_demo(2,"baseline") runs only the paper PI baseline.
% Original SLX files are not rebuilt or saved by this entry point.

packageFolder = fileparts(mfilename("fullpath")); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为总入口所在学习目录。
if nargin < 1 || isempty(stage) % 根据实际输入参数数量补上默认值或显示选择菜单；判定条件为“nargin < 1 || isempty(stage)”。
    stage = menu("选择学习阶段", ... % 显示学习阶段或算法选择菜单；用户取消时返回0；返回值保存在stage。
        "01 恒流动力学入门（20 kg、20 m/s）", ... % 按当前数组或调用约定继续列出01 恒流动力学入门（20 kg、20 m/s）；保持此顺序可确保接口、图例或日志列对应。
        "02 论文PI与PID对比（24000 kg、80 m/s）", ... % 按当前数组或调用约定继续列出02 论文PI与PID对比（24000 kg、80 m/s）；保持此顺序可确保接口、图例或日志列对应。
        "03 双侧张力与主动纠偏（20 kg、20 m/s）", ... % 按当前数组或调用约定继续列出03 双侧张力与主动纠偏（20 kg、20 m/s）；保持此顺序可确保接口、图例或日志列对应。
        "04 20kg版PI与PID对比（20 kg、20 m/s）", ... % 按当前数组或调用约定继续列出04 20kg版PI与PID对比（20 kg、20 m/s）；保持此顺序可确保接口、图例或日志列对应。
        "05 控制方法进阶（平滑PI、调度PI、LQR、LQI、MPC）", ...
        "06 一吨级全尺度初步仿真"); % 按当前数组或调用约定继续列出05 控制方法进阶（平滑PI、调度PI、LQR、LQI、MPC）；保持此顺序可确保接口、图例或日志列对应。
    if stage == 0 % 判断“stage == 0”；只有条件成立才执行随后的这一分支，用于总学习入口；选择01～05、定位相应文件夹、载入正确参数并打开或运行模型。
        info = struct(); % 计算或保存入口返回的阶段、方法、程序目录与结果目录信息结构。
        return % 立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if nargin < 2 % 根据实际输入参数数量补上默认值或显示选择菜单；判定条件为“nargin < 2”。
    action = "open"; % 计算或保存用户请求的操作名称，默认open只打开模型，run/compare/validate分别执行相应运行流程。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
validateattributes(stage, {'numeric'}, {'scalar','integer','>=',1,'<=',6}); % 检查输入为规定范围内的单个整数阶段或方法编号，在访问对应数组前拒绝越界和不合法类型。
action = string(action); % 转换为MATLAB字符串，便于拼接名称、报告和文件路径；结果保存为用户请求的操作名称，默认open只打开模型，run/compare/validate分别执行相应运行流程。
if ~isscalar(action) || ~any(action == ["open","run","baseline"]) % 根据用户要求选择打开、单独仿真、比较或验证流程；判定条件为“~isscalar(action) || ~any(action == ["open","run","baseline"])”。
    error("Arresting:UnknownAction", "操作只支持 open、run、baseline。"); % 主动抛出错误并停止当前流程，避免在模型路径、编辑状态或验证条件不满足时继续执行。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if action == "baseline" && stage ~= 2 % 根据用户要求选择打开、单独仿真、比较或验证流程；判定条件为“action == "baseline" && stage ~= 2”。
    error("Arresting:BaselineStage", "baseline 操作只用于第二阶段论文PI模型。"); % 主动抛出错误并停止当前流程，避免在模型路径、编辑状态或验证条件不满足时继续执行。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

if stage == 6 % 一吨级阶段使用独立入口与参数文件。
    fullscaleFolder=fullfile(packageFolder,"06_一吨级全尺度初步仿真"); % 定位总计划对应的新全尺度阶段。
    addpath(fullscaleFolder,'-begin'); % 注册本阶段独立学习入口。
    info=START_06(action); % 打开模型或执行三模式对照，并返回目录与指标。
    return % 完成本阶段请求后结束总入口。
end % 结束一吨级阶段分支。
if stage == 5 % 判断“stage == 5”；只有条件成立才执行随后的这一分支，用于总学习入口；选择01～05、定位相应文件夹、载入正确参数并打开或运行模型。
    advancedFolder=fullfile(packageFolder,"05_控制方法进阶"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为新05分类的目录路径。
    addpath(advancedFolder,'-begin'); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
    advancedAction=action; % 计算或保存把总入口操作转换成05入口可接受的操作名称，例如总入口run映射成六方法compare。
    if action == "run", advancedAction="compare"; end % 当条件“action == "run"”成立时执行本行分支；计算或保存把总入口操作转换成05入口可接受的操作名称，例如总入口run映射成六方法compare。
    info=start_advanced_control(2,advancedAction); % 计算或保存入口返回的阶段、方法、程序目录与结果目录信息结构。
    return % 立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

stageFolders = ["01_恒流动力学入门","02_论文PI与PID对比", ... % 计算或保存01～04原有学习分类文件夹名数组，05在前面的独立分支处理；表达式在下一行继续。
    "03_双侧张力与纠偏","04_20kg_PI与PID对比"]; % 按当前数组或调用约定继续列出03_双侧张力与纠偏；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出04_20kg_PI与PID对比；保持此顺序可确保接口、图例或日志列对应。
modelGroups = {{'ConstCurrent_Arrest_20kg'}, ... % 计算或保存每个原有阶段需要打开的SLX名称集合，PI/PID阶段包含两种模型；表达式在下一行继续。
    {'EM_Arresting_Prelim','EM_Arresting_PID'}, ... % 按当前数组或调用约定继续列出EM_Arresting_Prelim；EM_Arresting_PID；保持此顺序可确保接口、图例或日志列对应。
    {'Detailed_Dual_Brake_Arresting'}, ... % 按当前数组或调用约定继续列出Detailed_Dual_Brake_Arresting；保持此顺序可确保接口、图例或日志列对应。
    {'EM_Arresting_PI_20kg','EM_Arresting_PID_20kg'}}; % 按当前数组或调用约定继续列出EM_Arresting_PI_20kg；EM_Arresting_PID_20kg；保持此顺序可确保接口、图例或日志列对应。
parameterFunctions = ["const_current_arrest_params","em_arresting_params", ... % 计算或保存按阶段编号排列的参数函数名称，确保进入对应阶段时加载正确P；表达式在下一行继续。
    "detailed_arresting_params","em_arresting_20kg_params"]; % 按当前数组或调用约定继续列出detailed_arresting_params；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出em_arresting_20kg_params；保持此顺序可确保接口、图例或日志列对应。
runScripts = ["run_const_current_arrest_20kg.m","run_compare_pi_pid.m", ... % 计算或保存按阶段顺序排列的完整仿真或比较脚本名；表达式在下一行继续。
    "run_detailed_arresting_comparison.m","run_compare_pi_pid_20kg.m"]; % 按当前数组或调用约定继续列出run_detailed_arresting_comparison.m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出run_compare_pi_pid_20kg.m；保持此顺序可确保接口、图例或日志列对应。
stageRoot = fullfile(packageFolder,stageFolders(stage)); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为本学习阶段根目录。
stageFolder = fullfile(stageRoot,"02_模型与参数"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为本阶段模型与参数目录。

% Do not silently reuse a same-named model opened from the source archive.
for k = 1:numel(modelGroups{stage}) % 令k遍历“1:numel(modelGroups{stage})”，逐项处理modelGroups{stage}。
    model = modelGroups{stage}{k}; % 计算或保存当前要运行或编辑的Simulink模型名称。
    if bdIsLoaded(model) % 先确认模型是否已经打开，避免同名模型重复加载或误用其他目录副本；判定条件为“bdIsLoaded(model)”。
        loadedFile = get_param(model,"FileName"); % 读取模型、块、端口或连线的实际属性，不在本行改变算法；返回值保存在loadedFile。
        expectedFile = fullfile(stageFolder,model + ".slx"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前阶段同名模型的预期绝对路径。
        if ~strcmpi(char(loadedFile),char(expectedFile)) % 判断“~strcmpi(char(loadedFile),char(expectedFile))”；只有条件成立才执行随后的这一分支，用于总学习入口；选择01～05、定位相应文件夹、载入正确参数并打开或运行模型。
            error("Arresting:DifferentModelCopy", ... % 主动抛出错误并停止当前流程，避免在模型路径、编辑状态或验证条件不满足时继续执行。
                "同名模型已从其他目录打开：%s。请先保存并关闭该模型，再运行此入口。",loadedFile); % 按当前数组或调用约定继续列出同名模型已从其他目录打开：%s。请先保存并关闭该模型，再运行此入口。；保持此顺序可确保接口、图例或日志列对应。
        end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

% Stay in the selected folder so subsequent editor runs resolve locally.
% This is a folder collection, not a MATLAB Project; no recursive path setup.
addpath(packageFolder,'-begin'); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
addpath(stageFolder,'-begin'); % 把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
cd(stageFolder); % 切换当前工作目录，使后续相对路径与当前阶段一致。
rehash path; % 刷新MATLAB路径和函数查找缓存，确保刚加入的本地参数函数可以被找到。
expectedParameterFile = fullfile(stageFolder,parameterFunctions(stage) + ".m"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前阶段参数函数的预期路径。
if ~strcmpi(which(parameterFunctions(stage)),char(expectedParameterFile)) % 判断“~strcmpi(which(parameterFunctions(stage)),char(expectedParameterF…”；只有条件成立才执行随后的这一分支，用于总学习入口；选择01～05、定位相应文件夹、载入正确参数并打开或运行模型。
    error("Arresting:ParameterPath", "参数函数没有解析到当前阶段目录。"); % 主动抛出错误并停止当前流程，避免在模型路径、编辑状态或验证条件不满足时继续执行。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
assignin('base','P',feval(parameterFunctions(stage))); % 把已加载的P放入MATLAB基础工作区，便于命令窗口查看；Simulink实际从各自模型工作区读取参数，避免跨阶段覆盖。
fprintf("\n当前学习阶段：%s\n",stageFolders(stage)); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("参数入口：%s.m\n",parameterFunctions(stage)); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
fprintf("说明：%s\n",fullfile(stageRoot,"01_原理与操作说明","00_本阶段学习步骤.md")); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。

if action == "open" % 根据用户要求选择打开、单独仿真、比较或验证流程；判定条件为“action == "open"”。
    fprintf("已重新载入本阶段参数P。修改参数文件后，请再次运行本阶段START入口。\n"); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    fprintf("各模型使用独立参数工作区；修改参数文件后请再次运行本阶段START入口刷新。\n"); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    for k = 1:numel(modelGroups{stage}) % 令k遍历“1:numel(modelGroups{stage})”，逐项处理modelGroups{stage}。
        open_system(fullfile(stageFolder,modelGroups{stage}{k} + ".slx")); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
        arresting_model_init(modelGroups{stage}{k},true); % 刷新该模型专用工作区P，使编辑参数后再次运行START入口立即生效，且不串用其他阶段。
    end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    if action == "baseline" % 根据用户要求选择打开、单独仿真、比较或验证流程；判定条件为“action == "baseline"”。
        run(fullfile(stageFolder,"run_em_arresting.m")); % 运行当前阶段选中的完整脚本；路径由入口定位，可能执行仿真与保存结果，构建脚本则会重建模型。
    else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
        run(fullfile(stageFolder,runScripts(stage))); % 运行当前阶段选中的完整脚本；路径由入口定位，可能执行仿真与保存结果，构建脚本则会重建模型。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
    fprintf("\n本次曲线和MAT数据：%s\n",fullfile(stageRoot,"03_结果与分析")); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
info = struct('Stage',stage,'Folder',stageFolder, ... % 计算或保存入口返回的阶段、方法、程序目录与结果目录信息结构；表达式在下一行继续。
    'ParameterFile',expectedParameterFile,'ResultsFolder',fullfile(stageRoot,"03_结果与分析")); % 按当前数组或调用约定继续列出ParameterFile；ResultsFolder；03_结果与分析；保持此顺序可确保接口、图例或日志列对应。
end % 结束当前总学习入口；选择01～05、定位相应文件夹、载入正确参数并打开或运行模型的语句块；返回上一层流程，不额外产生控制信号或数值状态。
