function refresh_advanced_diagnostics() % 从已有MAT原始时序重算MPC调用统计，不重复仿真或改动轨迹。
% Recalculate reporting from saved raw data without repeating simulations.
folder=fileparts(mfilename('fullpath')); C=advanced_control_config(advanced_params()); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C。
file=fullfile(folder,'..','03_对比结果','六方法完整结果.mat'); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前读取、写入或核对的文件路径。
s=load(file);s.metrics{6}=merge(s.metrics{6},advanced_mpc_diagnostics(s.results{6},C)); % 读取已有MAT文件中的参数、指标或原始时序；不在此行重新执行仿真；返回值保存在s。
save(file,'-struct','s');writetable(struct2table(vertcat(s.metrics{:})),fullfile(fileparts(file),'六方法统一工况指标.csv')); % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名；把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
file=fullfile(folder,'..','04_验证与限制','变化工况完整结果.mat');s=load(file); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前读取、写入或核对的文件路径；读取已有MAT文件中的参数、指标或原始时序；不在此行重新执行仿真；返回值保存在s。
for k=1:numel(s.rows) % 令k遍历“1:numel(s.rows)”，逐项处理s.rows。
 if s.rows{k}.Method==5,s.rows{k}=merge(s.rows{k},advanced_mpc_diagnostics(s.saved{k},C));end % 当条件“s.rows{k}.Method==5”成立时执行本行分支。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
save(file,'-struct','s');writetable(struct2table(vertcat(s.rows{:})),fullfile(fileparts(file),'工况变化与受限能力.csv')); % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名；把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
file=fullfile(folder,'..','04_验证与限制','MPC附加检查完整结果.mat');s=load(file); % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为当前读取、写入或核对的文件路径；读取已有MAT文件中的参数、指标或原始时序；不在此行重新执行仿真；返回值保存在s。
for k=1:numel(s.rows),s.rows{k}=merge(s.rows{k},advanced_mpc_diagnostics(s.data{k},C));end % 令k遍历“1:numel(s.rows)”，逐项处理s.rows。
assert(s.rows{3}.MpcSolves==240&&s.rows{3}.MpcFailures==240); % 对当前必要条件执行断言；只有满足条件才继续保存、运行或记录验证通过。
save(file,'-struct','s');writetable(struct2table(vertcat(s.rows{:})),fullfile(fileparts(file),'MPC预测误差与失败回退.csv')); % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名；把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
fprintf('DIAGNOSTIC_RECOUNT_OK: forced failure 240/240, raw trajectories unchanged\n'); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
end % 结束当前从已有MAT原始时序重算MPC调用统计，不重复仿真或改动轨迹的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function a=merge(a,b) % 仅把重算的诊断字段覆盖回原指标结构，保留原始轨迹及其他指标。
fields=fieldnames(b);for j=1:numel(fields),a.(fields{j})=b.(fields{j});end % 取得结构中所有字段名，用于逐项处理参数或诊断指标；结果保存为结果结构字段名列表，用于按名称逐项存取数据。
end % 结束当前仅把重算的诊断字段覆盖回原指标结构，保留原始轨迹及其他指标的语句块；返回上一层流程，不额外产生控制信号或数值状态。
