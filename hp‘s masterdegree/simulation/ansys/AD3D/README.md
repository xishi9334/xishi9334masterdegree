# 双盘励磁式电涡流制动器

使用 AEDT 2024 R2 打开下列工程副本。几何参考 Telma AD50-90，盘厚、线圈匝数、材料与内部形状采用建模假设。工程只含模型与求解设置，重新运行 Analysis 下的 Pulse 即可生成结果。

- [D_Brake.aedt](D_Brake.aedt) 采用 16 A 恒流、1500 rpm、单侧 0.85 mm 气隙，运行 40 ms。
- [Supply.aedt](Supply.aedt) 采用 24 V 电压源、四并联支路、端口 0.25 Ω、预励磁总初值 96 A，用于检查电流暂态。

两份工程均为 45° 反周期、完整轴向双盘、对称倍数 8。制动转矩取 −(Moving1.Torque + Moving2.Torque)，无需再乘八。电压驱动请读取 Current(FieldDC)，恒流驱动请读取 InputCurrent(FieldDC)。

[24 V 供电复核与三维转矩查表](LUT24/)提供 24 个非零节点、表外验证、直供时序和原始报表。
