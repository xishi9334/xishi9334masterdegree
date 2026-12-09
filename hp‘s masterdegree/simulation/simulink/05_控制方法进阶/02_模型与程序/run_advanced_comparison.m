function results=run_advanced_comparison() % 在相同对象和默认工况下依次运行六方法，保存完整时序、指标、图表与报告。
folder=fileparts(mfilename('fullpath')); addpath(folder); % 取得上级文件夹或分离文件路径、名称与扩展名；结果保存为当前程序所在文件夹的绝对路径；把当前阶段或工具所在目录加入本次MATLAB会话搜索路径，便于解析配套函数，不在此永久保存路径。
output=fullfile(folder,'..','03_对比结果'); if ~isfolder(output),mkdir(output);end % 用fullfile按当前操作系统规则拼接路径，避免手工斜杠和中文文件夹位置出错；结果保存为输出文件夹、子系统输出标识或结果输出，具体依所在函数上下文而定；判断“~isfolder(output)”；只有条件成立才执行随后的这一分支，用于在相同对象和默认工况下依次运行六方法，保存完整时序、指标、图表与报告；创建当前结果或验证文件夹，为随后保存图表、CSV和MAT数据准备目录。
P=advanced_params(); C=advanced_control_config(P); % 载入05的名义对象参数和测试扰动力，参数函数名与原阶段入口区分；结果保存为当前模型物理、控制和统计参数结构P；根据物理参数计算调度表、LQR/LQI增益和QP配置；结果保存为05算法配置结构C。
results=cell(6,1); metrics=cell(6,1); % 按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为多种控制模式或方法的完整仿真结果集合；按指定尺寸预分配单元格，用于保存不同长度的结果、操作或文字；结果保存为当前仿真指标结构或各方法的指标集合。
for k=0:5 % 令k遍历“0:5”，逐项处理0:5。
    C.method=k; % 设置或记录05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。
    fprintf('RUN_METHOD %d %s\n',k,C.labels(k+1)); % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
    [results{k+1},metrics{k+1}]=simulate_advanced_control(P,C); % 运行当前P、C对应的一次05完整模型仿真并返回原始时序与指标；按函数签名分别取回results{k+1},metrics{k+1}，~表示忽略该项输出。
    assert(metrics{k+1}.Finite&&metrics{k+1}.NonnegativeTension&&metrics{k+1}.CurrentBounds&&metrics{k+1}.ReferenceBounds); % 检查时序有限、张力非负、电流和参考边界；任意一项失败立即中止，防止把非法轨迹写成正常结果。
    fprintf('DONE %d stop=%.4f distance=%.3f peak=%.3f y=%.4f failures=%d\n', ... % 把当前进度、停车结果、误差或文件位置打印到命令窗口；格式串中的单位与小数位仅影响显示。
        k,metrics{k+1}.StopTime_s,metrics{k+1}.StopDistance_m,metrics{k+1}.PeakTension_N, ... % 继续向前述数组或调用传入达到停车速度阈值的首个时刻，单位s；具体阈值与失败处理依所在模型而定；停车点对应的纵向行程，单位m；未停车的新版指标明确保存NaN；统计区间内最大索张力，单位N；字段顺序与前面表头或格式串保持一致。
        metrics{k+1}.StopLateral_m,metrics{k+1}.MpcFailures); % 继续向前述数组或调用传入停车判据时刻的横向位置，单位m；保留正负方向；字段顺序与前面表头或格式串保持一致；继续向前述数组或调用传入退出标记非正的上层调用次数；必须与成功求解分开记录；字段顺序与前面表头或格式串保持一致。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
T=struct2table(vertcat(metrics{:})); writetable(T,fullfile(output,'六方法统一工况指标.csv')); % 把各次仿真的同名指标字段转换成便于横向比较的数据表；返回值保存在T；把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
save(fullfile(output,'六方法完整结果.mat'),'P','C','results','metrics'); % 把指定参数、指标或原始时序保存到MAT文件；保存变量名称必须与工作区实际变量一致，不能用输出文件夹名代替变量名。
plot_advanced_results(results,C,output); % 绘制六方法全过程、接索局部及MPC诊断，图中保留停车后的观察段。
gain=table(C.forceGrid_N',C.lqrMaxRealPole',C.lqiMaxRealPole', ... % 按列组织变量并设置表头，便于后续保存CSV与逐项查看；返回值保存在gain。
    VariableNames={'BrakingForce_N','LqrMaxRealPole','LqiMaxRealPole'}); % 计算或保存给结果表逐列指定的字段标题；Metric、PI、PID及相对百分比应与输入数值列对应。
writetable(gain,fullfile(output,'LQR_LQI设计工作点.csv')); % 把当前指标、检查结果或连接标签对照表写成CSV，保存列名便于与原始时序和具体算法对应。
disp(T(:,{'Label','Stopped','StopDistance_m','PeakTension_N','StopLateral_m','MpcFailures'})); % 在命令窗口显示当前状态、检查结果或指标表，便于核对模型编辑与仿真过程；不改变控制计算。
write_advanced_report(); % 从已保存CSV生成Markdown和HTML报告，说明方法取舍、失败记录与验证边界。
end % 结束当前在相同对象和默认工况下依次运行六方法，保存完整时序、指标、图表与报告的语句块；返回上一层流程，不额外产生控制信号或数值状态。
