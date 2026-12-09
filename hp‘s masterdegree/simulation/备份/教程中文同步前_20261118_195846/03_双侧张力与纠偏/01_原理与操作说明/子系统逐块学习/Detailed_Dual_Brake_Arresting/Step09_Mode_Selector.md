# Step09_Mode_Selector：选择恒流还是左右闭环命令

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step09_Mode_Selector`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_10.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

读取模式编号和左右张力PI命令；模式0返回恒流设定，模式1/2选用闭环命令。它只切换信号来源，不计算索力和实际执行器响应。

```text
模式0：两侧constantCurrent_A；模式1/2：左右PI输出。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | controlMode | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | currentLeftPI_A | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | currentRightPI_A | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | selectedCurrentLeft_A | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | selectedCurrentRight_A | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.constantCurrent_A` | 0.251 | 恒流模式每侧电流，单位A；精细模型中用于基准模式，01中由停车目标反算。 |

[完整参数矩阵快照](Step09_Mode_Selector_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. controlMode（SID 163）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：controlMode [out:1] → Pack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. currentLeftPI_A（SID 164）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：currentLeftPI_A [out:1] → Pack [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. currentRightPI_A（SID 165）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：currentRightPI_A [out:1] → Pack [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. Pack（SID 166）

类型：`Mux`。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：currentRightPI_A [out:1] → Pack [in:3]；currentLeftPI_A [out:1] → Pack [in:2]；controlMode [out:1] → Pack [in:1]

输出去向：Pack [out:1] → Select_Control_Mode [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 3 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. Select_Control_Mode（SID 167）

类型：`MATLABFcn`。执行 arrest_command_selector(u,arresting_model_data('Detailed_Dual_Brake_Arresting'))；方块不是空壳，实际几何/分配/保护逻辑位于对应.m文件，见本页函数展开。

输入来源：Pack [out:1] → Select_Control_Mode [in:1]

输出去向：Select_Control_Mode [out:1] → Unpack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| MATLABFcn | arrest_command_selector(u,arresting_model_data('Detailed_Dual_Brake_Arresting')) | 运行时表达式，输入到来后才计算 |
| OutputDimensions | 2 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. Unpack（SID 168）

类型：`Demux`。按Outputs=2 将向量拆分为端口；顺序错位会把不同单位的信号接错。

输入来源：Select_Control_Mode [out:1] → Unpack [in:1]

输出去向：Unpack [out:2] → selectedCurrentRight_A [in:1]；Unpack [out:1] → selectedCurrentLeft_A [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Outputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. selectedCurrentLeft_A（SID 169）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:1] → selectedCurrentLeft_A [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. selectedCurrentRight_A（SID 170）

类型：`Outport`。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:2] → selectedCurrentRight_A [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| Unpack [out:2] | selectedCurrentRight_A [in:1] |
| Unpack [out:1] | selectedCurrentLeft_A [in:1] |
| Select_Control_Mode [out:1] | Unpack [in:1] |
| Pack [out:1] | Select_Control_Mode [in:1] |
| currentRightPI_A [out:1] | Pack [in:3] |
| currentLeftPI_A [out:1] | Pack [in:2] |
| controlMode [out:1] | Pack [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### arrest_command_selector.m

[在程序目录打开源码](../../../02_模型与参数/arrest_command_selector.m)

```matlab
function y = arrest_command_selector(u,P) % 按旧模型模式在恒流基准与左右闭环电流之间选择输出。
%ARREST_COMMAND_SELECTOR Select baseline or closed-loop current commands.
% u = [mode iLeftPI iRightPI].
mode = round(u(1)); % 把模式或离散步计数转换为整数，避免浮点表示影响周期判定；结果保存为原精细模型的整数控制模式0、1或2。
if mode == 0 % 判断“mode == 0”；只有条件成立才执行随后的这一分支，用于按旧模型模式在恒流基准与左右闭环电流之间选择输出。
    iLeft = P.constantCurrent_A; % 恒流模式直接为左制动器给定参数中的固定电流A，不使用张力PI输出。
    iRight = P.constantCurrent_A; % 同样为右制动器给定固定电流A，形成对称恒流基准。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    iLeft = u(2); % 闭环模式取输入向量第2项作为左侧PI电流命令A，保留两侧独立控制。
    iRight = u(3); % 闭环模式取输入向量第3项作为右侧PI电流命令A。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
y = [iLeft iRight]; % 按[左电流,右电流]顺序输出模式选择后的两个命令，单位A。
end % 结束当前按旧模型模式在恒流基准与左右闭环电流之间选择输出的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

模式切换前后比较选中命令与两侧PI内部输出；未被选中的信号仍可能在内部计算。

建议一次只在软件副本改变一个参数：分别完整运行模式0/1/2，不把运行中突然切换当作已验证的无扰切换。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
