%% Build a modular dual-brake UAV arresting model
% Every major physical or control step is isolated in a named subsystem.
% Run detailed_arresting_params.m to modify all tunable values.

modelName = "Detailed_Dual_Brake_Arresting"; % 计算或保存当前模型的唯一名称。
rootFolder = fileparts(mfilename("fullpath")); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为相应模型和程序所在目录。
modelFile = fullfile(rootFolder,modelName + ".slx"); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为模型SLX文件绝对路径。
P = detailed_arresting_params(); % 读取03或05精细对象的集中参数，原始占位值不会在此自动变成实测值；结果保存为当前模型物理、控制和统计参数结构P。
assignin("base","P",P); % 把已加载的P放入MATLAB基础工作区，使Simulink参数表达式能解析到本阶段数据。

if bdIsLoaded(modelName) % 先确认模型是否已经打开，避免同名模型重复加载或误用其他目录副本；判定条件为“bdIsLoaded(modelName)”。
    close_system(modelName,0); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if isfile(modelFile) % 先确认目标文件存在与否，再决定读取、构建或拒绝覆盖；判定条件为“isfile(modelFile)”。
    delete(modelFile); % 删除构建脚本准备覆盖的同名旧模型文件；这是原脚本的重建行为，本次仅解释代码、不执行此删除。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

new_system(modelName); % 创建新的Simulink模型容器；此时还未具备完整物理方块和连线。
open_system(modelName); % 在MATLAB中打开指定模型或子系统，让对应结构可见；打开并不等于开始时间仿真。
set_param(modelName, ... % 配置所查询模型图元的实际属性；本行的对象与参数值见左侧调用。
    "Solver","ode23t", ... % 继续设置连续求解器名称，影响积分方法而不是控制算法；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "SolverType","Variable-step", ... % 继续设置固定或变步长求解策略；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "StopTime","P.simulationStopTime_s", ... % 继续设置仿真终止时间表达式，实际停车仍由速度阈值另行统计；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "MaxStep","P.maxStep_s", ... % 继续设置求解器最大积分步长，单位s；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "SignalLogging","on", ... % 继续设置是否启用信号日志；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "ReturnWorkspaceOutputs","on", ... % 继续设置是否以SimulationOutput对象返回仿真结果；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "InitFcn","if ~exist('P','var'), P=detailed_arresting_params(); end"); % 继续设置模型初始化回调，负责补齐本阶段参数与控制配置；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。

% Top-level functional components.
addSubsystem(modelName,"Step01_UAV_Planar_Dynamics",[1510 450 1720 690],"cyan"); % 添加名称、位置与底色均已指定的功能子系统“Step01_UAV_Planar_Dynamics”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step02_Cable_Geometry",[70 500 270 740],"lightBlue"); % 添加名称、位置与底色均已指定的功能子系统“Step02_Cable_Geometry”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step03_Sensors",[310 520 490 760],"green"); % 添加名称、位置与底色均已指定的功能子系统“Step03_Sensors”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step04_Longitudinal_Reference",[540 70 750 190],"yellow"); % 添加名称、位置与底色均已指定的功能子系统“Step04_Longitudinal_Reference”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step05_Lateral_Guidance",[540 220 750 365],"yellow"); % 添加名称、位置与底色均已指定的功能子系统“Step05_Lateral_Guidance”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step06_Tension_Allocator",[800 80 1020 330],"orange"); % 添加名称、位置与底色均已指定的功能子系统“Step06_Tension_Allocator”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step07_Left_Tension_PI",[1060 40 1245 150],"yellow"); % 添加名称、位置与底色均已指定的功能子系统“Step07_Left_Tension_PI”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step08_Right_Tension_PI",[1060 190 1245 300],"yellow"); % 添加名称、位置与底色均已指定的功能子系统“Step08_Right_Tension_PI”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step09_Mode_Selector",[1280 95 1440 245],"gray"); % 添加名称、位置与底色均已指定的功能子系统“Step09_Mode_Selector”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step10_Safety_Limiter",[1280 285 1460 510],"red"); % 添加名称、位置与底色均已指定的功能子系统“Step10_Safety_Limiter”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step11_Left_Brake_Actuator",[1030 390 1240 575],"magenta"); % 添加名称、位置与底色均已指定的功能子系统“Step11_Left_Brake_Actuator”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step12_Right_Brake_Actuator",[1030 625 1240 810],"magenta"); % 添加名称、位置与底色均已指定的功能子系统“Step12_Right_Brake_Actuator”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step13_Left_Cable_Drum",[760 420 970 610],"lightBlue"); % 添加名称、位置与底色均已指定的功能子系统“Step13_Left_Cable_Drum”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step14_Right_Cable_Drum",[760 650 970 840],"lightBlue"); % 添加名称、位置与底色均已指定的功能子系统“Step14_Right_Cable_Drum”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step15_Force_Resolution",[1270 560 1460 790],"lightBlue"); % 添加名称、位置与底色均已指定的功能子系统“Step15_Force_Resolution”，将对应物理或控制步骤单独封装，便于分层阅读。
addSubsystem(modelName,"Step16_Data_Logging",[1770 70 1970 730],"gray"); % 添加名称、位置与底色均已指定的功能子系统“Step16_Data_Logging”，将对应物理或控制步骤单独封装，便于分层阅读。

add_block("simulink/Sources/Constant",modelName + "/Control_Mode", ... % 从标准库添加常量块“Control_Mode”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Value","P.controlMode","Position",[80 80 160 110]); % 继续设置常量块输出的数值或参数表达式；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。

buildGeometry(modelName + "/Step02_Cable_Geometry"); % 构建根据无人机平面状态计算索路几何的子系统；所给scope限定此次构建位置。
buildSensors(modelName + "/Step03_Sensors"); % 构建张力与平面状态测量滤波子系统；所给scope限定此次构建位置。
buildReference(modelName + "/Step04_Longitudinal_Reference"); % 构建距离速度参考与纵向制动力生成子系统；所给scope限定此次构建位置。
buildGuidance(modelName + "/Step05_Lateral_Guidance"); % 构建横偏、横向速度、偏航与偏航角速度反馈的纠偏子系统；所给scope限定此次构建位置。
buildAllocator(modelName + "/Step06_Tension_Allocator"); % 构建基于索方向的左右张力分配子系统；所给scope限定此次构建位置。
buildTensionPI(modelName + "/Step07_Left_Tension_PI","Left"); % 构建单侧张力前馈PI、电流限幅及反算抗饱和通路；所给scope限定此次构建位置。
buildTensionPI(modelName + "/Step08_Right_Tension_PI","Right"); % 构建单侧张力前馈PI、电流限幅及反算抗饱和通路；所给scope限定此次构建位置。
buildModeSelector(modelName + "/Step09_Mode_Selector"); % 构建恒流与闭环控制模式选择子系统；所给scope限定此次构建位置。
buildSafety(modelName + "/Step10_Safety_Limiter"); % 构建过张力、超速和过温软件保护子系统；所给scope限定此次构建位置。
buildBrakeActuator(modelName + "/Step11_Left_Brake_Actuator","Left"); % 构建电流变化率、一阶响应、转矩查表、功率与热模型；所给scope限定此次构建位置。
buildBrakeActuator(modelName + "/Step12_Right_Brake_Actuator","Right"); % 构建电流变化率、一阶响应、转矩查表、功率与热模型；所给scope限定此次构建位置。
buildCableDrum(modelName + "/Step13_Left_Cable_Drum", ... % 构建只受拉弹性索、阻尼、卷筒转动与放索长度子系统；所给scope限定此次构建位置。
    "P.cableRestLeft_m","Left"); % 按当前数组或调用约定继续列出P.cableRestLeft_m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Left；保持此顺序可确保接口、图例或日志列对应。
buildCableDrum(modelName + "/Step14_Right_Cable_Drum", ... % 构建只受拉弹性索、阻尼、卷筒转动与放索长度子系统；所给scope限定此次构建位置。
    "P.cableRestRight_m","Right"); % 按当前数组或调用约定继续列出P.cableRestRight_m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出Right；保持此顺序可确保接口、图例或日志列对应。
buildForceResolution(modelName + "/Step15_Force_Resolution"); % 构建索张力投影与尾钩偏航力矩计算子系统；所给scope限定此次构建位置。
buildPlant(modelName + "/Step01_UAV_Planar_Dynamics"); % 构建无人机纵向、横向及偏航三自由度运动积分通路；所给scope限定此次构建位置。
buildLogging(modelName + "/Step16_Data_Logging"); % 按统一28路顺序构建工作区日志打包子系统；所给scope限定此次构建位置。

% Short aliases improve readability below.
geo = "Step02_Cable_Geometry"; sens = "Step03_Sensors"; % 计算或保存索路几何子系统的名称别名；计算或保存状态和张力测量子系统名称别名。
ref = "Step04_Longitudinal_Reference"; guide = "Step05_Lateral_Guidance"; % 计算或保存本次操作内用于引用新块的别名，或基准数据，按所在函数区分；计算或保存横向引导子系统别名或预测中的横向力残差系数，按本函数用途使用。
alloc = "Step06_Tension_Allocator"; piL = "Step07_Left_Tension_PI"; % 计算或保存左右张力分配器的名称别名；计算或保存左张力PI子系统名称或SID。
piR = "Step08_Right_Tension_PI"; select = "Step09_Mode_Selector"; % 计算或保存右张力PI子系统名称或SID；计算或保存旧控制模式选择器名称或预测软边界选择矩阵，按本函数用途使用。
safe = "Step10_Safety_Limiter"; brakeL = "Step11_Left_Brake_Actuator"; % 计算或保存安全限制子系统名称或SID；计算或保存左制动器执行器子系统名称。
brakeR = "Step12_Right_Brake_Actuator"; drumL = "Step13_Left_Cable_Drum"; % 计算或保存右制动器执行器子系统名称；计算或保存左索与卷筒子系统名称。
drumR = "Step14_Right_Cable_Drum"; loads = "Step15_Force_Resolution"; % 计算或保存右索与卷筒子系统名称；计算或保存合力与尾钩力矩分解子系统名称或查询路径。
plant = "Step01_UAV_Planar_Dynamics"; log = "Step16_Data_Logging"; % 计算或保存无人机平面动力学子系统名称或查询路径；计算或保存28路统一日志子系统名称或SID。

% Plant states -> geometry and sensors.
for k = 1:6 % 令k遍历“1:6”，逐项处理1:6。
    add_line(modelName,plant + "/" + k,geo + "/" + k,"autorouting","on"); % 把“/”连接到“/”，建立到的信号通路。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
add_line(modelName,drumL + "/1",sens + "/1","autorouting","on"); % 把“/1”连接到“/1”，建立1到1的信号通路。
add_line(modelName,drumR + "/1",sens + "/2","autorouting","on"); % 把“/1”连接到“/2”，建立1到2的信号通路。
for k = 1:6 % 令k遍历“1:6”，逐项处理1:6。
    add_line(modelName,plant + "/" + k,sens + "/" + (k+2),"autorouting","on"); % 把“/”连接到“/”，建立到的信号通路。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

% Measured states -> high-level control.
add_line(modelName,sens + "/3",ref + "/1","autorouting","on"); % 把“/3”连接到“/1”，建立3到1的信号通路。
add_line(modelName,sens + "/5",ref + "/2","autorouting","on"); % 把“/5”连接到“/2”，建立5到2的信号通路。
add_line(modelName,sens + "/4",guide + "/1","autorouting","on"); % 把“/4”连接到“/1”，建立4到1的信号通路。
add_line(modelName,sens + "/6",guide + "/2","autorouting","on"); % 把“/6”连接到“/2”，建立6到2的信号通路。
add_line(modelName,sens + "/7",guide + "/3","autorouting","on"); % 把“/7”连接到“/3”，建立7到3的信号通路。
add_line(modelName,sens + "/8",guide + "/4","autorouting","on"); % 把“/8”连接到“/4”，建立8到4的信号通路。
add_line(modelName,"Control_Mode/1",guide + "/5","autorouting","on"); % 把“Control_Mode/1”连接到“/5”，建立控制模式1到5的信号通路。

% Desired force -> geometry-aware tension allocation.
add_line(modelName,ref + "/2",alloc + "/1","autorouting","on"); % 把“/2”连接到“/1”，建立2到1的信号通路。
add_line(modelName,guide + "/1",alloc + "/2","autorouting","on"); % 把“/1”连接到“/2”，建立1到2的信号通路。
add_line(modelName,geo + "/5",alloc + "/3","autorouting","on"); % 把“/5”连接到“/3”，建立5到3的信号通路。
add_line(modelName,geo + "/6",alloc + "/4","autorouting","on"); % 把“/6”连接到“/4”，建立6到4的信号通路。
add_line(modelName,geo + "/7",alloc + "/5","autorouting","on"); % 把“/7”连接到“/5”，建立7到5的信号通路。
add_line(modelName,geo + "/8",alloc + "/6","autorouting","on"); % 把“/8”连接到“/6”，建立8到6的信号通路。
add_line(modelName,geo + "/9",alloc + "/7","autorouting","on"); % 把“/9”连接到“/7”，建立9到7的信号通路。
add_line(modelName,"Control_Mode/1",alloc + "/8","autorouting","on"); % 把“Control_Mode/1”连接到“/8”，建立控制模式1到8的信号通路。

% Independent left/right tension loops.
add_line(modelName,alloc + "/1",piL + "/1","autorouting","on"); % 把“/1”连接到“/1”，建立1到1的信号通路。
add_line(modelName,sens + "/1",piL + "/2","autorouting","on"); % 把“/1”连接到“/2”，建立1到2的信号通路。
add_line(modelName,alloc + "/2",piR + "/1","autorouting","on"); % 把“/2”连接到“/1”，建立2到1的信号通路。
add_line(modelName,sens + "/2",piR + "/2","autorouting","on"); % 把“/2”连接到“/2”，建立2到2的信号通路。
add_line(modelName,"Control_Mode/1",select + "/1","autorouting","on"); % 把“Control_Mode/1”连接到“/1”，建立控制模式1到1的信号通路。
add_line(modelName,piL + "/1",select + "/2","autorouting","on"); % 把“/1”连接到“/2”，建立1到2的信号通路。
add_line(modelName,piR + "/1",select + "/3","autorouting","on"); % 把“/1”连接到“/3”，建立1到3的信号通路。

% Safety supervision and actuator commands.
add_line(modelName,select + "/1",safe + "/1","autorouting","on"); % 把“/1”连接到“/1”，建立1到1的信号通路。
add_line(modelName,select + "/2",safe + "/2","autorouting","on"); % 把“/2”连接到“/2”，建立2到2的信号通路。
add_line(modelName,drumL + "/1",safe + "/3","autorouting","on"); % 把“/1”连接到“/3”，建立1到3的信号通路。
add_line(modelName,drumR + "/1",safe + "/4","autorouting","on"); % 把“/1”连接到“/4”，建立1到4的信号通路。
add_line(modelName,drumL + "/2",safe + "/5","autorouting","on"); % 把“/2”连接到“/5”，建立2到5的信号通路。
add_line(modelName,drumR + "/2",safe + "/6","autorouting","on"); % 把“/2”连接到“/6”，建立2到6的信号通路。
add_line(modelName,brakeL + "/3",safe + "/7","autorouting","on"); % 把“/3”连接到“/7”，建立3到7的信号通路。
add_line(modelName,brakeR + "/3",safe + "/8","autorouting","on"); % 把“/3”连接到“/8”，建立3到8的信号通路。
add_line(modelName,safe + "/1",brakeL + "/1","autorouting","on"); % 把“/1”连接到“/1”，建立1到1的信号通路。
add_line(modelName,drumL + "/2",brakeL + "/2","autorouting","on"); % 把“/2”连接到“/2”，建立2到2的信号通路。
add_line(modelName,safe + "/2",brakeR + "/1","autorouting","on"); % 把“/2”连接到“/1”，建立2到1的信号通路。
add_line(modelName,drumR + "/2",brakeR + "/2","autorouting","on"); % 把“/2”连接到“/2”，建立2到2的信号通路。

% Nonlinear cable/drum mechanics.
add_line(modelName,geo + "/1",drumL + "/1","autorouting","on"); % 把“/1”连接到“/1”，建立1到1的信号通路。
add_line(modelName,geo + "/3",drumL + "/2","autorouting","on"); % 把“/3”连接到“/2”，建立3到2的信号通路。
add_line(modelName,brakeL + "/2",drumL + "/3","autorouting","on"); % 把“/2”连接到“/3”，建立2到3的信号通路。
add_line(modelName,geo + "/2",drumR + "/1","autorouting","on"); % 把“/2”连接到“/1”，建立2到1的信号通路。
add_line(modelName,geo + "/4",drumR + "/2","autorouting","on"); % 把“/4”连接到“/2”，建立4到2的信号通路。
add_line(modelName,brakeR + "/2",drumR + "/3","autorouting","on"); % 把“/2”连接到“/3”，建立2到3的信号通路。

% Cable branch forces -> rigid-body plant.
add_line(modelName,drumL + "/1",loads + "/1","autorouting","on"); % 把“/1”连接到“/1”，建立1到1的信号通路。
add_line(modelName,drumR + "/1",loads + "/2","autorouting","on"); % 把“/1”连接到“/2”，建立1到2的信号通路。
for k = 5:8 % 令k遍历“5:8”，逐项处理5:8。
    add_line(modelName,geo + "/" + k,loads + "/" + (k-2),"autorouting","on"); % 把“/”连接到“/”，建立到的信号通路。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
add_line(modelName,plant + "/5",loads + "/7","autorouting","on"); % 把“/5”连接到“/7”，建立5到7的信号通路。
add_line(modelName,loads + "/1",plant + "/1","autorouting","on"); % 把“/1”连接到“/1”，建立1到1的信号通路。
add_line(modelName,loads + "/2",plant + "/2","autorouting","on"); % 把“/2”连接到“/2”，建立2到2的信号通路。
add_line(modelName,loads + "/3",plant + "/3","autorouting","on"); % 把“/3”连接到“/3”，建立3到3的信号通路。

% Data logging port order is documented inside Step16_Data_Logging.
logSources = [ ... % 计算或保存28个日志输入各自对应的源输出表达式，顺序必须与通道名和读取脚本一致；表达式在下一行继续。
    ref+"/3", plant+"/3", ref+"/1", plant+"/7", ... % 定义日志前4路的来源：相对行程、实际纵向速度、参考速度和纵向加速度，单位依次m、m/s、m/s、m/s²。
    plant+"/2", plant+"/4", plant+"/5", plant+"/6", ... % 定义第5～8路日志：横向位置m、横向速度m/s、偏航角rad及偏航角速度rad/s。
    drumL+"/1", drumR+"/1", alloc+"/1", alloc+"/2", ... % 定义第9～12路日志：左右真实张力与左右张力参考，单位均为N。
    brakeL+"/1", brakeR+"/1", drumL+"/2", drumR+"/2", ... % 定义第13～16路日志：左右实际电流A及左右卷筒角速度rad/s。
    brakeL+"/3", brakeR+"/3", loads+"/1", loads+"/2", ... % 定义第17～20路日志：左右温度°C、纵向合力N及横向合力N。
    guide+"/1", safe+"/3", alloc+"/3", alloc+"/4", ... % 定义第21～24路日志：期望横向力N、保护故障码、接索渐入系数及参考合力分配误差N。
    brakeL+"/5", brakeR+"/5", drumL+"/3", drumR+"/3"]; % 补齐第25～28路日志：左右模拟给定V与左右放索长度m；按此顺序结束全部28路源列表。
for k = 1:numel(logSources) % 令k遍历“1:numel(logSources)”，逐项处理28个日志输入各自对应的源输出表达式，顺序必须与通道名和读取脚本一致。
    add_line(modelName,logSources(k),log + "/" + k,"autorouting","on"); % 按表达式给出的源输出端口与目标输入端口接线；循环索引决定当前通道，autorouting只处理显示路径，不增加延迟。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。

note = sprintf([ ... % 按格式串组装输出文字或文件名，不改变用于计算的原始数值；结果保存为模型图中显示的说明文字。
    'Detailed dual-brake arresting model\n' ... % 按当前数组或调用约定继续列出Detailed dual-brake arresting model\n；保持此顺序可确保接口、图例或日志列对应。
    'Mode 0: constant current | Mode 1: longitudinal tension control | Mode 2: active differential correction\n' ... % 按当前数组或调用约定继续列出Mode 0: constant current | Mode 1: longitudinal tension…；保持此顺序可确保接口、图例或日志列对应。
    'Blue: physics  Yellow/orange: control  Magenta: electromagnetic brake  Red: safety\n' ... % 按当前数组或调用约定继续列出Blue: physics Yellow/orange: control Magenta: electroma…；保持此顺序可确保接口、图例或日志列对应。
    'Change parameters only in detailed_arresting_params.m before editing individual blocks.']); % 按当前数组或调用约定继续列出Change parameters only in detailed_arresting_params.m b…；保持此顺序可确保接口、图例或日志列对应。
ann = Simulink.Annotation(modelName,note); % 计算或保存模型说明注释对象，不参与数值计算。
ann.Position = [70 850 1040 940]; % 设置精细模型顶层说明框的像素位置，帮助读者识别模式与功能颜色，不影响控制结果。

set_param(modelName,"SimulationCommand","update"); % 配置模型编译更新命令；update只检查和更新图，不表示完成时间仿真；本行的对象与参数值见左侧调用。
save_system(modelName,modelFile); % 将当前模型结构与布局保存到指定SLX路径；这是构建或维护步骤，不应在日常比较时反复重建。
arresting_model_init(modelName,true,true); % 在模型首次保存、获得本地文件路径后安装独立参数加载回调，保证直接打开新SLX也能正确解析常数。
save_system(modelName,modelFile); % 将已安装的初始化回调和独立参数工作区再次保存，确保下次直接打开即可使用。
close_system(modelName,0); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件。
fprintf("Built modular model: %s\n",modelFile); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。

%% Local builder functions
function addSubsystem(modelName,name,position,color) % 添加命名、定位和着色的子系统，并清理默认内部内容。
path = modelName + "/" + name; % 计算或保存当前待创建块的完整模型路径。
add_block("simulink/Ports & Subsystems/Subsystem",path, ... % 从标准库添加Subsystem块；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Position",position,"BackgroundColor",color); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；模块显示底色，仅用于区分控制、物理和保护功能；与上一行调用共同组成完整块或模型配置。
Simulink.SubSystem.deleteContents(path); % 移除新子系统默认的内部端口与连线，随后按本模型需求重新创建；只在重建脚本中执行。
end % 结束当前添加命名、定位和着色的子系统，并清理默认内部内容的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function addIn(scope,name,port,y) % 添加有名称、编号与位置的子系统输入端口。
add_block("simulink/Ports & Subsystems/In1",scope + "/" + name, ... % 从标准库添加输入口块“”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Port",num2str(port),"Position",[25 y 55 y+20]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
end % 结束当前添加有名称、编号与位置的子系统输入端口的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function addOut(scope,name,port,y) % 添加有名称、编号与位置的子系统输出端口。
add_block("simulink/Ports & Subsystems/Out1",scope + "/" + name, ... % 从标准库添加输出口块“”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Port",num2str(port),"Position",[655 y 685 y+20]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
end % 结束当前添加有名称、编号与位置的子系统输出端口的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function addNote(scope,textValue,position) % 在相应模型层级添加解释性注释，不参与数值计算。
ann = Simulink.Annotation(scope,textValue); % 计算或保存模型说明注释对象，不参与数值计算。
ann.Position = position; % 使用调用者传入的矩形坐标放置说明文字，使不同子系统的注释避开主计算通路。
end % 结束当前在相应模型层级添加解释性注释，不参与数值计算的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function addInterpreted(scope,name,expression,outDims,position) % 添加解释执行MATLAB函数的块，并指定表达式、输出维度与显示位置。
add_block("simulink/User-Defined Functions/Interpreted MATLAB Function", ... % 从标准库添加InterpretedMATLABFunction块；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    scope + "/" + name,"MATLABFcn",expression, ... % 补齐解释执行块的完整路径及MATLAB函数表达式，后续由Simulink在仿真步内调用该表达式。
    "OutputDimensions",outDims,"Position",position); % 继续设置解释函数输出向量维数，需与后续Demux及端口一致；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
end % 结束当前添加解释执行MATLAB函数的块，并指定表达式、输出维度与显示位置的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildGeometry(scope) % 构建根据无人机平面状态计算索路几何的子系统。
names = ["x_m","y_m","vx_mps","vy_mps","psi_rad","yawRate_radps"]; % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表。
for k=1:6, addIn(scope,names(k),k,35+45*(k-1)); end % 令k遍历“1:6”，逐项处理1:6；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Signal Routing/Mux",scope + "/Pack_States", ... % 从标准库添加多路打包块“Pack_States”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","6","Position",[105 45 110 285]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addInterpreted(scope,"Nonlinear_Hook_Geometry","arrest_geometry(u,P)", ... % 添加解释执行MATLAB函数的计算块“Nonlinear_Hook_Geometry”，并继续指定函数表达式、向量输出维度和显示位置。
    "10",[155 120 330 190]); % 按当前数组或调用约定继续列出10；保持此顺序可确保接口、图例或日志列对应。
add_block("simulink/Signal Routing/Demux",scope + "/Unpack_Geometry", ... % 从标准库添加多路解包块“Unpack_Geometry”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Outputs","10","Position",[380 30 385 320]); % 继续设置解包后的输出通道数量或各组维度；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
outs = ["lengthLeft_m","lengthRight_m","lengthRateLeft_mps", ... % 计算或保存子系统输出端口名称列表，顺序决定外部端口编号；表达式在下一行继续。
    "lengthRateRight_mps","uLx","uLy","uRx","uRy","xHook_m","yHook_m"]; % 按当前数组或调用约定继续列出lengthRateRight_mps；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出uLx；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出uLy；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出uRx；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出uRy；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出xHook_m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出yHook_m；保持此顺序可确保接口、图例或日志列对应。
for k=1:10, addOut(scope,outs(k),k,20+32*(k-1)); end % 令k遍历“1:10”，逐项处理1:10；添加当前子系统的输出端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
for k=1:6, add_line(scope,names(k)+"/1","Pack_States/"+k); end % 令k遍历“1:6”，逐项处理1:6；把“/1”连接到“Pack_States/”，建立1到打包States的信号通路。
add_line(scope,"Pack_States/1","Nonlinear_Hook_Geometry/1"); % 把“Pack_States/1”连接到“Nonlinear_Hook_Geometry/1”，建立打包States1到NonlinearHook几何1的信号通路。
add_line(scope,"Nonlinear_Hook_Geometry/1","Unpack_Geometry/1"); % 把“Nonlinear_Hook_Geometry/1”连接到“Unpack_Geometry/1”，建立NonlinearHook几何1到解包几何1的信号通路。
for k=1:10, add_line(scope,"Unpack_Geometry/"+k,outs(k)+"/1"); end % 令k遍历“1:10”，逐项处理1:10；把“Unpack_Geometry/”连接到“/1”，建立解包几何到1的信号通路。
addNote(scope,"计算挂钩位置、左右索长、索长变化率和两条索的单位方向。非线性公式在 arrest_geometry.m。",[100 335 610 385]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建根据无人机平面状态计算索路几何的子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildSensors(scope) % 构建张力与平面状态测量滤波子系统。
names = ["tensionLeft_N","tensionRight_N","x_m","y_m", ... % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表；表达式在下一行继续。
    "vx_mps","vy_mps","psi_rad","yawRate_radps"]; % 按当前数组或调用约定继续列出保存纵向速度或对应参考速度时序，单位m/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出vy_mps；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出psi_rad；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出yawRate_radps；保持此顺序可确保接口、图例或日志列对应。
for k=1:8, addIn(scope,names(k),k,30+42*(k-1)); end % 令k遍历“1:8”，逐项处理1:8；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
for k=1:2 % 令k遍历“1:2”，逐项处理1:2。
    add_block("simulink/Continuous/Transfer Fcn",scope + "/Tension_LPF_" + k, ... % 从标准库添加TransferFcn块“Tension_LPF_”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
        "Numerator","1","Denominator","[P.tensionSensorTimeConstant_s 1]", ... % 继续设置传递函数分子系数；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置传递函数分母系数；一阶时间常数在这里定义；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
        "Position",[170 20+70*k 315 50+70*k]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
for k=3:8 % 令k遍历“3:8”，逐项处理3:8。
    add_block("simulink/Discrete/Zero-Order Hold",scope + "/Sample_State_" + k, ... % 从标准库添加Zero-OrderHold块“Sample_State_”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
        "SampleTime","P.controllerSampleTime_s", ... % 继续设置数字块的采样周期，单位s；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
        "Position",[170 80+45*k 315 110+45*k]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
for k=1:8, addOut(scope,"measured_"+names(k),k,30+42*(k-1)); end % 令k遍历“1:8”，逐项处理1:8；添加当前子系统的输出端口“measured_”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_line(scope,names(1)+"/1","Tension_LPF_1/1"); % 把“/1”连接到“Tension_LPF_1/1”，建立1到张力LPF11的信号通路。
add_line(scope,names(2)+"/1","Tension_LPF_2/1"); % 把“/1”连接到“Tension_LPF_2/1”，建立1到张力LPF21的信号通路。
add_line(scope,"Tension_LPF_1/1","measured_"+names(1)+"/1"); % 把“Tension_LPF_1/1”连接到“/1”，建立张力LPF11到1的信号通路。
add_line(scope,"Tension_LPF_2/1","measured_"+names(2)+"/1"); % 把“Tension_LPF_2/1”连接到“/1”，建立张力LPF21到1的信号通路。
for k=3:8 % 令k遍历“3:8”，逐项处理3:8。
    add_line(scope,names(k)+"/1","Sample_State_"+k+"/1"); % 把“/1”连接到“/1”，建立1到1的信号通路。
    add_line(scope,"Sample_State_"+k+"/1","measured_"+names(k)+"/1"); % 把“/1”连接到“/1”，建立1到1的信号通路。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
addNote(scope,"张力先低通，位置/速度/姿态按控制周期采样。后续可在这里加入噪声、偏置、量化和延迟。",[95 405 620 455]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建张力与平面状态测量滤波子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildReference(scope) % 构建距离速度参考与纵向制动力生成子系统。
addIn(scope,"xMeasured_m",1,70); addIn(scope,"vxMeasured_mps",2,130); % 添加当前子系统的输入端口“xMeasured_m”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输入端口“vxMeasured_mps”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Signal Routing/Mux",scope + "/Pack", ... % 从标准库添加多路打包块“Pack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","2","Position",[110 70 115 160]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addInterpreted(scope,"Distance_Based_Profile", ... % 添加解释执行MATLAB函数的计算块“Distance_Based_Profile”，并继续指定函数表达式、向量输出维度和显示位置。
    "arrest_reference_manager(u,P)","3",[175 90 365 140]); % 按当前数组或调用约定继续列出arrest_reference_manager(u,P)；3；保持此顺序可确保接口、图例或日志列对应。
add_block("simulink/Signal Routing/Demux",scope + "/Unpack", ... % 从标准库添加多路解包块“Unpack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Outputs","3","Position",[420 70 425 170]); % 继续设置解包后的输出通道数量或各组维度；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
outs=["speedReference_mps","longitudinalForceReference_N","travel_m"]; % 计算或保存子系统输出端口名称列表，顺序决定外部端口编号。
for k=1:3, addOut(scope,outs(k),k,65+55*(k-1)); end % 令k遍历“1:3”，逐项处理1:3；添加当前子系统的输出端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_line(scope,"xMeasured_m/1","Pack/1"); add_line(scope,"vxMeasured_mps/1","Pack/2"); % 把“xMeasured_m/1”连接到“Pack/1”，建立xMeasuredm1到打包1的信号通路；把“vxMeasured_mps/1”连接到“Pack/2”，建立vxMeasuredmps1到打包2的信号通路。
add_line(scope,"Pack/1","Distance_Based_Profile/1"); % 把“Pack/1”连接到“Distance_Based_Profile/1”，建立打包1到DistanceBasedProfile1的信号通路。
add_line(scope,"Distance_Based_Profile/1","Unpack/1"); % 把“Distance_Based_Profile/1”连接到“Unpack/1”，建立DistanceBasedProfile1到解包1的信号通路。
for k=1:3, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end % 令k遍历“1:3”，逐项处理1:3；把“Unpack/”连接到“/1”，建立解包到1的信号通路。
addNote(scope,"按目标停车距离生成恒减速度速度包线，并用速度误差修正纵向制动力。",[120 215 600 255]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建距离速度参考与纵向制动力生成子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildGuidance(scope) % 构建横偏、横向速度、偏航与偏航角速度反馈的纠偏子系统。
names=["y_m","vy_mps","psi_rad","yawRate_radps","controlMode"]; % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表。
for k=1:5, addIn(scope,names(k),k,35+55*(k-1)); end % 令k遍历“1:5”，逐项处理1:5；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
gains=["-P.lateralPositionGain_Npm","-P.lateralVelocityGain_Nspm", ... % 计算或保存横偏、横速、偏航和偏航角速度四个反馈项的带符号增益表达式；表达式在下一行继续。
    "P.yawAngleGain_NpRad","P.yawRateGain_NspRad"]; % 按当前数组或调用约定继续列出P.yawAngleGain_NpRad；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出P.yawRateGain_NspRad；保持此顺序可确保接口、图例或日志列对应。
gNames=["K_y","K_vy","K_psi","K_r"]; % 计算或保存四个侧向反馈增益块的名称列表，与状态和增益表达式顺序一致。
for k=1:4 % 令k遍历“1:4”，逐项处理1:4。
    add_block("simulink/Math Operations/Gain",scope+"/"+gNames(k), ... % 从标准库添加增益块“”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
        "Gain",gains(k),"Position",[120 25+60*k 245 55+60*k]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
    add_line(scope,names(k)+"/1",gNames(k)+"/1"); % 把“/1”连接到“/1”，建立1到1的信号通路。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
add_block("simulink/Math Operations/Add",scope+"/Sum_State_Feedback", ... % 从标准库添加加减块“Sum_State_Feedback”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","++++","Position",[300 115 330 215]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
for k=1:4, add_line(scope,gNames(k)+"/1","Sum_State_Feedback/"+k); end % 令k遍历“1:4”，逐项处理1:4；把“/1”连接到“Sum_State_Feedback/”，建立1到求和State反馈的信号通路。
add_block("simulink/Discontinuities/Saturation",scope+"/Limit_Lateral_Force", ... % 从标准库添加限幅块“Limit_Lateral_Force”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "UpperLimit","P.lateralForceMax_N","LowerLimit","-P.lateralForceMax_N", ... % 继续设置限幅块上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置限幅块下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[370 145 490 185]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Logic and Bit Operations/Compare To Constant", ... % 从标准库添加CompareTo常量块；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    scope+"/Enable_Only_Mode2","const","2","relop",">=", ... % 指定仅在模式编号≥2时输出使能的逻辑比较块，从而只在差动纠偏模式接通横向引导。
    "Position",[300 265 435 295]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Product",scope+"/Apply_Enable", ... % 从标准库添加乘法块“Apply_Enable”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Position",[535 150 565 200]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addOut(scope,"lateralForceReference_N",1,160); % 添加当前子系统的输出端口“lateralForceReference_N”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_line(scope,"Sum_State_Feedback/1","Limit_Lateral_Force/1"); % 把“Sum_State_Feedback/1”连接到“Limit_Lateral_Force/1”，建立求和State反馈1到限制横向力1的信号通路。
add_line(scope,"Limit_Lateral_Force/1","Apply_Enable/1"); % 把“Limit_Lateral_Force/1”连接到“Apply_Enable/1”，建立限制横向力1到施加Enable1的信号通路。
add_line(scope,"controlMode/1","Enable_Only_Mode2/1"); % 把“controlMode/1”连接到“Enable_Only_Mode2/1”，建立controlMode1到EnableOnlyMode21的信号通路。
add_line(scope,"Enable_Only_Mode2/1","Apply_Enable/2"); % 把“Enable_Only_Mode2/1”连接到“Apply_Enable/2”，建立EnableOnlyMode21到施加Enable2的信号通路。
add_line(scope,"Apply_Enable/1","lateralForceReference_N/1"); % 把“Apply_Enable/1”连接到“lateralForceReference_N/1”，建立施加Enable1到lateralForceReferenceN1的信号通路。
addNote(scope,"差动纠偏：横向位移/速度提供回中力；挂钩位于质心后方，因此偏航反馈符号需结合实物重新辨识。",[90 335 620 390]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建横偏、横向速度、偏航与偏航角速度反馈的纠偏子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildAllocator(scope) % 构建基于索方向的左右张力分配子系统。
names=["FxBrake_N","Fy_N","uLx","uLy","uRx","uRy","xHook_m","controlMode"]; % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表。
for k=1:8, addIn(scope,names(k),k,25+42*(k-1)); end % 令k遍历“1:8”，逐项处理1:8；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ... % 从标准库添加多路打包块“Pack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","8","Position",[115 35 120 340]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addInterpreted(scope,"Regularized_Force_Allocation", ... % 添加解释执行MATLAB函数的计算块“Regularized_Force_Allocation”，并继续指定函数表达式、向量输出维度和显示位置。
    "arrest_tension_allocator(u,P)","4",[180 135 390 205]); % 按当前数组或调用约定继续列出arrest_tension_allocator(u,P)；4；保持此顺序可确保接口、图例或日志列对应。
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ... % 从标准库添加多路解包块“Unpack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Outputs","4","Position",[450 85 455 260]); % 继续设置解包后的输出通道数量或各组维度；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
outs=["tensionRefLeft_N","tensionRefRight_N","engagementBlend","allocationError_N"]; % 计算或保存子系统输出端口名称列表，顺序决定外部端口编号。
for k=1:4, addOut(scope,outs(k),k,70+65*(k-1)); end % 令k遍历“1:4”，逐项处理1:4；添加当前子系统的输出端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
for k=1:8, add_line(scope,names(k)+"/1","Pack/"+k); end % 令k遍历“1:8”，逐项处理1:8；把“/1”连接到“Pack/”，建立1到打包的信号通路。
add_line(scope,"Pack/1","Regularized_Force_Allocation/1"); % 把“Pack/1”连接到“Regularized_Force_Allocation/1”，建立打包1到Regularized力Allocation1的信号通路。
add_line(scope,"Regularized_Force_Allocation/1","Unpack/1"); % 把“Regularized_Force_Allocation/1”连接到“Unpack/1”，建立Regularized力Allocation1到解包1的信号通路。
for k=1:4, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end % 令k遍历“1:4”，逐项处理1:4；把“Unpack/”连接到“/1”，建立解包到1的信号通路。
addNote(scope,"求解 [uL uR]*[TL;TR]=[-Fx;Fy]，加入小距离渐入、正则化、张力非负和额定上限。",[90 380 620 430]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建基于索方向的左右张力分配子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildTensionPI(scope,sideName) % 构建单侧张力前馈PI、电流限幅及反算抗饱和通路。
addIn(scope,"tensionReference_N",1,70); addIn(scope,"tensionMeasured_N",2,140); % 添加当前子系统的输入端口“tensionReference_N”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输入端口“tensionMeasured_N”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Math Operations/Add",scope+"/Tension_Error", ... % 从标准库添加加减块“Tension_Error”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+-","Position",[105 85 135 125]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Proportional", ... % 从标准库添加增益块“Proportional”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.tensionKp_ApN","Position",[180 45 300 75]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Integral_Gain", ... % 从标准库添加增益块“Integral_Gain”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.tensionKi_ApNs","Position",[180 105 300 135]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Torque_Feedforward", ... % 从标准库添加增益块“Torque_Feedforward”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.drumRadius_m/(P.brakeTorqueConstant_NmPerA*P.transmissionEfficiency)", ... % 继续设置增益块的乘法系数，用参数表达式保留可调性；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[180 165 330 195]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Integrator_Input", ... % 从标准库添加加减块“Integrator_Input”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","++","Position",[355 100 385 145]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Discrete/Discrete-Time Integrator",scope+"/Integrator", ... % 从标准库添加Discrete-Time积分器块“Integrator”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "gainval","1","SampleTime","P.controllerSampleTime_s", ... % 继续设置离散积分块内部增益；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置数字块的采样周期，单位s；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "LimitOutput","on","UpperSaturationLimit","P.tensionIntegratorMax_A", ... % 继续设置是否限制积分状态输出，避免速度反向或积分状态无限增长；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置积分输出上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "LowerSaturationLimit","P.tensionIntegratorMin_A", ... % 继续设置积分输出下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[430 95 500 145]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Unsaturated_Current", ... % 从标准库添加加减块“Unsaturated_Current”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+++","Position",[535 55 565 155]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Discontinuities/Saturation",scope+"/Current_Saturation", ... % 从标准库添加限幅块“Current_Saturation”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "UpperLimit","P.currentCommandMax_A","LowerLimit","P.currentCommandMin_A", ... % 继续设置限幅块上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置限幅块下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[600 85 720 125]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Saturation_Difference", ... % 从标准库添加加减块“Saturation_Difference”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+-","Position",[600 190 630 230]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Back_Calculation", ... % 从标准库添加增益块“Back_Calculation”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.tensionAntiWindupGain_pS","Position",[675 190 795 230]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Ports & Subsystems/Out1",scope+"/currentCommand_A", ... % 从标准库添加输出口块“currentCommand_A”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Port","1","Position",[875 95 905 115]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_line(scope,"tensionReference_N/1","Tension_Error/1"); % 把“tensionReference_N/1”连接到“Tension_Error/1”，建立tensionReferenceN1到张力误差1的信号通路。
add_line(scope,"tensionMeasured_N/1","Tension_Error/2"); % 把“tensionMeasured_N/1”连接到“Tension_Error/2”，建立tensionMeasuredN1到张力误差2的信号通路。
add_line(scope,"Tension_Error/1","Proportional/1"); % 把“Tension_Error/1”连接到“Proportional/1”，建立张力误差1到Proportional1的信号通路。
add_line(scope,"Tension_Error/1","Integral_Gain/1"); % 把“Tension_Error/1”连接到“Integral_Gain/1”，建立张力误差1到Integral增益1的信号通路。
add_line(scope,"tensionReference_N/1","Torque_Feedforward/1"); % 把“tensionReference_N/1”连接到“Torque_Feedforward/1”，建立tensionReferenceN1到转矩前馈1的信号通路。
add_line(scope,"Integral_Gain/1","Integrator_Input/1"); % 把“Integral_Gain/1”连接到“Integrator_Input/1”，建立Integral增益1到积分器Input1的信号通路。
add_line(scope,"Back_Calculation/1","Integrator_Input/2"); % 把“Back_Calculation/1”连接到“Integrator_Input/2”，建立BackCalculation1到积分器Input2的信号通路。
add_line(scope,"Integrator_Input/1","Integrator/1"); % 把“Integrator_Input/1”连接到“Integrator/1”，建立积分器Input1到积分器1的信号通路。
add_line(scope,"Proportional/1","Unsaturated_Current/1"); % 把“Proportional/1”连接到“Unsaturated_Current/1”，建立Proportional1到Unsaturated电流1的信号通路。
add_line(scope,"Integrator/1","Unsaturated_Current/2"); % 把“Integrator/1”连接到“Unsaturated_Current/2”，建立积分器1到Unsaturated电流2的信号通路。
add_line(scope,"Torque_Feedforward/1","Unsaturated_Current/3"); % 把“Torque_Feedforward/1”连接到“Unsaturated_Current/3”，建立转矩前馈1到Unsaturated电流3的信号通路。
add_line(scope,"Unsaturated_Current/1","Current_Saturation/1"); % 把“Unsaturated_Current/1”连接到“Current_Saturation/1”，建立Unsaturated电流1到电流限幅1的信号通路。
add_line(scope,"Current_Saturation/1","currentCommand_A/1"); % 把“Current_Saturation/1”连接到“currentCommand_A/1”，建立电流限幅1到currentCommandA1的信号通路。
add_line(scope,"Current_Saturation/1","Saturation_Difference/1"); % 把“Current_Saturation/1”连接到“Saturation_Difference/1”，建立电流限幅1到限幅Difference1的信号通路。
add_line(scope,"Unsaturated_Current/1","Saturation_Difference/2"); % 把“Unsaturated_Current/1”连接到“Saturation_Difference/2”，建立Unsaturated电流1到限幅Difference2的信号通路。
add_line(scope,"Saturation_Difference/1","Back_Calculation/1"); % 把“Saturation_Difference/1”连接到“Back_Calculation/1”，建立限幅Difference1到BackCalculation1的信号通路。
addNote(scope,sideName+"：张力误差PI + 转矩前馈 + 电流饱和 + 反算抗积分饱和。每个参数都在总参数文件中。",[90 270 760 325]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建单侧张力前馈PI、电流限幅及反算抗饱和通路的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildModeSelector(scope) % 构建恒流与闭环控制模式选择子系统。
names=["controlMode","currentLeftPI_A","currentRightPI_A"]; % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表。
for k=1:3, addIn(scope,names(k),k,60+65*(k-1)); end % 令k遍历“1:3”，逐项处理1:3；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ... % 从标准库添加多路打包块“Pack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","3","Position",[120 65 125 235]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addInterpreted(scope,"Select_Control_Mode","arrest_command_selector(u,P)", ... % 添加解释执行MATLAB函数的计算块“Select_Control_Mode”，并继续指定函数表达式、向量输出维度和显示位置。
    "2",[190 115 375 170]); % 按当前数组或调用约定继续列出2；保持此顺序可确保接口、图例或日志列对应。
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ... % 从标准库添加多路解包块“Unpack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Outputs","2","Position",[430 95 435 190]); % 继续设置解包后的输出通道数量或各组维度；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addOut(scope,"selectedCurrentLeft_A",1,105); addOut(scope,"selectedCurrentRight_A",2,175); % 添加当前子系统的输出端口“selectedCurrentLeft_A”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输出端口“selectedCurrentRight_A”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
for k=1:3, add_line(scope,names(k)+"/1","Pack/"+k); end % 令k遍历“1:3”，逐项处理1:3；把“/1”连接到“Pack/”，建立1到打包的信号通路。
add_line(scope,"Pack/1","Select_Control_Mode/1"); add_line(scope,"Select_Control_Mode/1","Unpack/1"); % 把“Pack/1”连接到“Select_Control_Mode/1”，建立打包1到Select控制模式1的信号通路；把“Select_Control_Mode/1”连接到“Unpack/1”，建立Select控制模式1到解包1的信号通路。
add_line(scope,"Unpack/1","selectedCurrentLeft_A/1"); add_line(scope,"Unpack/2","selectedCurrentRight_A/1"); % 把“Unpack/1”连接到“selectedCurrentLeft_A/1”，建立解包1到selectedCurrentLeftA1的信号通路；把“Unpack/2”连接到“selectedCurrentRight_A/1”，建立解包2到selectedCurrentRightA1的信号通路。
addNote(scope,"Mode 0 恒流基线；Mode 1 仅纵向张力闭环；Mode 2 在Mode 1上增加差动纠偏。",[100 285 600 330]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建恒流与闭环控制模式选择子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildSafety(scope) % 构建过张力、超速和过温软件保护子系统。
names=["currentLeft_A","currentRight_A","tensionLeft_N","tensionRight_N", ... % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表；表达式在下一行继续。
    "omegaLeft_radps","omegaRight_radps","tempLeft_degC","tempRight_degC"]; % 按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tempLeft_degC；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tempRight_degC；保持此顺序可确保接口、图例或日志列对应。
for k=1:8, addIn(scope,names(k),k,25+40*(k-1)); end % 令k遍历“1:8”，逐项处理1:8；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ... % 从标准库添加多路打包块“Pack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","8","Position",[120 35 125 330]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addInterpreted(scope,"Limit_and_Fault_Logic","arrest_safety_limiter(u,P)", ... % 添加解释执行MATLAB函数的计算块“Limit_and_Fault_Logic”，并继续指定函数表达式、向量输出维度和显示位置。
    "3",[190 130 385 195]); % 按当前数组或调用约定继续列出3；保持此顺序可确保接口、图例或日志列对应。
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ... % 从标准库添加多路解包块“Unpack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Outputs","3","Position",[445 100 450 245]); % 继续设置解包后的输出通道数量或各组维度；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
outs=["safeCurrentLeft_A","safeCurrentRight_A","faultCode"]; % 计算或保存子系统输出端口名称列表，顺序决定外部端口编号。
for k=1:3, addOut(scope,outs(k),k,90+65*(k-1)); end % 令k遍历“1:3”，逐项处理1:3；添加当前子系统的输出端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
for k=1:8, add_line(scope,names(k)+"/1","Pack/"+k); end % 令k遍历“1:8”，逐项处理1:8；把“/1”连接到“Pack/”，建立1到打包的信号通路。
add_line(scope,"Pack/1","Limit_and_Fault_Logic/1"); add_line(scope,"Limit_and_Fault_Logic/1","Unpack/1"); % 把“Pack/1”连接到“Limit_and_Fault_Logic/1”，建立打包1到限制andFaultLogic1的信号通路；把“Limit_and_Fault_Logic/1”连接到“Unpack/1”，建立限制andFaultLogic1到解包1的信号通路。
for k=1:3, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end % 令k遍历“1:3”，逐项处理1:3；把“Unpack/”连接到“/1”，建立解包到1的信号通路。
addNote(scope,"监视过张力、过速和过温。这里是MIL软件保护示例，不能替代实物独立硬件安全链。",[100 365 620 415]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建过张力、超速和过温软件保护子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildBrakeActuator(scope,sideName) % 构建电流变化率、一阶响应、转矩查表、功率与热模型。
addIn(scope,"currentCommand_A",1,75); addIn(scope,"drumSpeed_radps",2,165); % 添加当前子系统的输入端口“currentCommand_A”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输入端口“drumSpeed_radps”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Discontinuities/Rate Limiter",scope+"/Command_Slew_Limit", ... % 从标准库添加变化率Limiter块“Command_Slew_Limit”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "RisingSlewLimit","P.currentRiseRate_Aps","FallingSlewLimit","P.currentFallRate_Aps", ... % 继续设置命令允许的最大上升斜率；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置命令允许的下降斜率，采用负值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[100 55 220 95]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Transfer Fcn",scope+"/Current_Dynamics", ... % 从标准库添加TransferFcn块“Current_Dynamics”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Numerator","1","Denominator","[P.currentActuatorTimeConstant_s 1]", ... % 继续设置传递函数分子系数；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置传递函数分母系数；一阶时间常数在这里定义；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[260 55 390 95]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Discontinuities/Saturation",scope+"/Actual_Current_Limit", ... % 从标准库添加限幅块“Actual_Current_Limit”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "UpperLimit","P.controllerRatedCurrent_A","LowerLimit","0", ... % 继续设置限幅块上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置限幅块下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[430 55 545 95]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Abs",scope+"/Absolute_Speed", ... % 从标准库添加Abs块“Absolute_Speed”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Position",[105 150 150 180]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Lookup Tables/2-D Lookup Table",scope+"/Torque_Map_2D", ... % 从标准库添加2-DLookupTable块“Torque_Map_2D”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "BreakpointsForDimension1","P.currentBreakpoints_A", ... % 继续设置二维查表第一维电流断点；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "BreakpointsForDimension2","P.speedBreakpoints_radps", ... % 继续设置二维查表第二维转速断点；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Table","P.brakeTorqueTable_Nm", ... % 继续设置二维制动力矩查表数据；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "InterpMethod","Linear point-slope","ExtrapMethod","Clip", ... % 继续设置查表断点之间的插值算法；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置超出断点范围后的处理方式，Clip表示使用边界值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[270 125 420 205]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addInterpreted(scope,"Temperature_Derating", ... % 添加解释执行MATLAB函数的计算块“Temperature_Derating”，并继续指定函数表达式、向量输出维度和显示位置。
    "arrest_temperature_derate(u,P)","1",[270 270 435 310]); % 按当前数组或调用约定继续列出arrest_temperature_derate(u,P)；1；保持此顺序可确保接口、图例或日志列对应。
add_block("simulink/Math Operations/Product",scope+"/Apply_Derating", ... % 从标准库添加乘法块“Apply_Derating”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Position",[480 150 515 195]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Product",scope+"/Mechanical_Power", ... % 从标准库添加乘法块“Mechanical_Power”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Position",[555 180 590 225]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Sources/Constant",scope+"/Ambient_Temperature", ... % 从标准库添加常量块“Ambient_Temperature”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Value","P.ambientTemperature_degC","Position",[90 340 190 370]); % 继续设置常量块输出的数值或参数表达式；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Temperature_Rise", ... % 从标准库添加加减块“Temperature_Rise”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+-","Position",[260 340 290 380]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Cooling_Conductance", ... % 从标准库添加增益块“Cooling_Conductance”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","1/P.brakeThermalResistance_KpW","Position",[330 335 455 375]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Net_Heat_Flow", ... % 从标准库添加加减块“Net_Heat_Flow”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+-","Position",[500 290 530 335]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Thermal_Capacity", ... % 从标准库添加增益块“Inverse_Thermal_Capacity”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","1/P.brakeThermalCapacity_JpK","Position",[565 290 700 330]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/Brake_Temperature", ... % 从标准库添加积分器块“Brake_Temperature”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","P.brakeInitialTemperature_degC", ... % 继续设置积分状态的初始值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[735 285 770 335]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Current_to_0_5V", ... % 从标准库添加增益块“Current_to_0_5V”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.commandVoltageMax_V/P.controllerRatedCurrent_A", ... % 继续设置增益块的乘法系数，用参数表达式保留可调性；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[260 15 405 45]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
outs=["actualCurrent_A","brakeTorque_Nm","temperature_degC","power_W","commandVoltage_V"]; % 计算或保存子系统输出端口名称列表，顺序决定外部端口编号。
for k=1:5, addOut(scope,outs(k),k,35+65*(k-1)); end % 令k遍历“1:5”，逐项处理1:5；添加当前子系统的输出端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_line(scope,"currentCommand_A/1","Command_Slew_Limit/1"); % 把“currentCommand_A/1”连接到“Command_Slew_Limit/1”，建立currentCommandA1到命令Slew限制1的信号通路。
add_line(scope,"Command_Slew_Limit/1","Current_Dynamics/1"); % 把“Command_Slew_Limit/1”连接到“Current_Dynamics/1”，建立命令Slew限制1到电流Dynamics1的信号通路。
add_line(scope,"Command_Slew_Limit/1","Current_to_0_5V/1"); % 把“Command_Slew_Limit/1”连接到“Current_to_0_5V/1”，建立命令Slew限制1到电流to05V1的信号通路。
add_line(scope,"Current_Dynamics/1","Actual_Current_Limit/1"); % 把“Current_Dynamics/1”连接到“Actual_Current_Limit/1”，建立电流Dynamics1到实际电流限制1的信号通路。
add_line(scope,"Actual_Current_Limit/1","Torque_Map_2D/1"); % 把“Actual_Current_Limit/1”连接到“Torque_Map_2D/1”，建立实际电流限制1到转矩Map2D1的信号通路。
add_line(scope,"drumSpeed_radps/1","Absolute_Speed/1"); % 把“drumSpeed_radps/1”连接到“Absolute_Speed/1”，建立drumSpeedradps1到Absolute速度1的信号通路。
add_line(scope,"Absolute_Speed/1","Torque_Map_2D/2"); % 把“Absolute_Speed/1”连接到“Torque_Map_2D/2”，建立Absolute速度1到转矩Map2D2的信号通路。
add_line(scope,"Torque_Map_2D/1","Apply_Derating/1"); % 把“Torque_Map_2D/1”连接到“Apply_Derating/1”，建立转矩Map2D1到施加Derating1的信号通路。
add_line(scope,"Brake_Temperature/1","Temperature_Derating/1"); % 把“Brake_Temperature/1”连接到“Temperature_Derating/1”，建立制动器温度1到温度Derating1的信号通路。
add_line(scope,"Temperature_Derating/1","Apply_Derating/2"); % 把“Temperature_Derating/1”连接到“Apply_Derating/2”，建立温度Derating1到施加Derating2的信号通路。
add_line(scope,"Apply_Derating/1","Mechanical_Power/1"); % 把“Apply_Derating/1”连接到“Mechanical_Power/1”，建立施加Derating1到Mechanical功率1的信号通路。
add_line(scope,"Absolute_Speed/1","Mechanical_Power/2"); % 把“Absolute_Speed/1”连接到“Mechanical_Power/2”，建立Absolute速度1到Mechanical功率2的信号通路。
add_line(scope,"Brake_Temperature/1","Temperature_Rise/1"); % 把“Brake_Temperature/1”连接到“Temperature_Rise/1”，建立制动器温度1到温度上升1的信号通路。
add_line(scope,"Ambient_Temperature/1","Temperature_Rise/2"); % 把“Ambient_Temperature/1”连接到“Temperature_Rise/2”，建立环境温度1到温度上升2的信号通路。
add_line(scope,"Temperature_Rise/1","Cooling_Conductance/1"); % 把“Temperature_Rise/1”连接到“Cooling_Conductance/1”，建立温度上升1到散热Conductance1的信号通路。
add_line(scope,"Mechanical_Power/1","Net_Heat_Flow/1"); % 把“Mechanical_Power/1”连接到“Net_Heat_Flow/1”，建立Mechanical功率1到净值HeatFlow1的信号通路。
add_line(scope,"Cooling_Conductance/1","Net_Heat_Flow/2"); % 把“Cooling_Conductance/1”连接到“Net_Heat_Flow/2”，建立散热Conductance1到净值HeatFlow2的信号通路。
add_line(scope,"Net_Heat_Flow/1","Inverse_Thermal_Capacity/1"); % 把“Net_Heat_Flow/1”连接到“Inverse_Thermal_Capacity/1”，建立净值HeatFlow1到倒数热Capacity1的信号通路。
add_line(scope,"Inverse_Thermal_Capacity/1","Brake_Temperature/1"); % 把“Inverse_Thermal_Capacity/1”连接到“Brake_Temperature/1”，建立倒数热Capacity1到制动器温度1的信号通路。
add_line(scope,"Actual_Current_Limit/1","actualCurrent_A/1"); % 把“Actual_Current_Limit/1”连接到“actualCurrent_A/1”，建立实际电流限制1到actualCurrentA1的信号通路。
add_line(scope,"Apply_Derating/1","brakeTorque_Nm/1"); % 把“Apply_Derating/1”连接到“brakeTorque_Nm/1”，建立施加Derating1到brakeTorqueNm1的信号通路。
add_line(scope,"Brake_Temperature/1","temperature_degC/1"); % 把“Brake_Temperature/1”连接到“temperature_degC/1”，建立制动器温度1到temperaturedegC1的信号通路。
add_line(scope,"Mechanical_Power/1","power_W/1"); % 把“Mechanical_Power/1”连接到“power_W/1”，建立Mechanical功率1到powerW1的信号通路。
add_line(scope,"Current_to_0_5V/1","commandVoltage_V/1"); % 把“Current_to_0_5V/1”连接到“commandVoltage_V/1”，建立电流to05V1到commandVoltageV1的信号通路。
addNote(scope,sideName+"：0–5 V给定等效为电流指令，经过斜率限制和一阶动态，再查二维转矩表并计算功率、温升和热降额。",[85 430 770 490]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建电流变化率、一阶响应、转矩查表、功率与热模型的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildCableDrum(scope,restLengthExpression,sideName) % 构建只受拉弹性索、阻尼、卷筒转动与放索长度子系统。
addIn(scope,"geometricLength_m",1,65); addIn(scope,"lengthRate_mps",2,130); addIn(scope,"brakeTorque_Nm",3,195); % 添加当前子系统的输入端口“geometricLength_m”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输入端口“lengthRate_mps”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输入端口“brakeTorque_Nm”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Sources/Constant",scope+"/Initial_Rest_Length", ... % 从标准库添加常量块“Initial_Rest_Length”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Value",restLengthExpression,"Position",[100 245 220 275]); % 继续设置常量块输出的数值或参数表达式；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Cable_Extension", ... % 从标准库添加加减块“Cable_Extension”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+--","Position",[270 65 300 135]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Elastic_Force", ... % 从标准库添加增益块“Elastic_Force”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.cableStiffness_Npm","Position",[340 55 455 85]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Drum_Surface_Speed", ... % 从标准库添加增益块“Drum_Surface_Speed”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.drumRadius_m","Position",[190 155 310 185]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Extension_Rate", ... % 从标准库添加加减块“Extension_Rate”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+-","Position",[340 120 370 165]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Damping_Force", ... % 从标准库添加增益块“Damping_Force”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.cableDamping_Nspm","Position",[410 120 525 150]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Raw_Tension", ... % 从标准库添加加减块“Raw_Tension”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","++","Position",[555 75 585 130]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Discontinuities/Saturation",scope+"/Tension_Only_Cable", ... % 从标准库添加限幅块“Tension_Only_Cable”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "UpperLimit","P.cableTensionNumericalMax_N","LowerLimit","0", ... % 继续设置限幅块上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置限幅块下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[620 85 755 125]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Tension_to_Drum_Torque", ... % 从标准库添加增益块“Tension_to_Drum_Torque”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.drumRadius_m","Position",[610 175 755 205]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Viscous_Drum_Torque", ... % 从标准库添加增益块“Viscous_Drum_Torque”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.drumViscous_NmspRad","Position",[340 205 480 235]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Net_Drum_Torque", ... % 从标准库添加加减块“Net_Drum_Torque”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+--","Position",[790 175 820 240]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Drum_Inertia", ... % 从标准库添加增益块“Inverse_Drum_Inertia”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","1/P.drumInertia_kgm2","Position",[855 185 985 215]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/Drum_Speed", ... % 从标准库添加积分器块“Drum_Speed”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","0","LimitOutput","on", ... % 继续设置积分状态的初始值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置是否限制积分状态输出，避免速度反向或积分状态无限增长；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "LowerSaturationLimit","0","UpperSaturationLimit","inf", ... % 继续设置积分输出下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置积分输出上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[1025 180 1060 220]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Payout_Rate", ... % 从标准库添加增益块“Payout_Rate”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.drumRadius_m","Position",[1095 245 1210 275]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/Cable_Payout", ... % 从标准库添加积分器块“Cable_Payout”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","0","LimitOutput","on", ... % 继续设置积分状态的初始值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置是否限制积分状态输出，避免速度反向或积分状态无限增长；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "LowerSaturationLimit","0","UpperSaturationLimit","inf", ... % 继续设置积分输出下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置积分输出上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[1240 240 1275 280]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
% Local output blocks are moved farther right for this wide subsystem.
add_block("simulink/Ports & Subsystems/Out1",scope+"/tension_N", ... % 从标准库添加输出口块“tension_N”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Port","1","Position",[1330 75 1360 95]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Ports & Subsystems/Out1",scope+"/drumSpeed_radps", ... % 从标准库添加输出口块“drumSpeed_radps”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Port","2","Position",[1330 180 1360 200]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Ports & Subsystems/Out1",scope+"/payout_m", ... % 从标准库添加输出口块“payout_m”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Port","3","Position",[1330 245 1360 265]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Ports & Subsystems/Out1",scope+"/extension_m", ... % 从标准库添加输出口块“extension_m”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Port","4","Position",[1330 115 1360 135]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_line(scope,"geometricLength_m/1","Cable_Extension/1"); % 把“geometricLength_m/1”连接到“Cable_Extension/1”，建立geometricLengthm1到拦阻索伸长1的信号通路。
add_line(scope,"Initial_Rest_Length/1","Cable_Extension/2"); % 把“Initial_Rest_Length/1”连接到“Cable_Extension/2”，建立初始RestLength1到拦阻索伸长2的信号通路。
add_line(scope,"Cable_Payout/1","Cable_Extension/3"); % 把“Cable_Payout/1”连接到“Cable_Extension/3”，建立拦阻索放索1到拦阻索伸长3的信号通路。
add_line(scope,"Cable_Extension/1","Elastic_Force/1"); % 把“Cable_Extension/1”连接到“Elastic_Force/1”，建立拦阻索伸长1到弹性力1的信号通路。
add_line(scope,"lengthRate_mps/1","Extension_Rate/1"); % 把“lengthRate_mps/1”连接到“Extension_Rate/1”，建立lengthRatemps1到伸长变化率1的信号通路。
add_line(scope,"Drum_Speed/1","Drum_Surface_Speed/1"); % 把“Drum_Speed/1”连接到“Drum_Surface_Speed/1”，建立卷筒速度1到卷筒Surface速度1的信号通路。
add_line(scope,"Drum_Surface_Speed/1","Extension_Rate/2"); % 把“Drum_Surface_Speed/1”连接到“Extension_Rate/2”，建立卷筒Surface速度1到伸长变化率2的信号通路。
add_line(scope,"Extension_Rate/1","Damping_Force/1"); % 把“Extension_Rate/1”连接到“Damping_Force/1”，建立伸长变化率1到阻尼力1的信号通路。
add_line(scope,"Elastic_Force/1","Raw_Tension/1"); % 把“Elastic_Force/1”连接到“Raw_Tension/1”，建立弹性力1到未限幅张力1的信号通路。
add_line(scope,"Damping_Force/1","Raw_Tension/2"); % 把“Damping_Force/1”连接到“Raw_Tension/2”，建立阻尼力1到未限幅张力2的信号通路。
add_line(scope,"Raw_Tension/1","Tension_Only_Cable/1"); % 把“Raw_Tension/1”连接到“Tension_Only_Cable/1”，建立未限幅张力1到张力Only拦阻索1的信号通路。
add_line(scope,"Tension_Only_Cable/1","Tension_to_Drum_Torque/1"); % 把“Tension_Only_Cable/1”连接到“Tension_to_Drum_Torque/1”，建立张力Only拦阻索1到张力to卷筒转矩1的信号通路。
add_line(scope,"Tension_Only_Cable/1","tension_N/1"); % 把“Tension_Only_Cable/1”连接到“tension_N/1”，建立张力Only拦阻索1到tensionN1的信号通路。
add_line(scope,"Cable_Extension/1","extension_m/1"); % 将几何索长减初始索长与放索量得到的实际伸长量m接到extension_m输出；避免将单位N的张力误作单位m的伸长量。
add_line(scope,"Drum_Speed/1","Viscous_Drum_Torque/1"); % 把“Drum_Speed/1”连接到“Viscous_Drum_Torque/1”，建立卷筒速度1到黏性卷筒转矩1的信号通路。
add_line(scope,"Tension_to_Drum_Torque/1","Net_Drum_Torque/1"); % 把“Tension_to_Drum_Torque/1”连接到“Net_Drum_Torque/1”，建立张力to卷筒转矩1到净值卷筒转矩1的信号通路。
add_line(scope,"brakeTorque_Nm/1","Net_Drum_Torque/2"); % 把“brakeTorque_Nm/1”连接到“Net_Drum_Torque/2”，建立brakeTorqueNm1到净值卷筒转矩2的信号通路。
add_line(scope,"Viscous_Drum_Torque/1","Net_Drum_Torque/3"); % 把“Viscous_Drum_Torque/1”连接到“Net_Drum_Torque/3”，建立黏性卷筒转矩1到净值卷筒转矩3的信号通路。
add_line(scope,"Net_Drum_Torque/1","Inverse_Drum_Inertia/1"); % 把“Net_Drum_Torque/1”连接到“Inverse_Drum_Inertia/1”，建立净值卷筒转矩1到倒数卷筒惯量1的信号通路。
add_line(scope,"Inverse_Drum_Inertia/1","Drum_Speed/1"); % 把“Inverse_Drum_Inertia/1”连接到“Drum_Speed/1”，建立倒数卷筒惯量1到卷筒速度1的信号通路。
add_line(scope,"Drum_Speed/1","Payout_Rate/1"); % 把“Drum_Speed/1”连接到“Payout_Rate/1”，建立卷筒速度1到放索变化率1的信号通路。
add_line(scope,"Payout_Rate/1","Cable_Payout/1"); % 把“Payout_Rate/1”连接到“Cable_Payout/1”，建立放索变化率1到拦阻索放索1的信号通路。
add_line(scope,"Drum_Speed/1","drumSpeed_radps/1"); % 把“Drum_Speed/1”连接到“drumSpeed_radps/1”，建立卷筒速度1到drumSpeedradps1的信号通路。
add_line(scope,"Cable_Payout/1","payout_m/1"); % 把“Cable_Payout/1”连接到“payout_m/1”，建立拦阻索放索1到payoutm1的信号通路。
addNote(scope,sideName+"：索只能受拉；张力由弹性伸长和相对速度产生。张力驱动卷筒放索，磁滞制动力矩反向阻碍放索。",[90 330 1100 390]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建只受拉弹性索、阻尼、卷筒转动与放索长度子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildForceResolution(scope) % 构建索张力投影与尾钩偏航力矩计算子系统。
names=["tensionLeft_N","tensionRight_N","uLx","uLy","uRx","uRy","psi_rad"]; % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表。
for k=1:7, addIn(scope,names(k),k,25+45*(k-1)); end % 令k遍历“1:7”，逐项处理1:7；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ... % 从标准库添加多路打包块“Pack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","7","Position",[115 30 120 320]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
addInterpreted(scope,"Resolve_Forces_and_Hook_Moment", ... % 添加解释执行MATLAB函数的计算块“Resolve_Forces_and_Hook_Moment”，并继续指定函数表达式、向量输出维度和显示位置。
    "arrest_force_resolution(u,P)","4",[180 120 410 190]); % 按当前数组或调用约定继续列出arrest_force_resolution(u,P)；4；保持此顺序可确保接口、图例或日志列对应。
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ... % 从标准库添加多路解包块“Unpack”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Outputs","4","Position",[465 75 470 255]); % 继续设置解包后的输出通道数量或各组维度；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
outs=["forceX_N","forceY_N","yawMoment_Nm","forceMagnitude_N"]; % 计算或保存子系统输出端口名称列表，顺序决定外部端口编号。
for k=1:4, addOut(scope,outs(k),k,65+60*(k-1)); end % 令k遍历“1:4”，逐项处理1:4；添加当前子系统的输出端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
for k=1:7, add_line(scope,names(k)+"/1","Pack/"+k); end % 令k遍历“1:7”，逐项处理1:7；把“/1”连接到“Pack/”，建立1到打包的信号通路。
add_line(scope,"Pack/1","Resolve_Forces_and_Hook_Moment/1"); % 把“Pack/1”连接到“Resolve_Forces_and_Hook_Moment/1”，建立打包1到ResolveForcesandHookMoment1的信号通路。
add_line(scope,"Resolve_Forces_and_Hook_Moment/1","Unpack/1"); % 把“Resolve_Forces_and_Hook_Moment/1”连接到“Unpack/1”，建立ResolveForcesandHookMoment1到解包1的信号通路。
for k=1:4, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end % 令k遍历“1:4”，逐项处理1:4；把“Unpack/”连接到“/1”，建立解包到1的信号通路。
addNote(scope,"把左右索张力沿实时方向投影为Fx、Fy，并用挂钩相对质心的力臂计算偏航力矩。",[100 350 620 400]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建索张力投影与尾钩偏航力矩计算子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildPlant(scope) % 构建无人机纵向、横向及偏航三自由度运动积分通路。
addIn(scope,"cableForceX_N",1,70); addIn(scope,"cableForceY_N",2,170); addIn(scope,"yawMoment_Nm",3,270); % 添加当前子系统的输入端口“cableForceX_N”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输入端口“cableForceY_N”，同时固定端口编号和纵向显示位置；编号与根层接线一致；添加当前子系统的输入端口“yawMoment_Nm”，同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Sources/Constant",scope+"/Rolling_Force", ... % 从标准库添加常量块“Rolling_Force”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Value","-P.rollingResistanceCoeff*P.mass_kg*P.gravity_mps2", ... % 继续设置常量块输出的数值或参数表达式；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[110 25 235 55]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Logic and Bit Operations/Compare To Constant",scope+"/Aircraft_Moving", ... % 从标准库添加CompareTo常量块“Aircraft_Moving”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "const","P.stopSpeedThreshold_mps","relop",">", ... % 继续设置逻辑比较块的阈值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置逻辑比较关系，用于判断运动状态或控制模式；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[305 25 440 55]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Product",scope+"/Apply_Rolling_Only_While_Moving", ... % 从标准库添加乘法块“Apply_Rolling_Only_While_Moving”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Position",[480 30 515 70]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Longitudinal_Drag", ... % 从标准库添加增益块“Longitudinal_Drag”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.longitudinalViscous_Nspm","Position",[305 85 445 115]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Sum_Longitudinal_Forces", ... % 从标准库添加加减块“Sum_Longitudinal_Forces”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","++-","Position",[555 65 585 130]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Mass_X", ... % 从标准库添加增益块“Inverse_Mass_X”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","1/P.mass_kg","Position",[620 85 720 115]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/vx", ... % 从标准库添加积分器块“vx”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","P.initialSpeed_mps","LimitOutput","on", ... % 继续设置积分状态的初始值；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置是否限制积分状态输出，避免速度反向或积分状态无限增长；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "LowerSaturationLimit","0","UpperSaturationLimit","inf", ... % 继续设置积分输出下界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置积分输出上界；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "Position",[760 80 795 120]); % 继续设置块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/x", ... % 从标准库添加积分器块“x”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","P.initialCGX_m","Position",[835 80 870 120]); % 继续设置积分状态的初始值；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Lateral_Damping", ... % 从标准库添加增益块“Lateral_Damping”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.lateralDamping_Nspm","Position",[305 175 440 205]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Sum_Lateral_Forces", ... % 从标准库添加加减块“Sum_Lateral_Forces”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+-","Position",[555 165 585 215]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Mass_Y", ... % 从标准库添加增益块“Inverse_Mass_Y”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","1/P.mass_kg","Position",[620 175 720 205]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/vy", ... % 从标准库添加积分器块“vy”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","P.initialLateralSpeed_mps","Position",[760 170 795 210]); % 继续设置积分状态的初始值；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/y", ... % 从标准库添加积分器块“y”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","P.initialLateralPosition_m","Position",[835 170 870 210]); % 继续设置积分状态的初始值；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Yaw_Damping", ... % 从标准库添加增益块“Yaw_Damping”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","P.yawDamping_NmspRad","Position",[305 265 440 295]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Add",scope+"/Sum_Yaw_Moments", ... % 从标准库添加加减块“Sum_Yaw_Moments”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs","+-","Position",[555 260 585 310]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Yaw_Inertia", ... % 从标准库添加增益块“Inverse_Yaw_Inertia”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Gain","1/P.yawInertia_kgm2","Position",[620 270 720 300]); % 继续设置增益块的乘法系数，用参数表达式保留可调性；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/yawRate", ... % 从标准库添加积分器块“yawRate”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","P.initialYawRate_radps","Position",[760 260 795 300]); % 继续设置积分状态的初始值；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Continuous/Integrator",scope+"/psi", ... % 从标准库添加积分器块“psi”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "InitialCondition","P.initialYaw_rad","Position",[835 260 870 300]); % 继续设置积分状态的初始值；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
outs=["x_m","y_m","vx_mps","vy_mps","psi_rad","yawRate_radps","ax_mps2","ay_mps2","yawAccel_radps2"]; % 计算或保存子系统输出端口名称列表，顺序决定外部端口编号。
for k=1:9 % 令k遍历“1:9”，逐项处理1:9。
    add_block("simulink/Ports & Subsystems/Out1",scope+"/"+outs(k), ... % 从标准库添加输出口块“”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
        "Port",num2str(k),"Position",[990 25+42*(k-1) 1020 45+42*(k-1)]); % 继续设置子系统接口端口编号，决定外部连线的输入输出顺序；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
add_line(scope,"Rolling_Force/1","Apply_Rolling_Only_While_Moving/1"); % 把“Rolling_Force/1”连接到“Apply_Rolling_Only_While_Moving/1”，建立滚阻力1到施加滚阻OnlyWhile运动判据1的信号通路。
add_line(scope,"vx/1","Aircraft_Moving/1"); % 把“vx/1”连接到“Aircraft_Moving/1”，建立vx1到飞机运动判据1的信号通路。
add_line(scope,"Aircraft_Moving/1","Apply_Rolling_Only_While_Moving/2"); % 把“Aircraft_Moving/1”连接到“Apply_Rolling_Only_While_Moving/2”，建立飞机运动判据1到施加滚阻OnlyWhile运动判据2的信号通路。
add_line(scope,"vx/1","Longitudinal_Drag/1"); % 把“vx/1”连接到“Longitudinal_Drag/1”，建立vx1到纵向Drag1的信号通路。
add_line(scope,"cableForceX_N/1","Sum_Longitudinal_Forces/1"); % 把“cableForceX_N/1”连接到“Sum_Longitudinal_Forces/1”，建立cableForceXN1到求和纵向Forces1的信号通路。
add_line(scope,"Apply_Rolling_Only_While_Moving/1","Sum_Longitudinal_Forces/2"); % 把“Apply_Rolling_Only_While_Moving/1”连接到“Sum_Longitudinal_Forces/2”，建立施加滚阻OnlyWhile运动判据1到求和纵向Forces2的信号通路。
add_line(scope,"Longitudinal_Drag/1","Sum_Longitudinal_Forces/3"); % 把“Longitudinal_Drag/1”连接到“Sum_Longitudinal_Forces/3”，建立纵向Drag1到求和纵向Forces3的信号通路。
add_line(scope,"Sum_Longitudinal_Forces/1","Inverse_Mass_X/1"); % 把“Sum_Longitudinal_Forces/1”连接到“Inverse_Mass_X/1”，建立求和纵向Forces1到倒数质量X1的信号通路。
add_line(scope,"Inverse_Mass_X/1","vx/1"); add_line(scope,"vx/1","x/1"); % 把“Inverse_Mass_X/1”连接到“vx/1”，建立倒数质量X1到vx1的信号通路；把“vx/1”连接到“x/1”，建立vx1到x1的信号通路。
add_line(scope,"vy/1","Lateral_Damping/1"); % 把“vy/1”连接到“Lateral_Damping/1”，建立vy1到横向阻尼1的信号通路。
add_line(scope,"cableForceY_N/1","Sum_Lateral_Forces/1"); % 把“cableForceY_N/1”连接到“Sum_Lateral_Forces/1”，建立cableForceYN1到求和横向Forces1的信号通路。
add_line(scope,"Lateral_Damping/1","Sum_Lateral_Forces/2"); % 把“Lateral_Damping/1”连接到“Sum_Lateral_Forces/2”，建立横向阻尼1到求和横向Forces2的信号通路。
add_line(scope,"Sum_Lateral_Forces/1","Inverse_Mass_Y/1"); % 把“Sum_Lateral_Forces/1”连接到“Inverse_Mass_Y/1”，建立求和横向Forces1到倒数质量Y1的信号通路。
add_line(scope,"Inverse_Mass_Y/1","vy/1"); add_line(scope,"vy/1","y/1"); % 把“Inverse_Mass_Y/1”连接到“vy/1”，建立倒数质量Y1到vy1的信号通路；把“vy/1”连接到“y/1”，建立vy1到y1的信号通路。
add_line(scope,"yawRate/1","Yaw_Damping/1"); % 把“yawRate/1”连接到“Yaw_Damping/1”，建立yawRate1到偏航阻尼1的信号通路。
add_line(scope,"yawMoment_Nm/1","Sum_Yaw_Moments/1"); % 把“yawMoment_Nm/1”连接到“Sum_Yaw_Moments/1”，建立yawMomentNm1到求和偏航Moments1的信号通路。
add_line(scope,"Yaw_Damping/1","Sum_Yaw_Moments/2"); % 把“Yaw_Damping/1”连接到“Sum_Yaw_Moments/2”，建立偏航阻尼1到求和偏航Moments2的信号通路。
add_line(scope,"Sum_Yaw_Moments/1","Inverse_Yaw_Inertia/1"); % 把“Sum_Yaw_Moments/1”连接到“Inverse_Yaw_Inertia/1”，建立求和偏航Moments1到倒数偏航惯量1的信号通路。
add_line(scope,"Inverse_Yaw_Inertia/1","yawRate/1"); add_line(scope,"yawRate/1","psi/1"); % 把“Inverse_Yaw_Inertia/1”连接到“yawRate/1”，建立倒数偏航惯量1到yawRate1的信号通路；把“yawRate/1”连接到“psi/1”，建立yawRate1到psi1的信号通路。
stateBlocks=["x","y","vx","vy","psi","yawRate","Inverse_Mass_X","Inverse_Mass_Y","Inverse_Yaw_Inertia"]; % 计算或保存九路状态和加速度输出所接的源块名列表，顺序对应子系统输出口。
for k=1:9, add_line(scope,stateBlocks(k)+"/1",outs(k)+"/1"); end % 令k遍历“1:9”，逐项处理1:9；把“/1”连接到“/1”，建立1到1的信号通路。
addNote(scope,"平面3自由度：纵向、横向、偏航。保留滚阻、侧向阻尼和偏航阻尼；气动当前置零，后续可在三个力/力矩求和点加入。",[95 430 900 485]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前构建无人机纵向、横向及偏航三自由度运动积分通路的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function buildLogging(scope) % 按统一28路顺序构建工作区日志打包子系统。
names=["travel_m","vx_mps","vRef_mps","ax_mps2","y_m","vy_mps", ... % 计算或保存有固定顺序的信号名、检查名或待处理模块名列表；表达式在下一行继续。
    "psi_rad","yawRate_radps","tensionLeft_N","tensionRight_N", ... % 按当前数组或调用约定继续列出psi_rad；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出yawRate_radps；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存对应索张力时序，单位N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存对应索张力时序，单位N；保持此顺序可确保接口、图例或日志列对应。
    "tensionRefLeft_N","tensionRefRight_N","currentLeft_A","currentRight_A", ... % 按当前数组或调用约定继续列出tensionRefLeft_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tensionRefRight_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出对应侧实际或恒流模型电流时序，单位A；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出对应侧实际或恒流模型电流时序，单位A；保持此顺序可确保接口、图例或日志列对应。
    "omegaLeft_radps","omegaRight_radps","tempLeft_degC","tempRight_degC", ... % 按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出保存实际或参考卷筒角速度时序，单位rad/s；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tempLeft_degC；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出tempRight_degC；保持此顺序可确保接口、图例或日志列对应。
    "forceX_N","forceY_N","forceYRef_N","faultCode","engagementBlend", ... % 按当前数组或调用约定继续列出forceX_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出forceY_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出forceYRef_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出faultCode；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出engagementBlend；保持此顺序可确保接口、图例或日志列对应。
    "allocationError_N","voltageLeft_V","voltageRight_V","payoutLeft_m","payoutRight_m"]; % 按当前数组或调用约定继续列出allocationError_N；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出voltageLeft_V；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出voltageRight_V；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出payoutLeft_m；保持此顺序可确保接口、图例或日志列对应；按当前数组或调用约定继续列出payoutRight_m；保持此顺序可确保接口、图例或日志列对应。
for k=1:numel(names), addIn(scope,names(k),k,15+28*(k-1)); end % 令k遍历“1:numel(names)”，按已固定的名称顺序构建接口或提取信号，保持端口和日志编号一致；添加当前子系统的输入端口（名称由当前循环决定），同时固定端口编号和纵向显示位置；编号与根层接线一致。
add_block("simulink/Signal Routing/Mux",scope+"/Pack_All_Channels", ... % 从标准库添加多路打包块“Pack_All_Channels”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "Inputs",num2str(numel(names)),"Position",[150 20 155 800]); % 继续设置输入个数、加减符号或乘法规则，决定此块各输入如何组合；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
add_block("simulink/Sinks/To Workspace",scope+"/sim_data", ... % 从标准库添加ToWorkspace块“sim_data”；后续参数行定义其计算系数、端口与显示位置，添加本身不等于完成仿真。
    "VariableName","sim_data","SaveFormat","Structure With Time", ... % 继续设置工作区日志变量名称，供运行脚本按名提取；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句；继续设置日志保存格式，决定读取时使用Time/Data还是Structure With Time；与上一行调用共同组成完整块或模型配置；补齐前述模块创建或参数调用的路径、表达式及位置选项；本行与前面的续行共同构成一条完整MATLAB语句。
    "MaxDataPoints","inf","Position",[240 365 370 405]); % 继续设置日志允许保存的最大样本数，inf表示不截断；块在模型图中的矩形坐标[left,top,right,bottom]，只影响显示布局；与上一行调用共同组成完整块或模型配置。
for k=1:numel(names), add_line(scope,names(k)+"/1","Pack_All_Channels/"+k); end % 令k遍历“1:numel(names)”，按已固定的名称顺序构建接口或提取信号，保持端口和日志编号一致；把“/1”连接到“Pack_All_Channels/”，建立1到打包AllChannels的信号通路。
add_line(scope,"Pack_All_Channels/1","sim_data/1"); % 把“Pack_All_Channels/1”连接到“sim_data/1”，建立打包AllChannels1到simdata1的信号通路。
addNote(scope,"sim_data列顺序与左侧端口自上而下一致；run_detailed_arresting_comparison.m 已封装读取和绘图。",[210 445 620 505]); % 在模型相应层级插入这段物理或操作说明；文字只帮助阅读，不进入动力学和控制运算。
end % 结束当前按统一28路顺序构建工作区日志打包子系统的语句块；返回上一层流程，不额外产生控制信号或数值状态。
