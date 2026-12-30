# v1.12 缓冲优先控制

先打开 compare.html 切换工况，再读 [对比报告](缓冲优先MPC仿真对比v1.12.md)。离线可用。

## 运行单组

解压完整目录，在 Windows x64 的 MATLAB 中切换到本目录。建议使用新会话，避免旧版同名函数缓存。已在 R2025b 运行。命令窗口输入

```matlab
demo_buffer
demo_buffer('old',.375,6,20)
demo_buffer('balanced',.375,6,20)
demo_buffer('buffer',1.5,6,1000)
```

不接收输出时直接绘图。用 [a,V]=demo_buffer('buffer',.375,6,20) 得到指标和逐步时序。查看框图可打开 BufferNMPC_v1_12.slx。保留 v1.11 的 Simulink 对象、连线与旧注释，控制器的修改位于外部 MATLAB 和 C 文件，旧注释中的 run_contact 已由 run_buffer 取代。请保留同目录代码和数据。

- 01、02 是机体与钩端几何，04 是每侧四段索及钩索接触，05、06 为双卷筒。03 经 ctrl_window.m、contact_tick.m 调用 buffer_mpc.c。旧版对照使用 contact_mpc.c。
- buffer_config.m 选择配置，mpc_params.m 设置边界。buffer 为缓冲优先，balanced 兼顾偏航，old 为 v1.11 默认，oldpos 为 v1.11 位置择优，guard 为旧摩擦保护。配置中的特殊种子用于分派不同 MEX。修改第二个转矩节点时必须同步修改 contact_tick.m 和 buffer_mpc.c。
- 改变绳索、钩体或制动器物理参数时，须核对 C 预测器中的 20 kg 等效常数，避免与 Simulink 对象无意失配。仅修改控制代价时改 buffer_mpc.c 的 rollout 函数。修改 C 后须重新编译。
- 只跑主对照可分别执行 run_buffer('base')、run_buffer('new')、run_buffer('trade')。reproduce 跑所有七个批次，reproduce(true) 先编译后重跑，均更新同名结果。批处理需要较长时间。已附 Windows MEX。本机 MinGW 编译器版本有兼容性警告，编译与实际仿真成功。
- 运行 python summary.py 用 NumPy 和 pandas 更新结果汇总与交互图。静态文字报告和截图不会自动更新。若同级目录保留 v1.11，脚本还会比对原版 12 条基准记录。修改过试验条件后须同步调整检查条件。

## 数据

results.csv 的 group 和 id 对应各组 MAT 中的 S、traces、early 和 forecast。early 含前 500 ms 求解器步长数据，traces 每 2 ms 记录一次并追加终点。图用的 *_zoom.csv 每 0.25 ms 记录一次，*_curves.csv 每 8 ms 记录一次。means.csv 为四个 20 kg 同向工况平均值，不包含短时零制动参照。

|列名|含义|
|---|---|
|hit100_N、wave2_N、maxInternal_N|前 100 ms、100～500 ms 的最大单侧钩端张力，全程八段最大张力|
|R1、R5、R10|前 100 ms 用 1、5、10 ms 窗口计算的最大上升率，单位 N/s|
|R2、Rall|后段、全程的最大 10 ms 上升率，R2 中 2 表示第二时间段|
|S、x_m、absY、absYaw|累计带载滑移、拦阻距离、末端绝对偏差及绝对偏航，单位 m、m、m、度|
|feasible、full_run|是否满足三项约束并拦停、是否为完整仿真。free 仅模拟 100 ms，后段列的零值和终点数据不参与整程对比|
|first_s、med_s、overrun|首次求解耗时、滚动求解耗时中位数及超过更新周期次数。仅对预测控制有效|

