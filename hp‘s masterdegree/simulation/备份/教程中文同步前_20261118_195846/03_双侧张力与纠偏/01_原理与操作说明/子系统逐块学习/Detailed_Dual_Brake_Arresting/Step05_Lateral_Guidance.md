# Step05_Lateral_Guidance：把横偏与姿态误差换成横向力

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step05_Lateral_Guidance`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_6.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

分别对y、vy、psi、r乘反馈增益并求和，限制横向力，再由模式判据决定是否启用。偏航反馈符号取决于尾钩位于质心后方，不能照搬横向位置项的负号。

```text
Fy_ref=clip(−Ky·y−Kvy·vy+Kpsi·psi+Kr·r,−Fymax,Fymax)。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | y_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | vy_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | psi_rad | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | yawRate_radps | 由父层连线提供；内部去向见连接表 |
| 输入 | 5 | controlMode | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | lateralForceReference_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.lateralForceMax_N` | 12 | 期望横向索合力的绝对值上限，单位N。 |
| `P.lateralPositionGain_Npm` | 8 | 横向位移反馈增益，单位N/m；偏向左侧时提出向右回中的力。 |
| `P.lateralVelocityGain_Nspm` | 10 | 横向速度反馈增益，单位N·s/m；抑制横向运动。 |
| `P.yawAngleGain_NpRad` | 4 | 偏航角反馈增益，单位N/rad；符号需结合尾钩位于质心后方的力矩关系理解。 |
| `P.yawRateGain_NspRad` | 3 | 偏航角速度反馈增益，单位N·s/rad。 |

[完整参数矩阵快照](Step05_Lateral_Guidance_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. y_m（SID 104）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：y_m [out:1] → K_y [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. vy_mps（SID 105）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vy_mps [out:1] → K_vy [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. psi_rad（SID 106）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：psi_rad [out:1] → K_psi [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. yawRate_radps（SID 107）

类型：`Inport`。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：yawRate_radps [out:1] → K_r [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. controlMode（SID 108）

类型：`Inport`。本层输入接口，端口号 5；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：controlMode [out:1] → Enable_Only_Mode2 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. Apply_Enable（SID 116）

类型：`Product`。按规则 2 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：Limit_Lateral_Force [out:1] → Apply_Enable [in:1]；Enable_Only_Mode2 [out:1] → Apply_Enable [in:2]

输出去向：Apply_Enable [out:1] → lateralForceReference_N [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. Enable_Only_Mode2（SID 115）

类型：`Reference`。库链接块 ；比较阈值/关系等掩码参数见下表，不把它当成自定义控制算法。

输入来源：controlMode [out:1] → Enable_Only_Mode2 [in:1]

输出去向：Enable_Only_Mode2 [out:1] → Apply_Enable [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| const | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| relop | >= | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. K_psi（SID 111）

类型：`Gain`。输出=输入×增益 P.yawAngleGain_NpRad。用于单位换算或物理系数，不是独立状态。

输入来源：psi_rad [out:1] → K_psi [in:1]

输出去向：K_psi [out:1] → Sum_State_Feedback [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.yawAngleGain_NpRad | 4 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. K_r（SID 112）

类型：`Gain`。输出=输入×增益 P.yawRateGain_NspRad。用于单位换算或物理系数，不是独立状态。

输入来源：yawRate_radps [out:1] → K_r [in:1]

输出去向：K_r [out:1] → Sum_State_Feedback [in:4]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.yawRateGain_NspRad | 3 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. K_vy（SID 110）

类型：`Gain`。输出=输入×增益 -P.lateralVelocityGain_Nspm。用于单位换算或物理系数，不是独立状态。

输入来源：vy_mps [out:1] → K_vy [in:1]

输出去向：K_vy [out:1] → Sum_State_Feedback [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | -P.lateralVelocityGain_Nspm | -10 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. K_y（SID 109）

类型：`Gain`。输出=输入×增益 -P.lateralPositionGain_Npm。用于单位换算或物理系数，不是独立状态。

输入来源：y_m [out:1] → K_y [in:1]

输出去向：K_y [out:1] → Sum_State_Feedback [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | -P.lateralPositionGain_Npm | -8 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. Limit_Lateral_Force（SID 114）

类型：`Saturate`。把输入裁剪至[-P.lateralForceMax_N,P.lateralForceMax_N]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：Sum_State_Feedback [out:1] → Limit_Lateral_Force [in:1]

输出去向：Limit_Lateral_Force [out:1] → Apply_Enable [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | -P.lateralForceMax_N | -12 |
| UpperLimit | P.lateralForceMax_N | 12 |

### 13. Sum_State_Feedback（SID 113）

类型：`Sum`。按输入端口顺序执行 ++++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：K_r [out:1] → Sum_State_Feedback [in:4]；K_psi [out:1] → Sum_State_Feedback [in:3]；K_vy [out:1] → Sum_State_Feedback [in:2]；K_y [out:1] → Sum_State_Feedback [in:1]

输出去向：Sum_State_Feedback [out:1] → Limit_Lateral_Force [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | ++++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. lateralForceReference_N（SID 117）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Apply_Enable [out:1] → lateralForceReference_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| y_m [out:1] | K_y [in:1] |
| K_r [out:1] | Sum_State_Feedback [in:4] |
| vy_mps [out:1] | K_vy [in:1] |
| K_psi [out:1] | Sum_State_Feedback [in:3] |
| controlMode [out:1] | Enable_Only_Mode2 [in:1] |
| K_vy [out:1] | Sum_State_Feedback [in:2] |
| K_y [out:1] | Sum_State_Feedback [in:1] |
| Limit_Lateral_Force [out:1] | Apply_Enable [in:1] |
| yawRate_radps [out:1] | K_r [in:1] |
| Apply_Enable [out:1] | lateralForceReference_N [in:1] |
| psi_rad [out:1] | K_psi [in:1] |
| Sum_State_Feedback [out:1] | Limit_Lateral_Force [in:1] |
| Enable_Only_Mode2 [out:1] | Apply_Enable [in:2] |

## 8. 运行时怎样判断自己看懂了

同时看y、psi、Fy_ref；横偏变小不代表偏航峰值也一定变小。

建议一次只在软件副本改变一个参数：比较controlMode=1与2，确认仅模式2启用此纠偏通路。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
