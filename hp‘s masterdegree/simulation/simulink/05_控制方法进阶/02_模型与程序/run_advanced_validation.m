function run_advanced_validation() % 保留名义控制设计，验证镜像、参数变化、持续扰动、限流和步长细化。
folder=fileparts(mfilename('fullpath'));addpath(folder); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
validation=fullfile(folder,'..','04_验证与限制'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为04验证材料目录。
validate_advanced_controls(); % 执行采样对齐、输出边界、斜率、积分及失败回退等19项算法数值检查。
files=dir(fullfile(folder,'*.m')); % 查询匹配路径的文件清单，供代码检查或模型文件遍历使用；返回值保存在files。
for k=1:numel(files) % 令k遍历“1:numel(files)”，对匹配的每个MATLAB文件执行检查或数据读取。
 issues=checkcode(fullfile(folder,files(k).name),'-id'); % 计算或保存当前MATLAB文件解析或代码质量检查器返回的问题列表。
 assert(~any(strcmp({issues.id},'PARSE')),'MATLAB parse error'); % 若MATLAB代码检查器报告解析错误就立即停止；风格建议不在此行当作语法失败。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
P0=advanced_params(); C0=advanced_control_config(P0); % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为验证前保存的名义物理参数快照；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为名义控制设计快照，变化工况中不重新整定。
nominal=load(fullfile(folder,'..','03_对比结果','六方法完整结果.mat'),'metrics'); % 读取已有MAT文件中的参数、指标或原始时序；不在此行重新执行仿真；结果保存为从已有MAT加载的名义工况指标快照。
rows=cell(0,1); saved=cell(0,1); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为各变化工况的指标结构列表；按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为与各指标一一对应的完整时序集合。
for scenario=1:4 % 令scenario遍历“1:4”，遍历镜像、参数变化、横向扰动或限流等验证工况。
 P=P0; C=C0; % 计算或保存当前模型物理、控制和统计参数结构P；计算或保存保持名义权重及增益、仅切换方法的控制配置。
 if scenario==1 % 判断“scenario==1”；只有条件成立才执行随后的这一分支，用于保留名义控制设计，验证镜像、参数变化、持续扰动、限流和步长细化。
  name="镜像偏心"; P.initialLateralPosition_m=-P.initialLateralPosition_m;P.initialYaw_rad=-P.initialYaw_rad; % 计算或保存当前变化工况名称；设置或记录初始横向偏差，单位m；向左为正，用于偏心拦阻与镜像检查；设置或记录初始偏航角，单位rad；正号表示机头向左。
 elseif scenario==2 % 仅在前面分支未满足时继续判断“scenario==2”，选择对应工况或绘图处理。
  name="质量与柔性参数变化";P.mass_kg=24;P.cableStiffness_Npm=1200;P.drumInertia_kgm2=0.0045;P.currentActuatorTimeConstant_s=0.045; % 计算或保存当前变化工况名称；设置或记录无人机质量，单位kg；在动力学中把合力换算为加速度；设置或记录等效索及串联缓冲器的轴向刚度，单位N/m；尚需拉伸试验辨识；设置或记录卷筒及传动折算惯量，单位kg·m²；显著影响接索瞬间的放索响应；设置或记录线圈电流一阶响应时间常数，单位s；描述命令到实际电流的滞后。
 elseif scenario==3 % 仅在前面分支未满足时继续判断“scenario==3”，选择对应工况或绘图处理。
  name="恒定横向扰动力";P.externalLateralForce_N=0.5; % 计算或保存当前变化工况名称；设置或记录施加在质心处的额外横向测试力，单位N；默认0，不直接施加尾钩偏航力矩。
 else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
  name="电流受限";P.currentCommandMax_A=0.15; % 计算或保存当前变化工况名称；设置或记录每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。
 end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
 P=refreshGeometry(P); % 计算或保存当前模型物理、控制和统计参数结构P。
 % Design gains stay at nominal values: these are robustness, not retuning runs.
 for method=0:5 % 令method遍历“0:5”，在同一物理对象下遍历指定控制方法，保持各算法的工况可比。
  if scenario==4 && ~ismember(method,[0 5]),continue;end % 当条件“scenario==4 && ~ismember(method,[0 5])”成立时执行本行分支。
  C.method=method; % 设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
  fprintf('VALIDATION %s method=%d\n',name,method); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
  [d,M]=simulate_advanced_control(P,C); % 运行当前P、C对应的一次05完整模型仿真并返回原始时序与指标；按函数签名分别取回d,M，~表示忽略该项输出。
  assert(M.Finite&&M.NonnegativeTension&&M.CurrentBounds&&M.ReferenceBounds,'Physical bound check failed'); % 检查时序有限、张力非负、电流和参考边界；任意一项失败立即中止，防止把非法轨迹写成正常结果。
  M.Scenario=name;rows{end+1,1}=M;saved{end+1,1}=d; %#ok<AGROW>；逐行说明：设置或记录当前验证工况的文字标识，便于在结果表中区分镜像、扰动和限流等情况；计算或保存各变化工况的指标结构列表；计算或保存与各指标一一对应的完整时序集合。
 end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
T=struct2table(vertcat(rows{:}));writetable(T,fullfile(validation,'工况变化与受限能力.csv')); % 把各次仿真的同名指标字段转换成便于横向比较的数据表；返回值保存在T；把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
save(fullfile(validation,'变化工况完整结果.mat'),'rows','saved','P0','C0'); % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
% Numerical convergence: refine plant solver step, preserve controller clocks.
refine=cell(6,1); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为各方法缩小积分步长后的指标差异记录。
for method=0:5 % 令method遍历“0:5”，在同一物理对象下遍历指定控制方法，保持各算法的工况可比。
 P=P0;P.maxStep_s=P0.maxStep_s/2;C=C0;C.method=method; % 计算或保存当前模型物理、控制和统计参数结构P；设置或记录变步长求解器允许的最大积分步长，单位s；用于分辨索与执行器的快速动态；计算或保存保持名义权重及增益、仅切换方法的控制配置；设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
 [~,M]=simulate_advanced_control(P,C); base=nominal.metrics{method+1}; % 运行当前P、C对应的一次05完整模型仿真并返回原始时序与指标；按函数签名分别取回~,M，~表示忽略该项输出；计算或保存当前方法在名义工况下的参考指标结构。
 fields={'StopTime_s','StopDistance_m','PeakTension_N','StopLateral_m','PeakDeceleration_mps2'}; % 计算或保存结果结构字段名列表，用于按名称逐项存取数据。
 delta=zeros(1,numel(fields)); % 按指定尺寸预分配全零数组或初始状态，避免使用未初始化数据；结果保存为与基准相比各项指标的绝对差值。
 for j=1:numel(fields),delta(j)=abs(M.(fields{j})-base.(fields{j}));end % 令j遍历“1:numel(fields)”，逐项处理结果结构字段名列表，用于按名称逐项存取数据；取得绝对值，用于双向峰值、误差或参考变化率幅值统计；结果保存为与基准相比各项指标的绝对差值。
 refine{method+1}=struct('Method',method,'StopTimeAbs_s',delta(1),'StopDistanceAbs_m',delta(2), ... % 计算或保存各方法缩小积分步长后的指标差异记录；表达式在下一行继续。
  'PeakTensionAbs_N',delta(3),'StopLateralAbs_m',delta(4),'DecelerationAbs_mps2',delta(5)); % 按当前数组或调用约定继续列出PeakTensionAbs_N；StopLateralAbs_m；DecelerationAbs_mps2；保持此顺序可确保接口、图例或日志列对应。
 assert(delta(1)<=0.02&&delta(2)<=0.10&&delta(3)<=0.20&&delta(4)<=0.01&&delta(5)<=0.10, ... % 对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过。
  'Step refinement is not converged within declared tolerances'); % 按当前数组或调用约定继续列出Step refinement is not converged within declared tolera…；保持此顺序可确保接口、图例或日志列对应。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
writetable(struct2table(vertcat(refine{:})),fullfile(validation,'步长细化检查.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
% Reflection symmetry is a physical sign and independent-controller check.
for method=0:5 % 令method遍历“0:5”，在同一物理对象下遍历指定控制方法，保持各算法的工况可比。
 mirrored=rows{method+1};base=nominal.metrics{method+1}; % 计算或保存相应方法在初始横偏及偏航反号后的指标结构；计算或保存当前方法在名义工况下的参考指标结构。
 assert(abs(mirrored.StopDistance_m-base.StopDistance_m)<0.10); % 对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过。
 assert(abs(mirrored.StopLateral_m+base.StopLateral_m)<0.01); % 对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
fprintf('ADVANCED_VALIDATION_OK: 19 algorithm checks, 20 changed scenarios, 6 step-refined runs\n'); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
run_mpc_additional_checks(); % 只改变预测滞后或强制QP失败，检查预测误差敏感性与完整系统回退行为。
plot_advanced_validation(); % 从已有变化工况数据绘制持续扰动对比、参数敏感性和限流未停车结果。
write_advanced_report(); % 从已保存CSV生成Markdown和HTML报告，说明方法取舍、失败记录与验证边界。
close_system('Arresting_Advanced_Control',0); % 关闭指定模型；第二参数0表示不保存当前内存修改，避免临时运行或编辑试验覆盖已有文件。
end % 结束当前保留名义控制设计，验证镜像、参数变化、持续扰动、限流和步长细化的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function P=refreshGeometry(P) % 在改变初始偏心或偏航后重算质心起点与两侧索初始长度。
P.initialCGX_m=P.hookBehindCG_m*cos(P.initialYaw_rad); % 设置或记录根据初始偏航与尾钩力臂确定质心纵向初位置，使尾钩位于接索横跨线。
xh=P.initialCGX_m-P.hookBehindCG_m*cos(P.initialYaw_rad); % 计算或保存由更新初始姿态重算的尾钩纵向位置m。
yh=P.initialLateralPosition_m-P.hookBehindCG_m*sin(P.initialYaw_rad); % 计算或保存由更新初始偏心及姿态重算的尾钩横向位置m。
P.cableRestLeft_m=hypot(xh-P.anchorX_m,yh-P.leftAnchorY_m); % 设置或记录相应侧初始索路长度，单位m；用作柔性索伸长的零点参考。
P.cableRestRight_m=hypot(xh-P.anchorX_m,yh-P.rightAnchorY_m); % 设置或记录相应侧初始索路长度，单位m；用作柔性索伸长的零点参考。
end % 结束当前在改变初始偏心或偏航后重算质心起点与两侧索初始长度的语句块；返回上一层流程，不额外产生控制信号或数值状态。
