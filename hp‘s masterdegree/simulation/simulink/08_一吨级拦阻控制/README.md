# 一吨级拦阻控制研究

**先看 [v1.14 参数敏感性报告](Sensitivity_1t_v1.14/参数敏感性与装置需求v1.14.md)**，再下载同目录的 [compare.html](Sensitivity_1t_v1.14/compare.html) 用浏览器查看曲线。当前主工况为 1000 kg、50 和 60 m/s，研究目标为冲击缓冲优先、差动纠偏辅助。既往版本含缩比探索和 40 m/s 对照，请按各自报告的质量与速度引用。

## 如何选数据

- 对照不同限矩、张力和停距，使用 [主扫描](Sensitivity_1t_v1.14/主扫描.csv)。其中 54 组为平衡试验，另有 12 组加密试验。
- 判断纠偏贡献，使用[差动回放](Sensitivity_1t_v1.14/差动回放.csv)。应在同一初态、同一平均力矩下比较，横偏减小与航向回正分开判断。
- 查单侧转速和力矩，使用[转速分段表](Sensitivity_1t_v1.14/转速分段.csv)。这是模型给出的需求，尚无实物达标结论。
- 需要原始汇总时查看[全部 103 次试算](Sensitivity_1t_v1.14/all_runs.csv)。按 group 与 id 追溯批次。feasible 只检查原模型的约束，target 还要检查横偏和偏航。

## 方法与版本

|版本|报告或说明|解决的问题|结果|
|---|---|---|---|
|v1.3|[纵向参考轨迹](Hao1t_v1.3/README.md)|由论文的 2 t 工况反算 1 t 对照曲线|[查看](Hao1t_v1.3/reference.csv)|
|v1.4|[双侧纵向动力学](HaoTwin_v1.4/README.md)|比较恒力矩与 PID 跟踪|[查看](HaoTwin_v1.4/results/comparison.png)|
|v1.5|[横移与偏航](HaoTwin_v1.5/README.md)|比较偏心、偏航及差动纠偏|[查看](HaoTwin_v1.5/results/compare.html)|
|v1.6|[遗传算法](HaoTwin_v1.6/README.md)|优化纠偏参数并与原控制对比|[查看](HaoTwin_v1.6/results/compare.html)|
|v1.7|[预测控制](HaoTwin_v1.7/README.md)|比较遗传算法和两种 MPC|[查看](HaoTwin_v1.7/results/compare3.html)|
|v1.8|[研究方向与缩比](Direction_v1.8/研究方向判定与缩比试算v1.8.md)|比较冲击缓冲和纠偏的作用时间|[查看](Direction_v1.8/compare.html)|
|v1.9|[钩索摩擦](Friction_v1.9/钩索摩擦与主动纠偏试算v1.9.md)|研究滑移对差动传力的影响|[查看](Friction_v1.9/compare.html)|
|v1.10|[钩索动力学](HookDynamics_v1.10/活动钩与分段索纠偏仿真对比v1.10.md)|加入活动钩、动静摩擦和分段索|[查看](HookDynamics_v1.10/compare.html)|
|v1.11|[钩索耦合 MPC](ContactMPC_v1.11/钩索耦合MPC纠偏能力评估v1.11.md)|评估滑移、张力和行程约束下的纠偏能力|[查看](ContactMPC_v1.11/compare.html)|
|v1.12|[缓冲优先 MPC](BufferMPC_v1.12/缓冲优先MPC仿真对比v1.12.md)|比较峰值张力、上升率和横向偏差|[查看](BufferMPC_v1.12/compare.html)|
|v1.13|[1 t 多速度工况](BufferMPC_1t_v1.13/1t多工况仿真报告v1.13.md)|比较 40、50、60 m/s 的挂索和再加载|[查看](BufferMPC_1t_v1.13/compare.html)|
|v1.14|[1 t 参数敏感性](Sensitivity_1t_v1.14/参数敏感性与装置需求v1.14.md)|比较 50、60 m/s 下的力矩、张力和行程限制|[查看](Sensitivity_1t_v1.14/compare.html)|

## 复算与修改

1. 在 MATLAB R2025b 新会话中只进入要研究的一个版本。不同版本使用同名函数，请勿将整个目录递归加入路径。
2. 先按 [v1.14 运行说明](Sensitivity_1t_v1.14/README.md) 运行一条独立命名的试验。直接打开模型时用的是默认参数，扫描脚本会覆盖模型工作区参数。
3. 修改物理参数时，同时核对 Simulink 对象和 C 语言预测器中的常数。随附的 MEX 适用于原 Windows x64 环境，换平台请用对应源文件重新编译。
4. 当前版本包含完整 MAT 结果。部分历史版本的大型 MAT 只在本地原始工程保留，历史结果可先看 CSV、图和离线页。重建这些 MAT 时先复制版本目录，以免覆盖已有输出。

[返回仿真总览](../../README.md)
