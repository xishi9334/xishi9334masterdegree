function checks=validate_advanced_controls() % 执行采样对齐、输出边界、斜率、积分及失败回退等19项算法数值检查。
% Numerical algorithm checks. Integrated scenario checks are run separately.
P=advanced_params(); C=advanced_control_config(P); % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为当前模型物理、控制和统计参数结构P；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C。
u=[0 0 P.initialCGX_m P.initialLateralPosition_m P.initialSpeed_mps 0 P.initialYaw_rad 0 0 0 25 25]; % 计算或保存函数输入向量，各位置含义见函数接口说明。
names=strings(0,1); passed=false(0,1); % 创建空字符串数组或预分配文字记录容器；结果保存为有固定顺序的信号名、检查名或待处理模块名列表；计算或保存各项数值检查是否通过的布尔列向量。
record('AllScheduledDesignPolesStable',all(C.lqrMaxRealPole<0)&&all(C.lqiMaxRealPole<0)); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
record('UpperInnerSampleTimesAlign',abs(C.mpcTs/C.Ts-round(C.mpcTs/C.Ts))<1e-10); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
for method=0:5 % 令method遍历“0:5”，在同一物理对象下遍历指定控制方法，保持各算法的工况可比。
 C.method=method; z=zeros(12,1); prior=[0 0]; valid=true; slew=true; % 设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
 for k=1:25 % 令k遍历“1:25”，逐项处理1:25。
  [o,z]=advanced_controller_step((k-1)*C.Ts,u,z,P,C); % 根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态；按函数签名分别取回o,z，~表示忽略该项输出。
  valid=valid&&all(isfinite(o))&&all(o(1:2)>=0)&all(o(1:2)<=P.currentCommandMax_A+1e-8); % 计算或保存有效的运动采样掩码或当前算法检查是否通过的布尔量。
  if method>=1,slew=slew&&all(abs(o(3:4)'-prior)<=C.referenceRate_Nps*C.Ts+1e-7);end % 当条件“method>=1”成立时执行本行分支。
  prior=o(3:4)'; % 在算法检查中保存本步左右参考，下一步用它核对参考变化是否超过N/s×采样周期的限值。
 end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
 record("Method"+method+"FiniteAndBounded",valid); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
 if method>=1,record("Method"+method+"ReferenceSlew",slew);end % 当条件“method>=1”成立时执行本行分支；把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
C.method=4; z=zeros(12,1); u(1:2)=[150 150]; % 设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC；按指定尺寸预分配全零数组或初始状态，避免使用未初始化数据；结果保存为控制器12维离散记忆，包含积分、上次参考与MPC保持诊断；计算或保存函数输入向量，各位置含义见函数接口说明。
for k=1:500,[~,z]=advanced_controller_step(k*C.Ts,u,z,P,C);end % 令k遍历“1:500”，逐项处理1:500；根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态；按函数签名分别取回~,z，~表示忽略该项输出。
record('CurrentIntegralBounded',all(z(1:2)>=P.tensionIntegratorMin_A-1e-8)&&all(z(1:2)<=P.tensionIntegratorMax_A+1e-8)); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
record('LateralIntegralBounded',abs(z(5))<=C.lateralIntegralMax_ms+1e-8); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
C.method=5; C.forceMpcFailure=true; u(1:2)=[0 0]; previous=[10 12]; % 设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC；设置或记录仅供验证使用的强制QP失败开关；开启后走明确记录失败的回退分支；计算或保存函数输入向量，各位置含义见函数接口说明；计算或保存上个控制步实际保持的左右参考张力，单位N。
[ref,d]=advanced_mpc(0.5,u,previous,P,C); % 构造带张力参考幅值、斜率与预测软边界的QP，并返回当前双侧参考和求解诊断；按函数签名分别取回ref,d，~表示忽略该项输出。
record('ForcedQpFailureReported',d(1)==-99); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
record('FallbackAmplitude',all(ref>=0)&all(ref<=P.tensionReferenceMax_N)); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
record('FallbackSlew',all(abs(ref-previous)<=C.mpcTensionRate_Nps*C.mpcTs+1e-8)); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
C.forceMpcFailure=false; % 设置或记录仅供验证使用的强制QP失败开关；开启后走明确记录失败的回退分支。
u(5)=0; [o,z]=advanced_controller_step(12,u,zeros(12,1),P,C); % 计算或保存函数输入向量，各位置含义见函数接口说明；根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态；按函数签名分别取回o,z，~表示忽略该项输出。
record('StoppedCommandsReset',all(o(1:4)==0)&&all(z(1:2)==0)); % 把当前检查名称及布尔结果追加到验证清单；只有结果为真才应标为该项通过。
checks=table(names,passed,'VariableNames',{'Check','Passed'}); % 按列组织变量并设置表头，便于后续保存CSV与逐项查看；结果保存为逐项检查名称及通过标记组成的验证表。
folder=fileparts(mfilename('fullpath')); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径。
writetable(checks,fullfile(folder,'..','04_验证与限制','算法数值检查.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
assert(all(passed),'Algorithm numerical check failed'); % 对当前必要条件执行断言，失败时报告“Algorithm numerical check failed”；只有满足条件才继续保存、运行或记录验证通过。
fprintf('ALGORITHM_CHECKS_OK %d/%d\n',sum(passed),numel(passed)); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
function record(name,result),names(end+1,1)=name;passed(end+1,1)=logical(result);end % 把一项检查的名称和布尔结果追加到算法验证记录；同一物理行还完成其简短实现并结束该函数。
end % 结束当前把一项检查的名称和布尔结果追加到算法验证记录的语句块；返回上一层流程，不额外产生控制信号或数值状态。
