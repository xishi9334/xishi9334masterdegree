# 1 t 双侧电磁拦阻参数敏感性 v1.14

打开 [交互页](compare.html) 查某个工况，结论和假设见 [报告](参数敏感性与装置需求v1.14.md)。原 v1.13 目录未改动。本版仅保留缓冲优先 MPC 和差动回放的试验流程，机械结构不变。

### 一次仿真

将整个文件夹解压。在 MATLAB R2025b 中使用新会话，将当前目录设为解压目录，避免旧版同名函数干扰。可以打开 Sensitivity_1t_v1_14.slx 查看原模型。双击模型直接运行时仍是对照条件 50 m/s、800 N·m、10 kN、80 m，图中文字沿用原模型。参数扫描由脚本临时覆盖模型工作区，无需手改模块。

```matlab
S = run_buffer('trial',[60 1400 20 80 1.5 6 99 1]);
disp(S(:,{'Mlimit','maxInternal_N','wave2_N','R2','x_m','y_m','S','maxRPM','maxP','maxE','feasible'}))
D = load('trial.mat');
V = D.traces{1};
plot(V.t_s,[V.TL_N V.TR_N]/1000), grid on
xlabel('时间 / s'), ylabel('钩侧张力 / kN'), legend('左','右')
```

输入矩阵每行依次为挂索速度 m/s、单侧最大制动力矩 N·m、任一索段张力上限 kN、行程上限 m、初始偏心 m、初始偏航 °、随机种子、运行方式。方式 1 为闭环，2 为对象步长减半，0 则要求紧跟在相同参数的方式 1 之后，保留该条试验的平均力矩并取消差动。trial 会生成同名结果，换名即可保留之前的数据。建议在独立 MATLAB 会话中运行，脚本会把该会话的 Simulink 缓存和代码生成目录指向本目录下的 cache 子目录。

### 批量运行

sweep(1) 至 sweep(4) 生成主扫描。check_cases(1) 至 check_cases(4) 生成候选方案复核和回放。reproduce 跑全部批次。修改 C 之后用 reproduce(true) 重新编译并计算。全量重跑会更新结果，需预留时间。已用本机 MinGW 成功编译并运行 Windows x64 MEX，编译器版本有兼容性警告。Python 端使用 pandas、numpy，执行 python summarize.py 刷新数据表与离线图表。静态截图和文字报告对应交付时的算例。

### 查看和修改

- buffer_config.m 设定约束。每次试算同时将上限写入两侧执行器与预测优化器。contact_tick.m 传入的第 8 个配置量为单侧力矩上限。buffer_mpc.c 中改动了原来固定的 800 N·m 饱和及中后期初始计划，仍限制两侧指令差不超过 570 N·m。固定机械参数若发生变化，需要同步修改 C 预测器和 Simulink 参数文件。
- 主扫描.csv 的 66 条均为独立闭环试算。marginal_means.csv 与 variance_shares.csv 只采用平衡的 54 条。candidates.csv、差动回放.csv、转速分段.csv 对应 4 个候选方案，每个均有 4 组初始条件。seeds.csv 为独立复核。check1_load.csv 至 check4_load.csv 可按 id、side 筛选各 8 ms 工作点供电磁模型对照，其中 check1、check2、check3、check4 依次对应报告中的 A、B、C、D。all_runs.csv 中 group、id 对应同名 MAT 的记录和曲线数组下标。
- MAT 中 traces 为约 2 ms 间隔，early 为前 500 ms 的原始数据，forecast 为每次滚动预测。*_curves.csv 约每 8 ms 一点，*_zoom.csv 约每 0.25 ms 一点。转速分段表使用 8 ms 样本，仅供识别工作点。峰值和积分按对象原始步长统计。
- hit100_N、wave2_N 对应前 100 ms 和后续 100～500 ms 的钩端最大单侧张力。R10、R2 为同一分段的最大 10 ms 正斜率，单位 N/s。maxInternal_N 取左右共八段全时最大值。maxP、maxP05 为较大侧同步峰值和最高 0.5 s 平均机械功率 kW，maxE 为较大侧一次吸能 kJ。P_rpmL、P_ML 分别为左侧功率峰值时的转速和实际力矩，右侧同理。x_m 为纵速首次归零距离，vAtLimit 为空表示未达到限制距离，S 为带载累计绝对滑移。feasible 表示拦停且三项均通过。target 还要求末横偏不超过 0.40 m 和末偏航不超过 1°。
