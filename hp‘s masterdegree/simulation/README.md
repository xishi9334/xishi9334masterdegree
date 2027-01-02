# 固定翼无人机拦阻仿真

[联合仿真与研究阶段](联合仿真与研究阶段.md) · [参数统一复算](Simulink_Motion/MotionAligned/README.md) · [完整误差表](Simulink_Motion/MotionAligned/comparison.csv)

当前重点为 **1 t、50 和 60 m/s 挂索**。先看冲击缓冲，再评估差动张力对横向偏差和偏航的影响。

**[在线仿真教学](https://xishi9334.github.io/xishi9334masterdegree/learn.html)**　[教学目录](教学/) · 60 步，包含整机动力学、控制、电磁建模与联合复核。[结果与专题](教学/results.html) · 离线阅读请保留同级 motion、simulink、amesim 和 modelbus 目录，打开 [教学/learn.html](教学/learn.html)。

## 快速入口

|要做的事|打开文件|
|---|---|
|读最新结论|[参数敏感性与装置需求 v1.14](simulink/08_一吨级拦阻控制/Sensitivity_1t_v1.14/参数敏感性与装置需求v1.14.md)|
|看模型演进及曲线|[08 一吨级拦阻控制](simulink/08_一吨级拦阻控制/README.md)，按 v1.3 至 v1.14 查询|
|复核恒力矩基线|[07 恒力矩动力学](simulink/07_一吨级恒力矩动力学/00_恒力矩仿真报告.md)|
|从基础学习 Simulink|[01～06 学习入口](simulink/00_从这里开始.md)|
|复查论文与台架|[Amesim 图 11 复核](amesim/Hao2024_Fig11_Amesim/README.md) · [磁流变台架](amesim/Hao2024_Fig11_Amesim/MR_Bench_Report.md)|
|查整机多体动力学|[Motion 操作说明](motion/README.md) · [统一步长对照](motion/Uniform/README.md)|
|比较联合仿真误差与延迟|[Model Bus 通信试验](modelbus/README.md)|
|找工况和文献依据|[研究资料索引](研究资料/README.md)|

## 阅读说明

各软件目录对应不同层次的验证。Amesim 复核、Motion 多体试验和 Simulink 控制研究使用各自工况，不能将三者当作同一次联合求解。离线 HTML 请下载后用浏览器打开。使用 MATLAB 时只进入需要的版本目录。

## 既有备份入口

仿真工程的版本压缩包可在 [Simulation project backups](https://github.com/xishi9334/xishi9334masterdegree/releases/tag/simulation-backups) 下载。Release 页面列出可用版本。

- [ANSYS · Maxwell 3D 电涡流制动器与 AEDT MCP](ansys/)
