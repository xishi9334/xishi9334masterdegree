# Step14_Right_Cable_Drum：索伸长产生张力并带动卷筒

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step14_Right_Cable_Drum`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_15.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

几何索长减初始索长及放索量得到伸长；索长变化率减卷筒表面速度得到伸长速度。弹性与阻尼力相加后经非负和数值上限裁剪，形成张力。张力转矩减制动转矩及卷筒黏性损耗，经逆惯量和积分器得到角速度，表面速度再积分成放索量。

```text
e=l−l0−s；eDot=lDot−rω；T=clip(ke+c·eDot,0,Tnum)；JωDot=rT−τ−bω；sDot=rω。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | geometricLength_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | lengthRate_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | brakeTorque_Nm | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | tension_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | drumSpeed_radps | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | payout_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | extension_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.cableDamping_Nspm` | 5 | 等效索的轴向阻尼，单位N·s/m；将相对伸长速度转成阻尼力。 |
| `P.cableRestRight_m` | 5.468598426254234 | 相应侧初始索路长度，单位m；用作柔性索伸长的零点参考；右侧计算表达式在下一物理行继续。 |
| `P.cableStiffness_Npm` | 800 | 等效索及串联缓冲器的轴向刚度，单位N/m；尚需拉伸试验辨识。 |
| `P.cableTensionNumericalMax_N` | 200 | 索张力数值保护上限，单位N；不是材料额定强度或已经验证的安全载荷。 |
| `P.drumInertia_kgm2` | 0.003 | 卷筒及传动折算惯量，单位kg·m²；显著影响接索瞬间的放索响应。 |
| `P.drumRadius_m` | 0.1 | 卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。 |
| `P.drumViscous_NmspRad` | 0.002 | 卷筒黏性阻尼，单位N·m·s/rad；产生反向损耗转矩。 |

[完整参数矩阵快照](Step14_Right_Cable_Drum_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. geometricLength_m（SID 256）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：geometricLength_m [out:1] → Cable_Extension [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. lengthRate_mps（SID 257）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：lengthRate_mps [out:1] → Extension_Rate [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. brakeTorque_Nm（SID 258）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：brakeTorque_Nm [out:1] → Net_Drum_Torque [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. Cable_Extension（SID 260）

类型：`Sum`。按输入端口顺序执行 +--；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：Cable_Payout [out:1] → Cable_Extension [in:3]；geometricLength_m [out:1] → Cable_Extension [in:1]；Initial_Rest_Length [out:1] → Cable_Extension [in:2]

输出去向：Cable_Extension [out:1] → Elastic_Force [in:1]；Cable_Extension [out:1] → extension_m [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +-- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. Cable_Payout（SID 273）

类型：`Integrator`。把输入按时间积分为连续状态；初值=0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：Payout_Rate [out:1] → Cable_Payout [in:1]

输出去向：Cable_Payout [out:1] → Cable_Extension [in:3]；Cable_Payout [out:1] → payout_m [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerSaturationLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. Damping_Force（SID 264）

类型：`Gain`。输出=输入×增益 P.cableDamping_Nspm。用于单位换算或物理系数，不是独立状态。

输入来源：Extension_Rate [out:1] → Damping_Force [in:1]

输出去向：Damping_Force [out:1] → Raw_Tension [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.cableDamping_Nspm | 5 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. Drum_Speed（SID 271）

类型：`Integrator`。把输入按时间积分为连续状态；初值=0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：Inverse_Drum_Inertia [out:1] → Drum_Speed [in:1]

输出去向：Drum_Speed [out:1] → Drum_Surface_Speed [in:1]；Drum_Speed [out:1] → Payout_Rate [in:1]；Drum_Speed [out:1] → drumSpeed_radps [in:1]；Drum_Speed [out:1] → Viscous_Drum_Torque [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerSaturationLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. Drum_Surface_Speed（SID 262）

类型：`Gain`。输出=输入×增益 P.drumRadius_m。用于单位换算或物理系数，不是独立状态。

输入来源：Drum_Speed [out:1] → Drum_Surface_Speed [in:1]

输出去向：Drum_Surface_Speed [out:1] → Extension_Rate [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.drumRadius_m | 0.1 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. Elastic_Force（SID 261）

类型：`Gain`。输出=输入×增益 P.cableStiffness_Npm。用于单位换算或物理系数，不是独立状态。

输入来源：Cable_Extension [out:1] → Elastic_Force [in:1]

输出去向：Elastic_Force [out:1] → Raw_Tension [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.cableStiffness_Npm | 800 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. Extension_Rate（SID 263）

类型：`Sum`。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：lengthRate_mps [out:1] → Extension_Rate [in:1]；Drum_Surface_Speed [out:1] → Extension_Rate [in:2]

输出去向：Extension_Rate [out:1] → Damping_Force [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. Initial_Rest_Length（SID 259）

类型：`Constant`。持续输出 P.cableRestRight_m；若表达式引用P，应修改参数函数并刷新本阶段START，而不是误改基础工作区。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：Initial_Rest_Length [out:1] → Cable_Extension [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Value | P.cableRestRight_m | 5.468598426254234 |
| SampleTime | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. Inverse_Drum_Inertia（SID 270）

类型：`Gain`。输出=输入×增益 1/P.drumInertia_kgm2。用于单位换算或物理系数，不是独立状态。

输入来源：Net_Drum_Torque [out:1] → Inverse_Drum_Inertia [in:1]

输出去向：Inverse_Drum_Inertia [out:1] → Drum_Speed [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.drumInertia_kgm2 | 333.3333333333333 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. Net_Drum_Torque（SID 269）

类型：`Sum`。按输入端口顺序执行 +--；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：Tension_to_Drum_Torque [out:1] → Net_Drum_Torque [in:1]；brakeTorque_Nm [out:1] → Net_Drum_Torque [in:2]；Viscous_Drum_Torque [out:1] → Net_Drum_Torque [in:3]

输出去向：Net_Drum_Torque [out:1] → Inverse_Drum_Inertia [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +-- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. Payout_Rate（SID 272）

类型：`Gain`。输出=输入×增益 P.drumRadius_m。用于单位换算或物理系数，不是独立状态。

输入来源：Drum_Speed [out:1] → Payout_Rate [in:1]

输出去向：Payout_Rate [out:1] → Cable_Payout [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.drumRadius_m | 0.1 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. Raw_Tension（SID 265）

类型：`Sum`。按输入端口顺序执行 ++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：Elastic_Force [out:1] → Raw_Tension [in:1]；Damping_Force [out:1] → Raw_Tension [in:2]

输出去向：Raw_Tension [out:1] → Tension_Only_Cable [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | ++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 16. Tension_Only_Cable（SID 266）

类型：`Saturate`。把输入裁剪至[0,P.cableTensionNumericalMax_N]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：Raw_Tension [out:1] → Tension_Only_Cable [in:1]

输出去向：Tension_Only_Cable [out:1] → Tension_to_Drum_Torque [in:1]；Tension_Only_Cable [out:1] → tension_N [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperLimit | P.cableTensionNumericalMax_N | 200 |

### 17. Tension_to_Drum_Torque（SID 267）

类型：`Gain`。输出=输入×增益 P.drumRadius_m。用于单位换算或物理系数，不是独立状态。

输入来源：Tension_Only_Cable [out:1] → Tension_to_Drum_Torque [in:1]

输出去向：Tension_to_Drum_Torque [out:1] → Net_Drum_Torque [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.drumRadius_m | 0.1 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. Viscous_Drum_Torque（SID 268）

类型：`Gain`。输出=输入×增益 P.drumViscous_NmspRad。用于单位换算或物理系数，不是独立状态。

输入来源：Drum_Speed [out:1] → Viscous_Drum_Torque [in:1]

输出去向：Viscous_Drum_Torque [out:1] → Net_Drum_Torque [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.drumViscous_NmspRad | 0.002 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. tension_N（SID 274）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Tension_Only_Cable [out:1] → tension_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 20. drumSpeed_radps（SID 275）

类型：`Outport`。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Drum_Speed [out:1] → drumSpeed_radps [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 21. payout_m（SID 276）

类型：`Outport`。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Cable_Payout [out:1] → payout_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 22. extension_m（SID 277）

类型：`Outport`。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Cable_Extension [out:1] → extension_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| Tension_to_Drum_Torque [out:1] | Net_Drum_Torque [in:1] |
| Drum_Speed [out:1] | Drum_Surface_Speed [in:1] |
| Drum_Speed [out:1] | Payout_Rate [in:1] |
| Drum_Speed [out:1] | drumSpeed_radps [in:1] |
| Drum_Speed [out:1] | Viscous_Drum_Torque [in:1] |
| lengthRate_mps [out:1] | Extension_Rate [in:1] |
| brakeTorque_Nm [out:1] | Net_Drum_Torque [in:2] |
| Viscous_Drum_Torque [out:1] | Net_Drum_Torque [in:3] |
| Payout_Rate [out:1] | Cable_Payout [in:1] |
| Inverse_Drum_Inertia [out:1] | Drum_Speed [in:1] |
| Drum_Surface_Speed [out:1] | Extension_Rate [in:2] |
| Net_Drum_Torque [out:1] | Inverse_Drum_Inertia [in:1] |
| Extension_Rate [out:1] | Damping_Force [in:1] |
| Cable_Payout [out:1] | Cable_Extension [in:3] |
| Cable_Payout [out:1] | payout_m [in:1] |
| geometricLength_m [out:1] | Cable_Extension [in:1] |
| Initial_Rest_Length [out:1] | Cable_Extension [in:2] |
| Elastic_Force [out:1] | Raw_Tension [in:1] |
| Damping_Force [out:1] | Raw_Tension [in:2] |
| Raw_Tension [out:1] | Tension_Only_Cable [in:1] |
| Tension_Only_Cable [out:1] | Tension_to_Drum_Torque [in:1] |
| Tension_Only_Cable [out:1] | tension_N [in:1] |
| Cable_Extension [out:1] | Elastic_Force [in:1] |
| Cable_Extension [out:1] | extension_m [in:1] |

## 8. 运行时怎样判断自己看懂了

同时看Cable_Extension、Raw_Tension、Tension_Only_Cable、Drum_Speed、Cable_Payout。第4输出extension_m是m，第1张力是N，二者不可互换。

建议一次只在软件副本改变一个参数：只增大卷筒惯量，比较接索峰值和放索加速；不要同时调小索刚度来掩盖影响。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
