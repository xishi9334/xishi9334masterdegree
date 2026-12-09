# 参考生成与速度控制（Reference_Controller）：速度包线、几何前馈与卷筒速度反馈

对应模型：`EM_Arresting_PID.slx`；层级：`EM_Arresting_PID/Reference_Controller`。中文名称、配图和模块连接说明于2026-11-18同步更新，参数值已与当前模型核对。本页原参数快照依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/EM_Arresting_PID_3.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

位置先归一化为剩余距离，经限幅、平方根和初速增益形成飞机参考速度；几何比例将它转成索放出速度，除卷筒半径得到卷筒参考转速。参考加速度和正则化位置进入前馈；转速误差形成PI反馈，PID版本另对实测转速作带滤波微分。释放逻辑与转矩限幅决定最终命令。

```text
Tcmd=Tff+Kp(ωref−ω)+Ki·积分误差；PID另含−Kd·N·s/(s+N)·ω。正负转矩约束以本页实际值为准，02与04不能直接套用。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 本模块与上层其他部件的实际连接

下面按父层模型中的实际连线列出接口，端口编号用于和模型核对。

| 来源部件 | 输出口 | 接收部件 | 输入口 |
|---|---:|---|---:|
| 参考生成与速度控制 | 5 | 反馈力矩 | 1 |
| 参考生成与速度控制 | 4 | 前馈力矩 | 1 |
| 参考生成与速度控制 | 6 | 参考卷筒角速度 | 1 |
| 参考生成与速度控制 | 3 | 参考纵向速度 | 1 |
| 参考生成与速度控制 | 2 | 一维拦阻动力学 | 2 |
| 参考生成与速度控制 | 1 | 一维拦阻动力学 | 1 |
| 参考生成与速度控制 | 1 | 制动力矩 | 1 |
| 一维拦阻动力学 | 5 | 参考生成与速度控制 | 4 |
| 一维拦阻动力学 | 4 | 参考生成与速度控制 | 3 |
| 一维拦阻动力学 | 2 | 参考生成与速度控制 | 2 |
| 一维拦阻动力学 | 1 | 参考生成与速度控制 | 1 |

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | 纵向位置（x） | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | 飞机纵向速度（Va） | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | 卷筒角速度（omega） | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | 索路几何伸长（xi） | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | 命令力矩（Tcmd） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | 索路长度变化率（xiDot） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | 参考纵向速度（VaRef） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | 前馈力矩（Tff） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 5 | 反馈力矩（Tfb） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 6 | 参考卷筒角速度（omegaRef） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.FH` | 0 | 作用于纵向的其他合力，单位N；02忽略该项，04用负值近似滚动阻力。 |
| `P.JDrum` | 1450 | 卷筒及传动折算惯量，单位kg·m²；显著影响接索瞬间的放索响应。 |
| `P.Lo` | 15 | 左右导向点间距的一半，单位m；决定索夹角与横向控制能力。 |
| `P.Ma` | 24000 | 无人机质量，单位kg；在动力学中把合力换算为加速度。 |
| `P.V0` | 80 | 接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。 |
| `P.pidDerivativeFilter` | 20 | 微分滤波器的角频率尺度，单位rad/s；限制高频微分放大。 |
| `P.pidKd` | 25 | 实测卷筒速度微分反馈增益；仅用于带滤波的PID模型。 |
| `P.pidKi` | 7000 | 卷筒速度反馈积分增益；使角速度误差积累后修正转矩。 |
| `P.pidKp` | 14000 | 卷筒角速度反馈的比例增益；将角速度误差转成控制转矩。 |
| `P.rDrum` | 0.75 | 卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。 |
| `P.referenceAccel` | -26.666666666666668 | 参考纵向加速度，单位m/s²；负值表示减速。 |
| `P.releaseDistance` | 8 | 末段制动释放的距离尺度，单位m。 |
| `P.releaseMinimum` | 0.95 | 距离释放系数的最小值；04取1表示不因距离而削弱制动。 |
| `P.stopReleaseSpeed` | 12 | 接近停车时释放制动或清零命令的速度尺度，单位m/s；不同模型的处理方式见相应函数。 |
| `P.torqueMax` | 150000 | 理想转矩源的上下边界，单位N·m；04上限为0以禁止辅助放索的正转矩。 |
| `P.torqueMin` | -650000 | 理想转矩源的上下边界，单位N·m；04上限为0以禁止辅助放索的正转矩。 |
| `P.xFinal` | 120 | 参考停车距离，单位m；用于距离速度包线和名义减速度计算。 |
| `P.xRegularization` | 12 | 前馈公式的小位移正则化尺度，单位m；避免接索位置为0时出现1/x奇异。 |

[完整参数矩阵快照](Reference_Controller_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. 纵向位置（x）（SID 4）

类型：输入接口（`Inport`）。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：纵向位置（x） [out:1] → 剩余停车比例（Remaining_To_Stop） [in:1]；纵向位置（x） [out:1] → 索路几何投影比（Geometry_Ratio） [in:1]；纵向位置（x） [out:1] → 行程归一化（Normalize_Distance） [in:1]；纵向位置（x） [out:1] → 打包加速度计算输入（Acceleration_Inputs） [in:1]；纵向位置（x） [out:1] → 位置正则化（Regularize_Position） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. 飞机纵向速度（Va）（SID 5）

类型：输入接口（`Inport`）。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：飞机纵向速度（Va） [out:1] → 测量速度预留端接（Measured_Speed_Reserved） [in:1]；飞机纵向速度（Va） [out:1] → 停车速度归一化（Stop_Speed_Normalization） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. 卷筒角速度（omega）（SID 6）

类型：输入接口（`Inport`）。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：卷筒角速度（omega） [out:1] → 卷筒速度误差（Speed_Error） [in:2]；卷筒角速度（omega） [out:1] → 测量转速滤波微分（Filtered_Derivative_Torque） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. 索路几何伸长（xi）（SID 7）

类型：输入接口（`Inport`）。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：索路几何伸长（xi） [out:1] → 积分力矩（Integral_Torque） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. 打包加速度计算输入（Acceleration_Inputs）（SID 48）

类型：信号打包（`Mux`）。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：纵向位置（x） [out:1] → 打包加速度计算输入（Acceleration_Inputs） [in:1]；初始速度（Initial_Speed） [out:1] → 打包加速度计算输入（Acceleration_Inputs） [in:2]

输出去向：打包加速度计算输入（Acceleration_Inputs） [out:1] → 参考放索加速度（Reference_Payout_Accel） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. 限幅前命令力矩（Commanded_Torque）（SID 53）

类型：求和或求差（`Sum`）。按输入端口顺序执行 ++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：反馈力矩（Feedback_Torque） [out:1] → 限幅前命令力矩（Commanded_Torque） [in:2]；论文前馈力矩（Paper_Feedforward） [out:1] → 限幅前命令力矩（Commanded_Torque） [in:1]

输出去向：限幅前命令力矩（Commanded_Torque） [out:1] → 制动力矩限幅（Torque_Limits） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | ++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. 距离释放门控（Distance_Release_Gate）（SID 99）

类型：求和或求差（`Sum`）。按输入端口顺序执行 ++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：最低制动门控（Minimum_Braking_Gate） [out:1] → 距离释放门控（Distance_Release_Gate） [in:2]；释放区间比例（Release_Range） [out:1] → 距离释放门控（Distance_Release_Gate） [in:1]

输出去向：距离释放门控（Distance_Release_Gate） [out:1] → 制动释放渐变（Release_Blend） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | ++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. 反馈力矩（Feedback_Torque）（SID 47）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：比例力矩（Proportional_Torque） [out:1] → 反馈力矩（Feedback_Torque） [in:1]；积分力矩（Integral_Torque） [out:1] → 反馈力矩（Feedback_Torque） [in:2]；测量转速滤波微分（Filtered_Derivative_Torque） [out:1] → 反馈力矩（Feedback_Torque） [in:3]

输出去向：反馈力矩（Feedback_Torque） [out:1] → 限幅前命令力矩（Commanded_Torque） [in:2]；反馈力矩（Feedback_Torque） [out:1] → 反馈力矩（Tfb） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. 打包前馈计算输入（Feedforward_Inputs）（SID 51）

类型：信号打包（`Mux`）。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：位置正则化（Regularize_Position） [out:1] → 打包前馈计算输入（Feedforward_Inputs） [in:1]；参考卷筒角加速度（Reference_Drum_Accel） [out:1] → 打包前馈计算输入（Feedforward_Inputs） [in:2]

输出去向：打包前馈计算输入（Feedforward_Inputs） [out:1] → 论文前馈力矩（Paper_Feedforward） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. 测量转速滤波微分（Filtered_Derivative_Torque）（SID 102）

类型：传递函数（`TransferFcn`）。传递函数分子 [-P.pidKd*P.pidDerivativeFilter 0]，分母 [1 P.pidDerivativeFilter]；用于低通、执行器动态或模态，分母时间常数决定响应快慢。

输入来源：卷筒角速度（omega） [out:1] → 测量转速滤波微分（Filtered_Derivative_Torque） [in:1]

输出去向：测量转速滤波微分（Filtered_Derivative_Torque） [out:1] → 反馈力矩（Feedback_Torque） [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Numerator | [-P.pidKd*P.pidDerivativeFilter 0] | [-500,0] |
| Denominator | [1 P.pidDerivativeFilter] | [1,20] |

### 11. 索路几何投影比（Geometry_Ratio）（SID 41）

类型：公式计算（`Fcn`）。按表达式 u/sqrt(u^2+P.Lo^2) 直接计算；u(1)、u(2)等顺序由上游Mux端口决定，下面的接线表用于展开这些输入。

输入来源：纵向位置（x） [out:1] → 索路几何投影比（Geometry_Ratio） [in:1]

输出去向：索路几何投影比（Geometry_Ratio） [out:1] → 参考放索速度（Reference_Payout_Speed） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Expr | u/sqrt(u^2+P.Lo^2) | 运行时表达式，输入到来后才计算 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. 初始速度（Initial_Speed）（SID 40）

类型：增益（`Gain`）。输出=输入×增益 P.V0。用于单位换算或物理系数，不是独立状态。

输入来源：速度参考开方（Sqrt_Reference） [out:1] → 初始速度（Initial_Speed） [in:1]

输出去向：初始速度（Initial_Speed） [out:1] → 打包加速度计算输入（Acceleration_Inputs） [in:2]；初始速度（Initial_Speed） [out:1] → 参考纵向速度（VaRef） [in:1]；初始速度（Initial_Speed） [out:1] → 参考放索速度（Reference_Payout_Speed） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.V0 | 80 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. 积分力矩（Integral_Torque）（SID 46）

类型：增益（`Gain`）。输出=输入×增益 P.pidKi。用于单位换算或物理系数，不是独立状态。

输入来源：索路几何伸长（xi） [out:1] → 积分力矩（Integral_Torque） [in:1]

输出去向：积分力矩（Integral_Torque） [out:1] → 反馈力矩（Feedback_Torque） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.pidKi | 7000 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. 速度包线平方项限幅（Limit_Reference_Square）（SID 55）

类型：限幅（`Saturate`）。把输入裁剪至[0,1]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：剩余距离（Remaining_Distance） [out:1] → 速度包线平方项限幅（Limit_Reference_Square） [in:1]

输出去向：速度包线平方项限幅（Limit_Reference_Square） [out:1] → 速度参考开方（Sqrt_Reference） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperLimit | 1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. 测量速度预留端接（Measured_Speed_Reserved）（SID 54）

类型：未用输出端接（`Terminator`）。显式端接当前不使用的输出，既不反馈也不保存该信号；需区分其他日志是否另外保存了同一量。

输入来源：飞机纵向速度（Va） [out:1] → 测量速度预留端接（Measured_Speed_Reserved） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

### 16. 最低制动门控（Minimum_Braking_Gate）（SID 98）

类型：常量（`Constant`）。持续输出 P.releaseMinimum；若表达式引用P，应修改参数函数并刷新本阶段START，而不是误改基础工作区。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：最低制动门控（Minimum_Braking_Gate） [out:1] → 距离释放门控（Distance_Release_Gate） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Value | P.releaseMinimum | 0.95 |
| SampleTime | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 17. 行程归一化（Normalize_Distance）（SID 37）

类型：增益（`Gain`）。输出=输入×增益 1/P.xFinal。用于单位换算或物理系数，不是独立状态。

输入来源：纵向位置（x） [out:1] → 行程归一化（Normalize_Distance） [in:1]

输出去向：行程归一化（Normalize_Distance） [out:1] → 剩余距离（Remaining_Distance） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.xFinal | 0.008333333333333333 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. 常数一（One）（SID 36）

类型：常量（`Constant`）。持续输出 1；若表达式引用P，应修改参数函数并刷新本阶段START，而不是误改基础工作区。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：常数一（One） [out:1] → 剩余距离（Remaining_Distance） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Value | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. 论文前馈力矩（Paper_Feedforward）（SID 52）

类型：公式计算（`Fcn`）。按表达式 0.5*(P.Ma*P.referenceAccel-P.FH)*sqrt(1+(P.Lo/u(1))^2)*P.rDrum+P.JDrum*u(2) 直接计算；u(1)、u(2)等顺序由上游Mux端口决定，下面的接线表用于展开这些输入。

输入来源：打包前馈计算输入（Feedforward_Inputs） [out:1] → 论文前馈力矩（Paper_Feedforward） [in:1]

输出去向：论文前馈力矩（Paper_Feedforward） [out:1] → 限幅前命令力矩（Commanded_Torque） [in:1]；论文前馈力矩（Paper_Feedforward） [out:1] → 前馈力矩（Tff） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Expr | 0.5*(P.Ma*P.referenceAccel-P.FH)*sqrt(1+(P.Lo/u(1))^2)*P.rDrum+P.JDrum*u(2) | 运行时表达式，输入到来后才计算 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 20. 比例力矩（Proportional_Torque）（SID 45）

类型：增益（`Gain`）。输出=输入×增益 P.pidKp。用于单位换算或物理系数，不是独立状态。

输入来源：卷筒速度误差（Speed_Error） [out:1] → 比例力矩（Proportional_Torque） [in:1]

输出去向：比例力矩（Proportional_Torque） [out:1] → 反馈力矩（Feedback_Torque） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.pidKp | 14000 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 21. 参考卷筒角加速度（Reference_Drum_Accel）（SID 50）

类型：增益（`Gain`）。输出=输入×增益 1/P.rDrum。用于单位换算或物理系数，不是独立状态。

输入来源：参考放索加速度（Reference_Payout_Accel） [out:1] → 参考卷筒角加速度（Reference_Drum_Accel） [in:1]

输出去向：参考卷筒角加速度（Reference_Drum_Accel） [out:1] → 打包前馈计算输入（Feedforward_Inputs） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.rDrum | 1.3333333333333333 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 22. 参考卷筒角速度（Reference_Drum_Speed）（SID 43）

类型：增益（`Gain`）。输出=输入×增益 1/P.rDrum。用于单位换算或物理系数，不是独立状态。

输入来源：参考放索速度（Reference_Payout_Speed） [out:1] → 参考卷筒角速度（Reference_Drum_Speed） [in:1]

输出去向：参考卷筒角速度（Reference_Drum_Speed） [out:1] → 卷筒速度误差（Speed_Error） [in:1]；参考卷筒角速度（Reference_Drum_Speed） [out:1] → 参考卷筒角速度（omegaRef） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.rDrum | 1.3333333333333333 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 23. 参考放索加速度（Reference_Payout_Accel）（SID 49）

类型：公式计算（`Fcn`）。按表达式 u(1)/sqrt(u(1)^2+P.Lo^2)*P.referenceAccel+u(2)^2*P.Lo^2/(u(1)^2+P.Lo^2)^(3/2) 直接计算；u(1)、u(2)等顺序由上游Mux端口决定，下面的接线表用于展开这些输入。

输入来源：打包加速度计算输入（Acceleration_Inputs） [out:1] → 参考放索加速度（Reference_Payout_Accel） [in:1]

输出去向：参考放索加速度（Reference_Payout_Accel） [out:1] → 参考卷筒角加速度（Reference_Drum_Accel） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Expr | u(1)/sqrt(u(1)^2+P.Lo^2)*P.referenceAccel+u(2)^2*P.Lo^2/(u(1)^2+P.Lo^2)^(3/2) | 运行时表达式，输入到来后才计算 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 24. 参考放索速度（Reference_Payout_Speed）（SID 42）

类型：乘除运算（`Product`）。按规则 2 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：初始速度（Initial_Speed） [out:1] → 参考放索速度（Reference_Payout_Speed） [in:2]；索路几何投影比（Geometry_Ratio） [out:1] → 参考放索速度（Reference_Payout_Speed） [in:1]

输出去向：参考放索速度（Reference_Payout_Speed） [out:1] → 参考卷筒角速度（Reference_Drum_Speed） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 25. 位置正则化（Regularize_Position）（SID 56）

类型：限幅（`Saturate`）。把输入裁剪至[P.xRegularization,inf]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：纵向位置（x） [out:1] → 位置正则化（Regularize_Position） [in:1]

输出去向：位置正则化（Regularize_Position） [out:1] → 打包前馈计算输入（Feedforward_Inputs） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | P.xRegularization | 12 |
| UpperLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 26. 制动释放渐变（Release_Blend）（SID 96）

类型：乘除运算（`Product`）。按规则 *** 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：停车释放门控（Stopped_Release_Gate） [out:1] → 制动释放渐变（Release_Blend） [in:3]；距离释放门控（Distance_Release_Gate） [out:1] → 制动释放渐变（Release_Blend） [in:2]；制动力矩限幅（Torque_Limits） [out:1] → 制动释放渐变（Release_Blend） [in:1]

输出去向：制动释放渐变（Release_Blend） [out:1] → 命令力矩（Tcmd） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | *** | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 27. 释放量归一化（Release_Normalization）（SID 94）

类型：增益（`Gain`）。输出=输入×增益 1/P.releaseDistance。用于单位换算或物理系数，不是独立状态。

输入来源：剩余停车比例（Remaining_To_Stop） [out:1] → 释放量归一化（Release_Normalization） [in:1]

输出去向：释放量归一化（Release_Normalization） [out:1] → 停车释放门控（Stop_Release_Gate） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.releaseDistance | 0.125 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 28. 释放区间比例（Release_Range）（SID 97）

类型：增益（`Gain`）。输出=输入×增益 1-P.releaseMinimum。用于单位换算或物理系数，不是独立状态。

输入来源：停车释放门控（Stop_Release_Gate） [out:1] → 释放区间比例（Release_Range） [in:1]

输出去向：释放区间比例（Release_Range） [out:1] → 距离释放门控（Distance_Release_Gate） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1-P.releaseMinimum | 0.050000000000000044 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 29. 剩余距离（Remaining_Distance）（SID 38）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：常数一（One） [out:1] → 剩余距离（Remaining_Distance） [in:1]；行程归一化（Normalize_Distance） [out:1] → 剩余距离（Remaining_Distance） [in:2]

输出去向：剩余距离（Remaining_Distance） [out:1] → 速度包线平方项限幅（Limit_Reference_Square） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 30. 剩余停车比例（Remaining_To_Stop）（SID 93）

类型：公式计算（`Fcn`）。按表达式 P.xFinal-u 直接计算；u(1)、u(2)等顺序由上游Mux端口决定，下面的接线表用于展开这些输入。

输入来源：纵向位置（x） [out:1] → 剩余停车比例（Remaining_To_Stop） [in:1]

输出去向：剩余停车比例（Remaining_To_Stop） [out:1] → 释放量归一化（Release_Normalization） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Expr | P.xFinal-u | 运行时表达式，输入到来后才计算 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 31. 卷筒速度误差（Speed_Error）（SID 44）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：参考卷筒角速度（Reference_Drum_Speed） [out:1] → 卷筒速度误差（Speed_Error） [in:1]；卷筒角速度（omega） [out:1] → 卷筒速度误差（Speed_Error） [in:2]

输出去向：卷筒速度误差（Speed_Error） [out:1] → 索路长度变化率（xiDot） [in:1]；卷筒速度误差（Speed_Error） [out:1] → 比例力矩（Proportional_Torque） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 32. 速度参考开方（Sqrt_Reference）（SID 39）

类型：数学运算（`Math`）。执行数学运算 sqrt；检查根号、平方等输入范围及量纲。

输入来源：速度包线平方项限幅（Limit_Reference_Square） [out:1] → 速度参考开方（Sqrt_Reference） [in:1]

输出去向：速度参考开方（Sqrt_Reference） [out:1] → 初始速度（Initial_Speed） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Operator | sqrt | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 33. 停车释放门控（Stop_Release_Gate）（SID 95）

类型：限幅（`Saturate`）。把输入裁剪至[0,1]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：释放量归一化（Release_Normalization） [out:1] → 停车释放门控（Stop_Release_Gate） [in:1]

输出去向：停车释放门控（Stop_Release_Gate） [out:1] → 释放区间比例（Release_Range） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperLimit | 1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 34. 停车速度归一化（Stop_Speed_Normalization）（SID 100）

类型：增益（`Gain`）。输出=输入×增益 1/P.stopReleaseSpeed。用于单位换算或物理系数，不是独立状态。

输入来源：飞机纵向速度（Va） [out:1] → 停车速度归一化（Stop_Speed_Normalization） [in:1]

输出去向：停车速度归一化（Stop_Speed_Normalization） [out:1] → 停车释放门控（Stopped_Release_Gate） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.stopReleaseSpeed | 0.08333333333333333 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 35. 停车释放门控（Stopped_Release_Gate）（SID 101）

类型：限幅（`Saturate`）。把输入裁剪至[0,1]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：停车速度归一化（Stop_Speed_Normalization） [out:1] → 停车释放门控（Stopped_Release_Gate） [in:1]

输出去向：停车释放门控（Stopped_Release_Gate） [out:1] → 制动释放渐变（Release_Blend） [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperLimit | 1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 36. 制动力矩限幅（Torque_Limits）（SID 57）

类型：限幅（`Saturate`）。把输入裁剪至[P.torqueMin,P.torqueMax]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：限幅前命令力矩（Commanded_Torque） [out:1] → 制动力矩限幅（Torque_Limits） [in:1]

输出去向：制动力矩限幅（Torque_Limits） [out:1] → 制动释放渐变（Release_Blend） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | P.torqueMin | -650000 |
| UpperLimit | P.torqueMax | 150000 |

### 37. 命令力矩（Tcmd）（SID 8）

类型：输出接口（`Outport`）。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：制动释放渐变（Release_Blend） [out:1] → 命令力矩（Tcmd） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 38. 索路长度变化率（xiDot）（SID 9）

类型：输出接口（`Outport`）。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：卷筒速度误差（Speed_Error） [out:1] → 索路长度变化率（xiDot） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 39. 参考纵向速度（VaRef）（SID 10）

类型：输出接口（`Outport`）。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：初始速度（Initial_Speed） [out:1] → 参考纵向速度（VaRef） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 40. 前馈力矩（Tff）（SID 11）

类型：输出接口（`Outport`）。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：论文前馈力矩（Paper_Feedforward） [out:1] → 前馈力矩（Tff） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 41. 反馈力矩（Tfb）（SID 12）

类型：输出接口（`Outport`）。本层输出接口，端口号 5；数值来自下面列出的上游块，供父层连接或记录。

输入来源：反馈力矩（Feedback_Torque） [out:1] → 反馈力矩（Tfb） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 42. 参考卷筒角速度（omegaRef）（SID 13）

类型：输出接口（`Outport`）。本层输出接口，端口号 6；数值来自下面列出的上游块，供父层连接或记录。

输入来源：参考卷筒角速度（Reference_Drum_Speed） [out:1] → 参考卷筒角速度（omegaRef） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| 停车释放门控（Stopped_Release_Gate） [out:1] | 制动释放渐变（Release_Blend） [in:3] |
| 停车速度归一化（Stop_Speed_Normalization） [out:1] | 停车释放门控（Stopped_Release_Gate） [in:1] |
| 距离释放门控（Distance_Release_Gate） [out:1] | 制动释放渐变（Release_Blend） [in:2] |
| 最低制动门控（Minimum_Braking_Gate） [out:1] | 距离释放门控（Distance_Release_Gate） [in:2] |
| 释放区间比例（Release_Range） [out:1] | 距离释放门控（Distance_Release_Gate） [in:1] |
| 停车释放门控（Stop_Release_Gate） [out:1] | 释放区间比例（Release_Range） [in:1] |
| 限幅前命令力矩（Commanded_Torque） [out:1] | 制动力矩限幅（Torque_Limits） [in:1] |
| 位置正则化（Regularize_Position） [out:1] | 打包前馈计算输入（Feedforward_Inputs） [in:1] |
| 速度包线平方项限幅（Limit_Reference_Square） [out:1] | 速度参考开方（Sqrt_Reference） [in:1] |
| 剩余距离（Remaining_Distance） [out:1] | 速度包线平方项限幅（Limit_Reference_Square） [in:1] |
| 纵向位置（x） [out:1] | 剩余停车比例（Remaining_To_Stop） [in:1] |
| 纵向位置（x） [out:1] | 索路几何投影比（Geometry_Ratio） [in:1] |
| 纵向位置（x） [out:1] | 行程归一化（Normalize_Distance） [in:1] |
| 纵向位置（x） [out:1] | 打包加速度计算输入（Acceleration_Inputs） [in:1] |
| 纵向位置（x） [out:1] | 位置正则化（Regularize_Position） [in:1] |
| 常数一（One） [out:1] | 剩余距离（Remaining_Distance） [in:1] |
| 行程归一化（Normalize_Distance） [out:1] | 剩余距离（Remaining_Distance） [in:2] |
| 速度参考开方（Sqrt_Reference） [out:1] | 初始速度（Initial_Speed） [in:1] |
| 初始速度（Initial_Speed） [out:1] | 打包加速度计算输入（Acceleration_Inputs） [in:2] |
| 初始速度（Initial_Speed） [out:1] | 参考纵向速度（VaRef） [in:1] |
| 初始速度（Initial_Speed） [out:1] | 参考放索速度（Reference_Payout_Speed） [in:2] |
| 索路几何投影比（Geometry_Ratio） [out:1] | 参考放索速度（Reference_Payout_Speed） [in:1] |
| 参考放索速度（Reference_Payout_Speed） [out:1] | 参考卷筒角速度（Reference_Drum_Speed） [in:1] |
| 参考卷筒角速度（Reference_Drum_Speed） [out:1] | 卷筒速度误差（Speed_Error） [in:1] |
| 参考卷筒角速度（Reference_Drum_Speed） [out:1] | 参考卷筒角速度（omegaRef） [in:1] |
| 索路几何伸长（xi） [out:1] | 积分力矩（Integral_Torque） [in:1] |
| 比例力矩（Proportional_Torque） [out:1] | 反馈力矩（Feedback_Torque） [in:1] |
| 积分力矩（Integral_Torque） [out:1] | 反馈力矩（Feedback_Torque） [in:2] |
| 反馈力矩（Feedback_Torque） [out:1] | 限幅前命令力矩（Commanded_Torque） [in:2] |
| 反馈力矩（Feedback_Torque） [out:1] | 反馈力矩（Tfb） [in:1] |
| 打包加速度计算输入（Acceleration_Inputs） [out:1] | 参考放索加速度（Reference_Payout_Accel） [in:1] |
| 参考放索加速度（Reference_Payout_Accel） [out:1] | 参考卷筒角加速度（Reference_Drum_Accel） [in:1] |
| 参考卷筒角加速度（Reference_Drum_Accel） [out:1] | 打包前馈计算输入（Feedforward_Inputs） [in:2] |
| 打包前馈计算输入（Feedforward_Inputs） [out:1] | 论文前馈力矩（Paper_Feedforward） [in:1] |
| 论文前馈力矩（Paper_Feedforward） [out:1] | 限幅前命令力矩（Commanded_Torque） [in:1] |
| 论文前馈力矩（Paper_Feedforward） [out:1] | 前馈力矩（Tff） [in:1] |
| 飞机纵向速度（Va） [out:1] | 测量速度预留端接（Measured_Speed_Reserved） [in:1] |
| 飞机纵向速度（Va） [out:1] | 停车速度归一化（Stop_Speed_Normalization） [in:1] |
| 剩余停车比例（Remaining_To_Stop） [out:1] | 释放量归一化（Release_Normalization） [in:1] |
| 释放量归一化（Release_Normalization） [out:1] | 停车释放门控（Stop_Release_Gate） [in:1] |
| 制动力矩限幅（Torque_Limits） [out:1] | 制动释放渐变（Release_Blend） [in:1] |
| 制动释放渐变（Release_Blend） [out:1] | 命令力矩（Tcmd） [in:1] |
| 卷筒速度误差（Speed_Error） [out:1] | 索路长度变化率（xiDot） [in:1] |
| 卷筒速度误差（Speed_Error） [out:1] | 比例力矩（Proportional_Torque） [in:1] |
| 测量转速滤波微分（Filtered_Derivative_Torque） [out:1] | 反馈力矩（Feedback_Torque） [in:3] |
| 卷筒角速度（omega） [out:1] | 卷筒速度误差（Speed_Error） [in:2] |
| 卷筒角速度（omega） [out:1] | 测量转速滤波微分（Filtered_Derivative_Torque） [in:1] |

## 8. 运行时怎样判断自己看懂了

分别观察前馈力矩（Tff）、反馈力矩（Tfb）、限幅前命令、命令力矩（Tcmd）与积分状态。前馈承担名义负载，反馈修正误差；参考速度不等于实际停车条件。

建议一次只在软件副本改变一个参数：PI与PID使用同一物理对象比较，观察微分支路的输入是测量转速还是误差，避免参考突变导致微分冲击。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
