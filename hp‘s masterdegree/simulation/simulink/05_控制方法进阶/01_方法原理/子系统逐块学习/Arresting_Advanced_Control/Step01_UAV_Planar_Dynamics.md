# 无人机平面动力学（Step01_UAV_Planar_Dynamics）：把索力变成机体运动

对应模型：`Arresting_Advanced_Control.slx`；层级：`Arresting_Advanced_Control/Step01_UAV_Planar_Dynamics`。中文名称、配图和模块连接说明于2026-11-18同步更新，参数值已与当前模型核对。本页原参数快照依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Arresting_Advanced_Control_2.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

先合成纵向索力、滚阻和速度阻尼，再乘1/m得到ax；纵向速度积分器下限为0，速度再积分成位置。横向先减横向阻尼再除以质量，得到横向速度（vy）和横向位置（y）。偏航力矩扣除偏航阻尼后除以惯量，依次得到偏航角速度和角度。

```text
m·ax=Fx−μmg·1(vx>释放门限)−bvx；m·ay=Fy−by·vy；Jz·rDot=Mz−br·r。积分器输出是状态，不是把力原样送到下一块。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 本模块与上层其他部件的实际连接

下面按父层模型中的实际连线列出接口，端口编号用于和模型核对。

| 来源部件 | 输出口 | 接收部件 | 输入口 |
|---|---:|---|---:|
| 索力与偏航力矩合成 | 1 | 无人机平面动力学 | 1 |
| 索力与偏航力矩合成 | 3 | 无人机平面动力学 | 3 |
| 索力与测试扰动力合成 | 1 | 无人机平面动力学 | 2 |
| 无人机平面动力学 | 1 | 拦阻行程 | 1 |
| 无人机平面动力学 | 1 | 尾钩与双侧索路几何 | 1 |
| 无人机平面动力学 | 1 | 传感器滤波与采样 | 3 |
| 无人机平面动力学 | 2 | 发送横向位置 | 1 |
| 无人机平面动力学 | 2 | 传感器滤波与采样 | 4 |
| 无人机平面动力学 | 2 | 尾钩与双侧索路几何 | 2 |
| 无人机平面动力学 | 3 | 发送纵向速度 | 1 |
| 无人机平面动力学 | 3 | 传感器滤波与采样 | 5 |
| 无人机平面动力学 | 3 | 尾钩与双侧索路几何 | 3 |
| 无人机平面动力学 | 4 | 发送横向速度 | 1 |
| 无人机平面动力学 | 4 | 尾钩与双侧索路几何 | 4 |
| 无人机平面动力学 | 4 | 传感器滤波与采样 | 6 |
| 无人机平面动力学 | 5 | 发送偏航角 | 1 |
| 无人机平面动力学 | 5 | 尾钩与双侧索路几何 | 5 |
| 无人机平面动力学 | 5 | 传感器滤波与采样 | 7 |
| 无人机平面动力学 | 6 | 尾钩与双侧索路几何 | 6 |
| 无人机平面动力学 | 6 | 传感器滤波与采样 | 8 |
| 无人机平面动力学 | 6 | 发送偏航角速度 | 1 |
| 无人机平面动力学 | 7 | 发送纵向加速度 | 1 |
| 无人机平面动力学 | 8 | 未用输出端接 | 1 |
| 无人机平面动力学 | 9 | 未用输出端接 | 1 |

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | 索纵向力（cableForceX_N） | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | 索横向力（cableForceY_N） | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | 偏航力矩（yawMoment_Nm） | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | 纵向位置（x_m） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | 横向位置（y_m） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | 纵向速度（vx_mps） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | 横向速度（vy_mps） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 5 | 偏航角（psi_rad） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 6 | 偏航角速度（yawRate_radps） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 7 | 纵向加速度（ax_mps2） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 8 | 横向加速度（ay_mps2） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 9 | 偏航角加速度（yawAccel_radps2） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.gravity_mps2` | 9.80665 | 重力加速度，单位m/s²；用于滚阻和以g为单位的指标换算。 |
| `P.initialCGX_m` | 0.5991777208527442 | 根据初始偏航与尾钩力臂确定质心纵向初位置，使尾钩位于接索横跨线。 |
| `P.initialLateralPosition_m` | 0.5 | 初始横向偏差，单位m；向左为正，用于偏心拦阻与镜像检查。 |
| `P.initialLateralSpeed_mps` | 0 | 初始横向速度，单位m/s。 |
| `P.initialSpeed_mps` | 20 | 接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。 |
| `P.initialYawRate_radps` | 0 | 初始偏航角速度，单位rad/s。 |
| `P.initialYaw_rad` | 0.05235987755982989 | 初始偏航角，单位rad；正号表示机头向左。 |
| `P.lateralDamping_Nspm` | 0.8 | 横向速度阻尼系数，单位N·s/m；当前为待辨识的轮地侧向近似。 |
| `P.longitudinalViscous_Nspm` | 0.02 | 纵向速度阻尼系数，单位N·s/m；产生与纵向速度相反的阻力。 |
| `P.mass_kg` | 20 | 无人机质量，单位kg；在动力学中把合力换算为加速度。 |
| `P.rollingResistanceCoeff` | 0.012 | 无量纲滚动阻力系数；当前为待滑行试验辨识的工程假设。 |
| `P.stopSpeedThreshold_mps` | 0.05 | 低速释放及滚阻使能门限，单位m/s；03/05在纵向速度（vx）大于此值时施加滚阻，与0.10m/s停车统计阈值不同。 |
| `P.yawDamping_NmspRad` | 0.25 | 偏航角速度阻尼，单位N·m·s/rad；限制偏航振荡。 |
| `P.yawInertia_kgm2` | 1.8 | 无人机绕质心的偏航惯量，单位kg·m²；当前需由CAD或试验确认。 |

[完整参数矩阵快照](Step01_UAV_Planar_Dynamics_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. 索纵向力（cableForceX_N）（SID 294）

类型：输入接口（`Inport`）。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：索纵向力（cableForceX_N） [out:1] → 纵向合力（Sum_Longitudinal_Forces） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. 索横向力（cableForceY_N）（SID 295）

类型：输入接口（`Inport`）。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：索横向力（cableForceY_N） [out:1] → 横向合力（Sum_Lateral_Forces） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. 偏航力矩（yawMoment_Nm）（SID 296）

类型：输入接口（`Inport`）。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：偏航力矩（yawMoment_Nm） [out:1] → 偏航净力矩（Sum_Yaw_Moments） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. 飞机运动判定（Aircraft_Moving）（SID 298）

类型：库引用块（`Reference`）。库链接块 ；比较阈值/关系等掩码参数见下表，不把它当成自定义控制算法。

输入来源：纵向速度（vx） [out:1] → 飞机运动判定（Aircraft_Moving） [in:1]

输出去向：飞机运动判定（Aircraft_Moving） [out:1] → 运动时施加滚阻（Apply_Rolling_Only_While_Moving） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| const | P.stopSpeedThreshold_mps | 0.05 |
| relop | > | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. 运动时施加滚阻（Apply_Rolling_Only_While_Moving）（SID 299）

类型：乘除运算（`Product`）。按规则 2 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：飞机运动判定（Aircraft_Moving） [out:1] → 运动时施加滚阻（Apply_Rolling_Only_While_Moving） [in:2]；滚动阻力（Rolling_Force） [out:1] → 运动时施加滚阻（Apply_Rolling_Only_While_Moving） [in:1]

输出去向：运动时施加滚阻（Apply_Rolling_Only_While_Moving） [out:1] → 纵向合力（Sum_Longitudinal_Forces） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. 纵向质量倒数（Inverse_Mass_X）（SID 302）

类型：增益（`Gain`）。输出=输入×增益 1/P.mass_kg。用于单位换算或物理系数，不是独立状态。

输入来源：纵向合力（Sum_Longitudinal_Forces） [out:1] → 纵向质量倒数（Inverse_Mass_X） [in:1]

输出去向：纵向质量倒数（Inverse_Mass_X） [out:1] → 纵向速度（vx） [in:1]；纵向质量倒数（Inverse_Mass_X） [out:1] → 纵向加速度（ax_mps2） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.mass_kg | 0.05 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. 横向质量倒数（Inverse_Mass_Y）（SID 307）

类型：增益（`Gain`）。输出=输入×增益 1/P.mass_kg。用于单位换算或物理系数，不是独立状态。

输入来源：横向合力（Sum_Lateral_Forces） [out:1] → 横向质量倒数（Inverse_Mass_Y） [in:1]

输出去向：横向质量倒数（Inverse_Mass_Y） [out:1] → 横向加速度（ay_mps2） [in:1]；横向质量倒数（Inverse_Mass_Y） [out:1] → 横向速度（vy） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.mass_kg | 0.05 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. 偏航惯量倒数（Inverse_Yaw_Inertia）（SID 312）

类型：增益（`Gain`）。输出=输入×增益 1/P.yawInertia_kgm2。用于单位换算或物理系数，不是独立状态。

输入来源：偏航净力矩（Sum_Yaw_Moments） [out:1] → 偏航惯量倒数（Inverse_Yaw_Inertia） [in:1]

输出去向：偏航惯量倒数（Inverse_Yaw_Inertia） [out:1] → 偏航角速度（yawRate） [in:1]；偏航惯量倒数（Inverse_Yaw_Inertia） [out:1] → 偏航角加速度（yawAccel_radps2） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.yawInertia_kgm2 | 0.5555555555555556 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. 横向阻尼力（Lateral_Damping）（SID 305）

类型：增益（`Gain`）。输出=输入×增益 P.lateralDamping_Nspm。用于单位换算或物理系数，不是独立状态。

输入来源：横向速度（vy） [out:1] → 横向阻尼力（Lateral_Damping） [in:1]

输出去向：横向阻尼力（Lateral_Damping） [out:1] → 横向合力（Sum_Lateral_Forces） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.lateralDamping_Nspm | 0.8 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. 纵向速度阻力（Longitudinal_Drag）（SID 300）

类型：增益（`Gain`）。输出=输入×增益 P.longitudinalViscous_Nspm。用于单位换算或物理系数，不是独立状态。

输入来源：纵向速度（vx） [out:1] → 纵向速度阻力（Longitudinal_Drag） [in:1]

输出去向：纵向速度阻力（Longitudinal_Drag） [out:1] → 纵向合力（Sum_Longitudinal_Forces） [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.longitudinalViscous_Nspm | 0.02 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. 滚动阻力（Rolling_Force）（SID 297）

类型：常量（`Constant`）。持续输出 -P.rollingResistanceCoeff*P.mass_kg*P.gravity_mps2；若表达式引用P，应修改参数函数并刷新本阶段START，而不是误改基础工作区。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：滚动阻力（Rolling_Force） [out:1] → 运动时施加滚阻（Apply_Rolling_Only_While_Moving） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Value | -P.rollingResistanceCoeff*P.mass_kg*P.gravity_mps2 | -2.3535959999999996 |
| SampleTime | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. 横向合力（Sum_Lateral_Forces）（SID 306）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：索横向力（cableForceY_N） [out:1] → 横向合力（Sum_Lateral_Forces） [in:1]；横向阻尼力（Lateral_Damping） [out:1] → 横向合力（Sum_Lateral_Forces） [in:2]

输出去向：横向合力（Sum_Lateral_Forces） [out:1] → 横向质量倒数（Inverse_Mass_Y） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. 纵向合力（Sum_Longitudinal_Forces）（SID 301）

类型：求和或求差（`Sum`）。按输入端口顺序执行 ++-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：索纵向力（cableForceX_N） [out:1] → 纵向合力（Sum_Longitudinal_Forces） [in:1]；运动时施加滚阻（Apply_Rolling_Only_While_Moving） [out:1] → 纵向合力（Sum_Longitudinal_Forces） [in:2]；纵向速度阻力（Longitudinal_Drag） [out:1] → 纵向合力（Sum_Longitudinal_Forces） [in:3]

输出去向：纵向合力（Sum_Longitudinal_Forces） [out:1] → 纵向质量倒数（Inverse_Mass_X） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | ++- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. 偏航净力矩（Sum_Yaw_Moments）（SID 311）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：偏航阻尼力矩（Yaw_Damping） [out:1] → 偏航净力矩（Sum_Yaw_Moments） [in:2]；偏航力矩（yawMoment_Nm） [out:1] → 偏航净力矩（Sum_Yaw_Moments） [in:1]

输出去向：偏航净力矩（Sum_Yaw_Moments） [out:1] → 偏航惯量倒数（Inverse_Yaw_Inertia） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. 偏航阻尼力矩（Yaw_Damping）（SID 310）

类型：增益（`Gain`）。输出=输入×增益 P.yawDamping_NmspRad。用于单位换算或物理系数，不是独立状态。

输入来源：偏航角速度（yawRate） [out:1] → 偏航阻尼力矩（Yaw_Damping） [in:1]

输出去向：偏航阻尼力矩（Yaw_Damping） [out:1] → 偏航净力矩（Sum_Yaw_Moments） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.yawDamping_NmspRad | 0.25 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 16. 偏航角（psi）（SID 314）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.initialYaw_rad。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：偏航角速度（yawRate） [out:1] → 偏航角（psi） [in:1]

输出去向：偏航角（psi） [out:1] → 偏航角（psi_rad） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.initialYaw_rad | 0.05235987755982989 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 17. 纵向速度（vx）（SID 303）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.initialSpeed_mps。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：纵向质量倒数（Inverse_Mass_X） [out:1] → 纵向速度（vx） [in:1]

输出去向：纵向速度（vx） [out:1] → 纵向速度阻力（Longitudinal_Drag） [in:1]；纵向速度（vx） [out:1] → 纵向位置（x） [in:1]；纵向速度（vx） [out:1] → 纵向速度（vx_mps） [in:1]；纵向速度（vx） [out:1] → 飞机运动判定（Aircraft_Moving） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.initialSpeed_mps | 20 |
| LowerSaturationLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. 横向速度（vy）（SID 308）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.initialLateralSpeed_mps。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：横向质量倒数（Inverse_Mass_Y） [out:1] → 横向速度（vy） [in:1]

输出去向：横向速度（vy） [out:1] → 横向位置（y） [in:1]；横向速度（vy） [out:1] → 横向阻尼力（Lateral_Damping） [in:1]；横向速度（vy） [out:1] → 横向速度（vy_mps） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.initialLateralSpeed_mps | 0 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. 纵向位置（x）（SID 304）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.initialCGX_m。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：纵向速度（vx） [out:1] → 纵向位置（x） [in:1]

输出去向：纵向位置（x） [out:1] → 纵向位置（x_m） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.initialCGX_m | 0.5991777208527442 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 20. 横向位置（y）（SID 309）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.initialLateralPosition_m。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：横向速度（vy） [out:1] → 横向位置（y） [in:1]

输出去向：横向位置（y） [out:1] → 横向位置（y_m） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.initialLateralPosition_m | 0.5 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 21. 偏航角速度（yawRate）（SID 313）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.initialYawRate_radps。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：偏航惯量倒数（Inverse_Yaw_Inertia） [out:1] → 偏航角速度（yawRate） [in:1]

输出去向：偏航角速度（yawRate） [out:1] → 偏航角（psi） [in:1]；偏航角速度（yawRate） [out:1] → 偏航阻尼力矩（Yaw_Damping） [in:1]；偏航角速度（yawRate） [out:1] → 偏航角速度（yawRate_radps） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.initialYawRate_radps | 0 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 22. 纵向位置（x_m）（SID 315）

类型：输出接口（`Outport`）。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：纵向位置（x） [out:1] → 纵向位置（x_m） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 23. 横向位置（y_m）（SID 316）

类型：输出接口（`Outport`）。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：横向位置（y） [out:1] → 横向位置（y_m） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 24. 纵向速度（vx_mps）（SID 317）

类型：输出接口（`Outport`）。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：纵向速度（vx） [out:1] → 纵向速度（vx_mps） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 25. 横向速度（vy_mps）（SID 318）

类型：输出接口（`Outport`）。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：横向速度（vy） [out:1] → 横向速度（vy_mps） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 26. 偏航角（psi_rad）（SID 319）

类型：输出接口（`Outport`）。本层输出接口，端口号 5；数值来自下面列出的上游块，供父层连接或记录。

输入来源：偏航角（psi） [out:1] → 偏航角（psi_rad） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 27. 偏航角速度（yawRate_radps）（SID 320）

类型：输出接口（`Outport`）。本层输出接口，端口号 6；数值来自下面列出的上游块，供父层连接或记录。

输入来源：偏航角速度（yawRate） [out:1] → 偏航角速度（yawRate_radps） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 28. 纵向加速度（ax_mps2）（SID 321）

类型：输出接口（`Outport`）。本层输出接口，端口号 7；数值来自下面列出的上游块，供父层连接或记录。

输入来源：纵向质量倒数（Inverse_Mass_X） [out:1] → 纵向加速度（ax_mps2） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 29. 横向加速度（ay_mps2）（SID 322）

类型：输出接口（`Outport`）。本层输出接口，端口号 8；数值来自下面列出的上游块，供父层连接或记录。

输入来源：横向质量倒数（Inverse_Mass_Y） [out:1] → 横向加速度（ay_mps2） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 30. 偏航角加速度（yawAccel_radps2）（SID 323）

类型：输出接口（`Outport`）。本层输出接口，端口号 9；数值来自下面列出的上游块，供父层连接或记录。

输入来源：偏航惯量倒数（Inverse_Yaw_Inertia） [out:1] → 偏航角加速度（yawAccel_radps2） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 9 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| 偏航角速度（yawRate） [out:1] | 偏航角（psi） [in:1] |
| 偏航角速度（yawRate） [out:1] | 偏航阻尼力矩（Yaw_Damping） [in:1] |
| 偏航角速度（yawRate） [out:1] | 偏航角速度（yawRate_radps） [in:1] |
| 偏航角（psi） [out:1] | 偏航角（psi_rad） [in:1] |
| 偏航阻尼力矩（Yaw_Damping） [out:1] | 偏航净力矩（Sum_Yaw_Moments） [in:2] |
| 纵向速度（vx） [out:1] | 纵向速度阻力（Longitudinal_Drag） [in:1] |
| 纵向速度（vx） [out:1] | 纵向位置（x） [in:1] |
| 纵向速度（vx） [out:1] | 纵向速度（vx_mps） [in:1] |
| 纵向速度（vx） [out:1] | 飞机运动判定（Aircraft_Moving） [in:1] |
| 飞机运动判定（Aircraft_Moving） [out:1] | 运动时施加滚阻（Apply_Rolling_Only_While_Moving） [in:2] |
| 滚动阻力（Rolling_Force） [out:1] | 运动时施加滚阻（Apply_Rolling_Only_While_Moving） [in:1] |
| 纵向合力（Sum_Longitudinal_Forces） [out:1] | 纵向质量倒数（Inverse_Mass_X） [in:1] |
| 横向合力（Sum_Lateral_Forces） [out:1] | 横向质量倒数（Inverse_Mass_Y） [in:1] |
| 偏航力矩（yawMoment_Nm） [out:1] | 偏航净力矩（Sum_Yaw_Moments） [in:1] |
| 横向速度（vy） [out:1] | 横向位置（y） [in:1] |
| 横向速度（vy） [out:1] | 横向阻尼力（Lateral_Damping） [in:1] |
| 横向速度（vy） [out:1] | 横向速度（vy_mps） [in:1] |
| 纵向质量倒数（Inverse_Mass_X） [out:1] | 纵向速度（vx） [in:1] |
| 纵向质量倒数（Inverse_Mass_X） [out:1] | 纵向加速度（ax_mps2） [in:1] |
| 纵向位置（x） [out:1] | 纵向位置（x_m） [in:1] |
| 横向位置（y） [out:1] | 横向位置（y_m） [in:1] |
| 索横向力（cableForceY_N） [out:1] | 横向合力（Sum_Lateral_Forces） [in:1] |
| 横向阻尼力（Lateral_Damping） [out:1] | 横向合力（Sum_Lateral_Forces） [in:2] |
| 偏航净力矩（Sum_Yaw_Moments） [out:1] | 偏航惯量倒数（Inverse_Yaw_Inertia） [in:1] |
| 索纵向力（cableForceX_N） [out:1] | 纵向合力（Sum_Longitudinal_Forces） [in:1] |
| 运动时施加滚阻（Apply_Rolling_Only_While_Moving） [out:1] | 纵向合力（Sum_Longitudinal_Forces） [in:2] |
| 纵向速度阻力（Longitudinal_Drag） [out:1] | 纵向合力（Sum_Longitudinal_Forces） [in:3] |
| 偏航惯量倒数（Inverse_Yaw_Inertia） [out:1] | 偏航角速度（yawRate） [in:1] |
| 偏航惯量倒数（Inverse_Yaw_Inertia） [out:1] | 偏航角加速度（yawAccel_radps2） [in:1] |
| 横向质量倒数（Inverse_Mass_Y） [out:1] | 横向加速度（ay_mps2） [in:1] |
| 横向质量倒数（Inverse_Mass_Y） [out:1] | 横向速度（vy） [in:1] |

## 8. 运行时怎样判断自己看懂了

同时看Fx、ax、纵向速度（vx）、纵向位置（x）；力变化应先体现在加速度，再影响速度和位移。停车后要分清积分下限与加速度原始输出。

建议一次只在软件副本改变一个参数：只增大质量而保持力不变时，加速度幅值应减小；不要同时改变控制器参数来混淆原因。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
