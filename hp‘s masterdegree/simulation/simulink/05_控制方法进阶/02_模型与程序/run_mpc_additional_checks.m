function run_mpc_additional_checks() % 只改变预测滞后或强制QP失败，检查预测误差敏感性与完整系统回退行为。
% Prediction mismatch and integrated solver failure, separate from nominal.
folder=fileparts(mfilename('fullpath')); addpath(folder); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
P=advanced_params(); C=advanced_control_config(P); C.method=5; % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为当前模型物理、控制和统计参数结构P；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C；设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
rows=cell(3,1); data=cell(3,1); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为指标记录列表或当前预测步的行索引，具体以赋值右侧为准；按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为相应仿真的完整时序结构。
for k=1:3 % 令k遍历“1:3”，逐项处理1:3。
 config=C; % 计算或保存用于某一次附加MPC测试的配置副本。
 if k==1,config.tensionLag_s=0.06;scenario="预测内环滞后0.06s"; % 当条件“k==1”成立时执行本行分支；计算或保存当前变化工况编号或文字标识。
 elseif k==2,config.tensionLag_s=0.24;scenario="预测内环滞后0.24s"; % 仅在前面分支未满足时继续判断“k==2,config.tensionLag_s=0.24;scenario="预测内环滞后0.24s"”，选择对应工况或绘图处理。
 else,config.forceMpcFailure=true;scenario="强制QP失败与回退";end % 在另一测试分支人为强制QP求解失败，记录场景名称并结束条件选择，用于核对回退控制能否接管。
 [data{k},M]=simulate_advanced_control(P,config);M.Scenario=scenario; % 运行当前P、C对应的一次05完整模型仿真并返回原始时序与指标；按函数签名分别取回data{k},M，~表示忽略该项输出；设置或记录当前验证工况的文字标识，便于在结果表中区分镜像、扰动和限流等情况。
 assert(M.Finite&&M.ReferenceBounds&&M.CurrentBounds&&M.NonnegativeTension); % 检查时序有限、张力非负、电流和参考边界；任意一项失败立即中止，防止把非法轨迹写成正常结果。
 if k==3 % 判断“k==3”；只有条件成立才执行随后的这一分支，用于只改变预测滞后或强制QP失败，检查预测误差敏感性与完整系统回退行为。
  assert(M.MpcFailures==M.MpcSolves&&M.MpcFailures>0,'Failure not reported'); % 对当前必要条件执行断言，失败时报告“Failure not reported”；只有满足条件才继续保存、运行或记录验证通过。
  assert(M.PeakReferenceRate_Nps<=config.referenceRate_Nps+1e-5); % 对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过。
 end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
 rows{k}=M; % 计算或保存指标记录列表或当前预测步的行索引，具体以赋值右侧为准。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
output=fullfile(folder,'..','04_验证与限制'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为输出文件夹、子系统输出标识或结果输出，具体依所在函数上下文而定。
writetable(struct2table(vertcat(rows{:})),fullfile(output,'MPC预测误差与失败回退.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
save(fullfile(output,'MPC附加检查完整结果.mat'),'rows','data'); % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
fprintf('MPC_ADDITIONAL_CHECKS_OK 3 scenarios\n'); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
