# Step10_Safety_Limiter：用实测状态限制最终命令

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step10_Safety_Limiter`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_11.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

先约束输入电流，再检查真实张力、卷筒角速度和温度。不同故障用位掩码组合，保留已发生的其他故障。保护动作限制或改变送往执行器的命令，但无法撤回已经发生的接索峰值。

```text
故障位通常按1=过张力、2=超速、4=过温组合；精确动作以arrest_safety_limiter源码及当前阈值为准。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | currentLeft_A | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | currentRight_A | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | tensionLeft_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | tensionRight_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 5 | omegaLeft_radps | 由父层连线提供；内部去向见连接表 |
| 输入 | 6 | omegaRight_radps | 由父层连线提供；内部去向见连接表 |
| 输入 | 7 | tempLeft_degC | 由父层连线提供；内部去向见连接表 |
| 输入 | 8 | tempRight_degC | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | safeCurrentLeft_A | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | safeCurrentRight_A | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | faultCode | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.brakeTripTemperature_degC` | 90 | 触发过温保护的温度，单位°C。 |
| `P.currentCommandMax_A` | 0.4 | 每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。 |
| `P.overspeedTrip_radps` | 1256.6370614359173 | 卷筒超速软件保护阈值，单位rad/s。 |
| `P.safeFallbackCurrent_A` | 0.18 | 保护触发后允许保留的对称制动电流上限，单位A；实物失效安全策略仍需独立论证。 |
| `P.tensionTrip_N` | 55 | 真实索张力触发软件保护的阈值，单位N；无法撤回已经发生的瞬间冲击。 |

[完整参数矩阵快照](Step10_Safety_Limiter_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. currentLeft_A（SID 172）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：currentLeft_A [out:1] → Pack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. currentRight_A（SID 173）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：currentRight_A [out:1] → Pack [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. tensionLeft_N（SID 174）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionLeft_N [out:1] → Pack [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. tensionRight_N（SID 175）

类型：`Inport`。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionRight_N [out:1] → Pack [in:4]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. omegaLeft_radps（SID 176）

类型：`Inport`。本层输入接口，端口号 5；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：omegaLeft_radps [out:1] → Pack [in:5]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. omegaRight_radps（SID 177）

类型：`Inport`。本层输入接口，端口号 6；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：omegaRight_radps [out:1] → Pack [in:6]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. tempLeft_degC（SID 178）

类型：`Inport`。本层输入接口，端口号 7；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tempLeft_degC [out:1] → Pack [in:7]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. tempRight_degC（SID 179）

类型：`Inport`。本层输入接口，端口号 8；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tempRight_degC [out:1] → Pack [in:8]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. Limit_and_Fault_Logic（SID 181）

类型：`MATLABFcn`。执行 arrest_safety_limiter(u,arresting_model_data('Detailed_Dual_Brake_Arresting'))；方块不是空壳，实际几何/分配/保护逻辑位于对应.m文件，见本页函数展开。

输入来源：Pack [out:1] → Limit_and_Fault_Logic [in:1]

输出去向：Limit_and_Fault_Logic [out:1] → Unpack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| MATLABFcn | arrest_safety_limiter(u,arresting_model_data('Detailed_Dual_Brake_Arresting')) | 运行时表达式，输入到来后才计算 |
| OutputDimensions | 3 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. Pack（SID 180）

类型：`Mux`。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：tensionRight_N [out:1] → Pack [in:4]；tempRight_degC [out:1] → Pack [in:8]；tensionLeft_N [out:1] → Pack [in:3]；tempLeft_degC [out:1] → Pack [in:7]；currentRight_A [out:1] → Pack [in:2]；omegaRight_radps [out:1] → Pack [in:6]；currentLeft_A [out:1] → Pack [in:1]；omegaLeft_radps [out:1] → Pack [in:5]

输出去向：Pack [out:1] → Limit_and_Fault_Logic [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 8 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. Unpack（SID 182）

类型：`Demux`。按Outputs=3 将向量拆分为端口；顺序错位会把不同单位的信号接错。

输入来源：Limit_and_Fault_Logic [out:1] → Unpack [in:1]

输出去向：Unpack [out:2] → safeCurrentRight_A [in:1]；Unpack [out:1] → safeCurrentLeft_A [in:1]；Unpack [out:3] → faultCode [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Outputs | 3 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. safeCurrentLeft_A（SID 183）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:1] → safeCurrentLeft_A [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. safeCurrentRight_A（SID 184）

类型：`Outport`。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:2] → safeCurrentRight_A [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. faultCode（SID 185）

类型：`Outport`。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:3] → faultCode [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| tensionRight_N [out:1] | Pack [in:4] |
| tempRight_degC [out:1] | Pack [in:8] |
| tensionLeft_N [out:1] | Pack [in:3] |
| tempLeft_degC [out:1] | Pack [in:7] |
| currentRight_A [out:1] | Pack [in:2] |
| omegaRight_radps [out:1] | Pack [in:6] |
| currentLeft_A [out:1] | Pack [in:1] |
| omegaLeft_radps [out:1] | Pack [in:5] |
| Unpack [out:2] | safeCurrentRight_A [in:1] |
| Pack [out:1] | Limit_and_Fault_Logic [in:1] |
| Limit_and_Fault_Logic [out:1] | Unpack [in:1] |
| Unpack [out:1] | safeCurrentLeft_A [in:1] |
| Unpack [out:3] | faultCode [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### arrest_safety_limiter.m

[在程序目录打开源码](../../../02_模型与参数/arrest_safety_limiter.m)

```matlab
function y = arrest_safety_limiter(u,P) % 限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
%ARREST_SAFETY_LIMITER Software protection layer for MIL simulation.
% u=[iL iR TL TR omegaL omegaR tempL tempR].
iL = min(max(u(1),0),P.currentCommandMax_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为左侧电流命令，单位A。
iR = min(max(u(2),0),P.currentCommandMax_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为右侧电流命令，单位A。
fault = 0; % 计算或保存软件保护位掩码：1张力、2转速、4温度，可按位组合。
if max(u(3),u(4)) > P.tensionTrip_N % 判断“max(u(3),u(4)) > P.tensionTrip_N”；只有条件成立才执行随后的这一分支，用于限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
    fault = bitor(fault,1); % 将故障位1置位，表示张力超过软件阈值；bitor保留此前已置位的其他故障。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if max(u(5),u(6)) > P.overspeedTrip_radps % 判断“max(u(5),u(6)) > P.overspeedTrip_radps”；只有条件成立才执行随后的这一分支，用于限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
    fault = bitor(fault,2); % 将故障位2置位，表示卷筒超速；允许与过张力、过温同时存在。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if max(u(7),u(8)) > P.brakeTripTemperature_degC % 判断“max(u(7),u(8)) > P.brakeTripTemperature_degC”；只有条件成立才执行随后的这一分支，用于限制电流命令，并在过张力、超速或过温时实施模型内的软件回退。
    fault = bitor(fault,4); % 将故障位4置位，表示制动器过温；不覆盖已出现的其他保护状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if fault ~= 0 % 保护位掩码非零表示至少一种阈值被触发，需要限制左右输出电流；判定条件为“fault ~= 0”。
    % Symmetric bounded braking is a simulation fallback.  The physical
    % fail-safe policy requires a separate hazard analysis.
    iL = min(iL,P.safeFallbackCurrent_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为左侧电流命令，单位A。
    iR = min(iR,P.safeFallbackCurrent_A); % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为右侧电流命令，单位A。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
y = [iL iR double(fault)]; % 输出限幅及保护后的左右电流A，并把位掩码故障码转为double以适配Simulink向量接口。
end % 结束当前限制电流命令，并在过张力、超速或过温时实施模型内的软件回退的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

同时看保护前命令、保护后命令、故障码和实际电流；保护后实际电流仍有执行器时间常数，不能立即跳变。

建议一次只在软件副本改变一个参数：先在低能量软件副本验证某一阈值触发路径；软件故障码不等于实物急停方案。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
