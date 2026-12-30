# 1 t 多工况拦阻模型 v1.13

打开 compare.html 可离线切换三种挂索速度、四种同向偏心偏航组合和居中工况。主要结论见 [试算报告](1t多工况仿真报告v1.13.md)。[机械缓冲文献](机械缓冲文献调研v1.13.md) 单列，未增设机械缓冲。

## 运行

在 Windows x64 MATLAB / Simulink 中将当前目录设为本目录，建议使用新会话避免旧版同名函数缓存。已使用 R2025b 检验。保留全部同目录依赖。打开 BufferNMPC_1t_v1_13.slx 可查看原有六个部分，图中旧版静态注释沿用原文件。保存的模型工作区已设为 1000 kg、50 m/s、1.5 m、+6°。用命令窗口可直接换工况，第四个参数现在是速度。

```matlab
demo_buffer
demo_buffer('buffer',1.5,6,60)
demo_buffer('old',1.0,4,50)
demo_buffer('mean',0,0,50)
[a,V]=demo_buffer('buffer',1.0,4,60)
```

无输出参数时弹出曲线。v50、v60、v40 批次各包含四种同向偏心和偏航、零指令短时参照、位置优先与缓冲优先对照。c 为居中参照和缓冲优先，s 为居中等力矩，h 为半步长复核。

```matlab
run_buffer('v50')
run_buffer('v60')
run_center('c60')
```

reproduce 可重新生成所有批次，reproduce(true) 先使用 MATLAB 配置的 C 编译器重编译。编译时本机 MinGW 版本出现支持范围警告，实际编译和仿真均已成功。重跑前请备份需要保留的同名文件。之后用带 NumPy 和 pandas 的 Python 执行 python summarize.py 重建交互图与汇总 CSV。文字报告和截图为本次固定记录。

## 组织及限制

- 在 run_buffer.m 的 ic 矩阵中增加偏心与偏航组合。单工况可用 demo_buffer 更改速度。汇总脚本和 HTML 选项对应本次固定试验矩阵，扩展后需要同步调整。
- planar_params.m、swing_params.m、mpc_params.m 定义整机、钩索和限值。contact_tick.m 读取全尺寸 SI 状态。buffer_mpc.c 与 contact_mpc.c 已改为直接计算 1 t 力、转矩和运动状态。更改物理参数需同步更新 C 预测器并重编译。预测器为保留超限工况的后续行程数据，取消了原有按峰值和行程提前截断候选的做法，保留严重滑移截断，并增加未停惩罚。
- 约束违反优先排序，不能保证硬约束可行。results.csv 中 predBad 是预测阶段出现违反收紧边界的更新次数。最后以对象全程的 forceOK、slipOK、xOK 和 crossed 判定。midEvent 是旧代码诊断列，统一判断回中请用 target。free 只有 100 ms 短时数据，其终点、后段和停机统计不参与整程比较。
- 工况对照.csv 的 v80 对应 80 米处余速。提前停车时原始列为空，交互图按零显示。*.mat 保存每次指标、前 500 ms 原始序列、控制周期序列和预测记录。*_zoom.csv、*_curves.csv 为绘图抽样数据。means.csv 仅统计同向偏心完整工况。
