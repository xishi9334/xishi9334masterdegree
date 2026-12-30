# 1 t 双侧拦阻｜MATLAB 与 Simulink 联合计算 v1.4

## 初次运行

1. 将压缩包完整解压到一个新文件夹。在 MATLAB R2025b 中把当前文件夹切换到能看见 run_hao.m 的目录，保留同目录下的 hao_pid.m 和 benchmark.csv。
2. 命令窗口运行以下两行。第一行运行全部工况并保存结果，第二行打开模型。脚本不覆盖已有 SLX，重跑会刷新 results 下的输出。

```matlab
[summary,runs] = run_hao;
open_system('HaoTwin_1t_v1_4')
```

3. 用 summary 查看各组指标。用 plot(runs.pid.t,runs.pid.TL) 查看左索张力，时间单位 s，张力单位 N。选择 results/comparison.png 查看概览。无需启动外部求解器或 TCP 服务。
4. 修改 hao_parameters.m 后重跑 run_hao。在模型窗口直接按运行使用的是 SLX 保存的默认参数。下面给出只跑一次、使用刚编辑的参数的方法。

```matlab
m = 'HaoTwin_1t_v1_4';
P = hao_parameters;
P.mode = 2; % 0 恒转矩指令，1 仅前馈，2 前馈加张力 PID
in = Simulink.SimulationInput(m);
in = in.setVariable('P',P,'Workspace',m);
out = sim(in);
[M,R] = measure_hao(out,P);
disp(M)
```

## 从哪里开始读模型

- 01 Aircraft 将两侧张力相加并投影到纵向。用纵向合力除以质量得到减速度，再分别积分得到速度和位移。首次速度落到零或以下时停止，汇总在跨零两点之间插值。若 stopped 为 0，则末点不是停距。
- 02 Geometry 从挂索点前进距离 x 算直线索长 L = sqrt(x² + b²)，并输出 L − b、xv/L、x/L。原点就是挂索处。基准忽略推力、风、轮阻和滑移。
- 03 MATLAB control 在 Simulink 内调用 Level-2 MATLAB S-Function hao_pid.m。每 2 ms 分别读取左右索力，读取提前 45 ms 的预设前馈转矩，按当前参考张力减去当前张力计算比例与条件积分，微分仅作用在滤波测量量上。没有读取未来测量。前馈表来自标称工况 v1.3 的惯性及黏性修正转矩，负值截零，端点外保持末值。此表只适用于当前目标，修改质量、挂索速度和几何时应重新生成参考。
- 04、05 Drum L/R 分别计算两侧索弹性、制动器响应和卷筒运动。伸长 e = L − b − q，e > 0 时 T = max(0,k e + d e_dot)，否则为零。M 是制动轴实际转矩，J ω_dot = T r − M/η − B ω，q_dot = r ω。转速非负，禁止反卷。每侧制动器是一阶响应与限幅的等效模型，单侧额定能力、增益与时间常数均待标定。
- 参数在 hao_parameters.m。build_hao.m 仅用于无 SLX 时重建模型。measure_hao.m 负责同步采样、插值、指标统计及能量校验。plot_hao.m 输出概览。仿真积分器为固定步长 ode4，基准步长 0.5 ms，反馈周期不随步长测试改变。

## 工况编号与结果

| caseName | 含义 |
| --- | --- |
| constant | 每侧 550 N·m 恒定指令，从零建立实际转矩 |
| feedforward / pid | 提前 45 ms 的前馈，后者加入重新整定的 PID |
| ff_gain90 / pid_gain90 | 同上，右侧实际转矩增益乘 0.9 |
| pid_fine / pid_finer | PID 积分步长分别为 0.25 和 0.125 ms |
| old_ff / old_pid | 无提前量的初版前馈、初版前馈与 PID |
| ff_lead0_gain90 | 无提前量的前馈，右侧增益乘 0.9 |

- summary.csv 中的 x_m 和 end_s 从挂索到首次停下，peak_g 为减速度正幅值除以 9.81，TL_N 和 TR_N 为峰值。rmse_N 是两侧张力跟踪均方根误差，时间窗从挂索到实际首次停止和参考结束两者中较早者。该项含起始时刻参考张力非零与实际张力从零建立的差异。
- pid_trace.csv 是 PID 全时程。x、qL、qR 用 m，v 和 u 用 m/s，omegaL、omegaR 用 rad/s，Tref、TL、TR 用 N，cmdL、cmdR、ML、MR 用 N·m。comparison.mat 保存十组时程、基准参数与汇总。
- 能量核对以 800 kJ 初始动能扣除实时平动及卷筒动能、索弹性储能、索耗散、轴承黏性耗散、传动损耗及左右制动器吸能。maxEnergyErr_pct 为全过程最大绝对残差占初始动能百分数。首次过零时可能尚有储能，不能据此判断不会回弹。
- 只有纵向自由度。右侧增益试验只验证两侧执行器不一致时的纵向响应。索为集总元件，无波传播、钩索碰撞、打滑、热衰减和停稳保持。800 N·m 限幅、0.03 s 时间常数、卷筒及索参数和控制增益均为本算例的假设，不是实测参数或选型依据。

## 对照依据

郝嘉煜、彭一明、马辉等《基于磁流变的无人机拦阻系统拦阻响应研究》，航空计算技术，2022，52(5)，33–36，第 2.1 节。2 t、40 m/s 原论文结果按等减速度假设映射为 1 t 参考，基准 70.20 m、3.52 s、13.17 m/s²。benchmark.csv 是前版 v1.3 的分段反算轨迹。相同轨迹参与前馈和调参，接近参考只说明本工况下的跟踪效果。

