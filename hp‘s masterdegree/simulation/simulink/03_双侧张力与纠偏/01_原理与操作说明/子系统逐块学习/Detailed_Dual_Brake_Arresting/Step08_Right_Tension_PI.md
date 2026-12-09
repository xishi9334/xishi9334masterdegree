# 右侧张力PI控制（Step08_Right_Tension_PI）：张力误差经过前馈PI变成电流

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step08_Right_Tension_PI`。中文名称、配图和模块连接说明于2026-11-18同步更新，参数值已与当前模型核对。本页原参数快照依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_9.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

参考减滤波测量得到误差；比例支路立即响应，积分支路累积误差；参考张力另经半径、转矩电流系数和效率换算成前馈电流。三项求和后限幅。饱和后“限幅输出减未限幅输出”经反算增益反馈积分输入，积分器本身另有限幅。

```text
Iraw=Iff+Kp·e+z；Iff=Tref·r/(Kτ·η)；z[k+1]=限幅(z[k]+Ts·(Ki·e+Kaw·(Isat−Iraw)))。具体离散积分方法以块参数为准。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 本模块与上层其他部件的实际连接

下面按父层模型中的实际连线列出接口，端口编号用于和模型核对。

| 来源部件 | 输出口 | 接收部件 | 输入口 |
|---|---:|---|---:|
| 左右张力分配 | 2 | 右侧张力PI控制 | 1 |
| 传感器滤波与采样 | 2 | 右侧张力PI控制 | 2 |
| 右侧张力PI控制 | 1 | 控制模式选择 | 3 |

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | 张力参考（tensionReference_N） | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | 测量张力（tensionMeasured_N） | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | 电流命令（currentCommand_A） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.brakeTorqueConstant_NmPerA` | 7.5 | 转矩对电流的一阶比例系数，单位N·m/A；由参考额定点估算；右侧计算表达式在下一物理行继续。 |
| `P.controllerSampleTime_s` | 0.005 | 数字张力控制器采样周期，单位s；与物理积分步长不是同一概念。 |
| `P.currentCommandMax_A` | 0.4 | 每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。 |
| `P.currentCommandMin_A` | 0 | 每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。 |
| `P.drumRadius_m` | 0.1 | 卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。 |
| `P.tensionAntiWindupGain_pS` | 20 | 电流饱和反算增益，单位1/s；把饱和前后命令差反馈至积分器。 |
| `P.tensionIntegratorMax_A` | 0.4 | 张力控制器积分电流状态的边界，单位A。 |
| `P.tensionIntegratorMin_A` | -0.2 | 张力控制器积分电流状态的边界，单位A。 |
| `P.tensionKi_ApNs` | 0.012 | 张力PI积分增益，单位A/(N·s)；积累张力误差以减小稳态偏差。 |
| `P.tensionKp_ApN` | 0.0025 | 张力PI比例增益，单位A/N；将瞬时张力误差转成电流修正。 |
| `P.transmissionEfficiency` | 0.95 | 无量纲传动效率；用于张力前馈到制动电流的换算。 |

[完整参数矩阵快照](Step08_Right_Tension_PI_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. 张力参考（tensionReference_N）（SID 149）

类型：输入接口（`Inport`）。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：张力参考（tensionReference_N） [out:1] → 张力误差（Tension_Error） [in:1]；张力参考（tensionReference_N） [out:1] → 张力前馈电流（Torque_Feedforward） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. 测量张力（tensionMeasured_N）（SID 150）

类型：输入接口（`Inport`）。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：测量张力（tensionMeasured_N） [out:1] → 张力误差（Tension_Error） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. 抗饱和反算（Back_Calculation）（SID 160）

类型：增益（`Gain`）。输出=输入×增益 P.tensionAntiWindupGain_pS。用于单位换算或物理系数，不是独立状态。

输入来源：限幅前后电流差（Saturation_Difference） [out:1] → 抗饱和反算（Back_Calculation） [in:1]

输出去向：抗饱和反算（Back_Calculation） [out:1] → 积分器输入（Integrator_Input） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.tensionAntiWindupGain_pS | 20 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. 命令电流限幅（Current_Saturation）（SID 158）

类型：限幅（`Saturate`）。把输入裁剪至[P.currentCommandMin_A,P.currentCommandMax_A]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：限幅前电流（Unsaturated_Current） [out:1] → 命令电流限幅（Current_Saturation） [in:1]

输出去向：命令电流限幅（Current_Saturation） [out:1] → 电流命令（currentCommand_A） [in:1]；命令电流限幅（Current_Saturation） [out:1] → 限幅前后电流差（Saturation_Difference） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | P.currentCommandMin_A | 0 |
| UpperLimit | P.currentCommandMax_A | 0.4 |

### 05. 积分增益（Integral_Gain）（SID 153）

类型：增益（`Gain`）。输出=输入×增益 P.tensionKi_ApNs。用于单位换算或物理系数，不是独立状态。

输入来源：张力误差（Tension_Error） [out:1] → 积分增益（Integral_Gain） [in:1]

输出去向：积分增益（Integral_Gain） [out:1] → 积分器输入（Integrator_Input） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.tensionKi_ApNs | 0.012 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. 张力误差积分（Integrator）（SID 156）

类型：离散积分器（`DiscreteIntegrator`）。按采样周期 P.controllerSampleTime_s 累积输入；检查初值、积分方法和状态限幅，区别于连续积分器。

输入来源：积分器输入（Integrator_Input） [out:1] → 张力误差积分（Integrator） [in:1]

输出去向：张力误差积分（Integrator） [out:1] → 限幅前电流（Unsaturated_Current） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerSaturationLimit | P.tensionIntegratorMin_A | -0.2 |
| UpperSaturationLimit | P.tensionIntegratorMax_A | 0.4 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | P.controllerSampleTime_s | 0.005 |
| gainval | 1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. 积分器输入（Integrator_Input）（SID 155）

类型：求和或求差（`Sum`）。按输入端口顺序执行 ++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：积分增益（Integral_Gain） [out:1] → 积分器输入（Integrator_Input） [in:1]；抗饱和反算（Back_Calculation） [out:1] → 积分器输入（Integrator_Input） [in:2]

输出去向：积分器输入（Integrator_Input） [out:1] → 张力误差积分（Integrator） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | ++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. 比例电流（Proportional）（SID 152）

类型：增益（`Gain`）。输出=输入×增益 P.tensionKp_ApN。用于单位换算或物理系数，不是独立状态。

输入来源：张力误差（Tension_Error） [out:1] → 比例电流（Proportional） [in:1]

输出去向：比例电流（Proportional） [out:1] → 限幅前电流（Unsaturated_Current） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.tensionKp_ApN | 0.0025 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. 限幅前后电流差（Saturation_Difference）（SID 159）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：命令电流限幅（Current_Saturation） [out:1] → 限幅前后电流差（Saturation_Difference） [in:1]；限幅前电流（Unsaturated_Current） [out:1] → 限幅前后电流差（Saturation_Difference） [in:2]

输出去向：限幅前后电流差（Saturation_Difference） [out:1] → 抗饱和反算（Back_Calculation） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. 张力误差（Tension_Error）（SID 151）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：张力参考（tensionReference_N） [out:1] → 张力误差（Tension_Error） [in:1]；测量张力（tensionMeasured_N） [out:1] → 张力误差（Tension_Error） [in:2]

输出去向：张力误差（Tension_Error） [out:1] → 积分增益（Integral_Gain） [in:1]；张力误差（Tension_Error） [out:1] → 比例电流（Proportional） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. 张力前馈电流（Torque_Feedforward）（SID 154）

类型：增益（`Gain`）。输出=输入×增益 P.drumRadius_m/(P.brakeTorqueConstant_NmPerA*P.transmissionEfficiency)。用于单位换算或物理系数，不是独立状态。

输入来源：张力参考（tensionReference_N） [out:1] → 张力前馈电流（Torque_Feedforward） [in:1]

输出去向：张力前馈电流（Torque_Feedforward） [out:1] → 限幅前电流（Unsaturated_Current） [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.drumRadius_m/(P.brakeTorqueConstant_NmPerA*P.transmissionEfficiency) | 0.014035087719298246 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. 限幅前电流（Unsaturated_Current）（SID 157）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：比例电流（Proportional） [out:1] → 限幅前电流（Unsaturated_Current） [in:1]；张力前馈电流（Torque_Feedforward） [out:1] → 限幅前电流（Unsaturated_Current） [in:3]；张力误差积分（Integrator） [out:1] → 限幅前电流（Unsaturated_Current） [in:2]

输出去向：限幅前电流（Unsaturated_Current） [out:1] → 限幅前后电流差（Saturation_Difference） [in:2]；限幅前电流（Unsaturated_Current） [out:1] → 命令电流限幅（Current_Saturation） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. 电流命令（currentCommand_A）（SID 161）

类型：输出接口（`Outport`）。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：命令电流限幅（Current_Saturation） [out:1] → 电流命令（currentCommand_A） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| 张力参考（tensionReference_N） [out:1] | 张力误差（Tension_Error） [in:1] |
| 张力参考（tensionReference_N） [out:1] | 张力前馈电流（Torque_Feedforward） [in:1] |
| 命令电流限幅（Current_Saturation） [out:1] | 电流命令（currentCommand_A） [in:1] |
| 命令电流限幅（Current_Saturation） [out:1] | 限幅前后电流差（Saturation_Difference） [in:1] |
| 积分增益（Integral_Gain） [out:1] | 积分器输入（Integrator_Input） [in:1] |
| 抗饱和反算（Back_Calculation） [out:1] | 积分器输入（Integrator_Input） [in:2] |
| 张力误差（Tension_Error） [out:1] | 积分增益（Integral_Gain） [in:1] |
| 张力误差（Tension_Error） [out:1] | 比例电流（Proportional） [in:1] |
| 比例电流（Proportional） [out:1] | 限幅前电流（Unsaturated_Current） [in:1] |
| 积分器输入（Integrator_Input） [out:1] | 张力误差积分（Integrator） [in:1] |
| 测量张力（tensionMeasured_N） [out:1] | 张力误差（Tension_Error） [in:2] |
| 限幅前电流（Unsaturated_Current） [out:1] | 限幅前后电流差（Saturation_Difference） [in:2] |
| 限幅前电流（Unsaturated_Current） [out:1] | 命令电流限幅（Current_Saturation） [in:1] |
| 张力前馈电流（Torque_Feedforward） [out:1] | 限幅前电流（Unsaturated_Current） [in:3] |
| 限幅前后电流差（Saturation_Difference） [out:1] | 抗饱和反算（Back_Calculation） [in:1] |
| 张力误差积分（Integrator） [out:1] | 限幅前电流（Unsaturated_Current） [in:2] |

## 8. 运行时怎样判断自己看懂了

同时看张力误差（Tension_Error）、限幅前电流（Unsaturated_Current）、命令电流限幅（Current_Saturation）、张力误差积分（Integrator）。饱和后误差仍存在时，应检查积分是否继续顶在边界。

建议一次只在软件副本改变一个参数：在默认工况副本中短暂降低电流上限，观察饱和差值为负时积分增长受到抑制；完成后恢复参数。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。

## 9. 用默认参数手算一个瞬时控制点

假设本步Tref=20N、滤波测量为15N、旧积分电流为0，误差为5N。使用本页默认r=0.1m、Kτ=7.5Nm/A、eta=0.95，前馈为20×0.1/(7.5×0.95)=0.280702A；比例项为0.0025×5=0.0125A；本步未饱和命令约0.293202A，低于0.4A上限，因此饱和差为0。这是一个用于理解三个支路的计算点，不是默认轨迹的某个实测样本。下一步积分如何变化，还应按本块的实际积分方法与采样周期计算。
