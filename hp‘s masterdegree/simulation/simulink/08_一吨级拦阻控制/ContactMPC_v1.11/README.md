# 钩索耦合预测控制 v1.11

先用浏览器打开 compare.html，再看《钩索耦合MPC纠偏能力评估v1.11.md》。summary.csv 汇总四个主工况。all_results.csv 的 group 和 id 对应每组 MAT 与曲线 CSV。无需联网。

## 第一次运行

本次环境是 Windows x64、MATLAB / Simulink R2025b。先把整个压缩包解压，用新 MATLAB 会话把当前目录设为解压后的模型目录，避免旧版同名函数干扰。不要单独移动 SLX。命令窗口执行

```matlab
[m,P] = open_contact(.375,6,20,295);
out = sim(m);
[metrics,V] = planar_measure(out,P);
disp(metrics(:,{'x_m','y_m','yaw_deg','slipPath_m','maxInternal_N'}))
plot(V.t_s,V.y_m), grid on
```

默认 open_contact 使用编号 99。最不利工况下，295 优先压低末端横移，831 更关注偏航。1 t 理想等效可用 open_contact(1.5,6,1000,295)。编号同时决定随机种子、权重和搜索预算。改变条件后请重新筛选。模型顶层布局见 layout.png。

## 逐块看模型

1. 01 Aircraft 积分机身平动、偏航和钩体相对横摆。02 Hook geometry 把机身和钩端运动投影到左右索向。
2. 04 Cable and contact 中 axial_chain.m 计算每侧四段单向受拉索、节点和钩索摩擦。05 与 06 分别是左右卷筒。张力反馈到机身，卷筒放索反馈到绳段。
3. 03 Tension and yaw 的第 5 个输入汇集钩角、钩角速度、卷筒、绳节点和滑移。ctrl_window.m 调用 contact_tick.m，取出有效节点，形成 28 维预测状态。控制器输出左右转矩。Forecast 端口记录每次搜索的状态。首次纵向速度非正时终止仿真。
4. 在 mpc_params.m 修改默认条件，或用下面的临时设置。使用 SimulationInput 时不会改写原 SLX。run_contact.m 有独立的 bounds 与 trials 批量工况，需在此处另改。

```matlab
[m,P] = open_contact;
P.bounds = [.10 45 20];  % 带载累计滑移 m、任一段张力 N、纵向距离 m
P.interval = .080;       % 须为 .002 秒的正整数倍
in = Simulink.SimulationInput(m);
in = in.setVariable('P',P,'Workspace',m);
out = sim(in);
[a,V] = planar_measure(out,P);
```

## 重跑试验

在关闭模型或恢复默认设置后用 run_contact('main') 复现 16 次基础对照。完整批次调用 reproduce，会更新同名数据。MAT 文件含逐次的 S、traces 和预测组的 forecast。traces 间隔 2 ms 加终点，曲线 CSV 间隔 8 ms 加终点。统计量直接从求解器输出计算。forecast 各列依次为仿真时刻、代价、累计带载滑移、未来最大张力、停止距离、末横移、末偏航角、末横向速度、末偏航角速度、停止时刻、未来最大横移绝对值、违反量、预测停下标志、求解墙钟时间。预测值为 20 kg 等效单位，角度用度。只有 mode 9 的预测记录有效。恢复对比页可用安装了 NumPy、pandas 的 Python 执行 python summarize.py。

在无现成 MEX 或改动 C 代码时，使用 MATLAB 已配置的 C 编译器执行

```matlab
clear mex
mex('-R2018a','-O','contact_mpc.c')
mex('-R2018a','-O','-DMEAN_ONLY','-output','symmetric_mpc','contact_mpc.c')
mex('-R2018a','-O','-DSOFT_START','-output','soft_mpc','stop_mpc.c')
```

本机 MinGW 版本有兼容性警告，MEX 已编译和执行。P.seed 负值在本版用于选择等力矩预测器。mode 6 为旧控制器，frac=0 关闭差动。mode 8 为旧保护版。mode 7 用于回放。只将负编号用于独立对照。

**改参数要注意**　预测器 contact_mpc.c 的物理常数固定为当前 20 kg 基准，1 t 通过相似比例换算。只改 swing_params、planar_params 等 MATLAB 文件会形成模型失配。改摩擦、绳段参数、钩惯量、卷筒、采样周期等时同步修改 C 端与状态映射并重编译。默认上限并非厂家安全额定值，本目录不含实物控制接口。
