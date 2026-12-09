# Step06_Tension_Allocator：用两条索的方向分配张力

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step06_Tension_Allocator`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_7.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

将纵向力正幅值转成负x目标，并加入横向目标。两索单位方向构成2×2矩阵，使用正则化分配，随后逐侧裁剪到非负与张力上限。起始几何接近奇异时用挂钩前进距离渐入，最后重新计算可实现合力及残差。

```text
A=[uL uR]；T=Aᵀ(AAᵀ+λ²I)⁻¹Fdesired，再逐侧限幅；allocationError=||Fdesired−AT||。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | FxBrake_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | Fy_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | uLx | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | uLy | 由父层连线提供；内部去向见连接表 |
| 输入 | 5 | uRx | 由父层连线提供；内部去向见连接表 |
| 输入 | 6 | uRy | 由父层连线提供；内部去向见连接表 |
| 输入 | 7 | xHook_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 8 | controlMode | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | tensionRefLeft_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | tensionRefRight_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | engagementBlend | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | allocationError_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.allocatorEngageDistance_m` | 0.75 | 张力分配从0逐渐投入到1的纵向距离尺度，单位m。 |
| `P.allocatorRegularization` | 0.05 | 张力分配的正则化系数；用于缓解初始索路几何接近奇异的问题。 |
| `P.tensionReferenceMax_N` | 30 | 左右张力参考的下限或上限，单位N；约束的是参考，不保证真实冲击张力不超限。 |
| `P.tensionReferenceMin_N` | 0 | 左右张力参考的下限或上限，单位N；约束的是参考，不保证真实冲击张力不超限。 |

[完整参数矩阵快照](Step06_Tension_Allocator_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. FxBrake_N（SID 119）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：FxBrake_N [out:1] → Pack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. Fy_N（SID 120）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：Fy_N [out:1] → Pack [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. uLx（SID 121）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uLx [out:1] → Pack [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. uLy（SID 122）

类型：`Inport`。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uLy [out:1] → Pack [in:4]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. uRx（SID 123）

类型：`Inport`。本层输入接口，端口号 5；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uRx [out:1] → Pack [in:5]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. uRy（SID 124）

类型：`Inport`。本层输入接口，端口号 6；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uRy [out:1] → Pack [in:6]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. xHook_m（SID 125）

类型：`Inport`。本层输入接口，端口号 7；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：xHook_m [out:1] → Pack [in:7]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. controlMode（SID 126）

类型：`Inport`。本层输入接口，端口号 8；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：controlMode [out:1] → Pack [in:8]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. Pack（SID 127）

类型：`Mux`。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：uLy [out:1] → Pack [in:4]；controlMode [out:1] → Pack [in:8]；uLx [out:1] → Pack [in:3]；xHook_m [out:1] → Pack [in:7]；Fy_N [out:1] → Pack [in:2]；uRy [out:1] → Pack [in:6]；FxBrake_N [out:1] → Pack [in:1]；uRx [out:1] → Pack [in:5]

输出去向：Pack [out:1] → Regularized_Force_Allocation [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 8 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. Regularized_Force_Allocation（SID 128）

类型：`MATLABFcn`。执行 arrest_tension_allocator(u,arresting_model_data('Detailed_Dual_Brake_Arresting'))；方块不是空壳，实际几何/分配/保护逻辑位于对应.m文件，见本页函数展开。

输入来源：Pack [out:1] → Regularized_Force_Allocation [in:1]

输出去向：Regularized_Force_Allocation [out:1] → Unpack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| MATLABFcn | arrest_tension_allocator(u,arresting_model_data('Detailed_Dual_Brake_Arresting')) | 运行时表达式，输入到来后才计算 |
| OutputDimensions | 4 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. Unpack（SID 129）

类型：`Demux`。按Outputs=4 将向量拆分为端口；顺序错位会把不同单位的信号接错。

输入来源：Regularized_Force_Allocation [out:1] → Unpack [in:1]

输出去向：Unpack [out:1] → tensionRefLeft_N [in:1]；Unpack [out:2] → tensionRefRight_N [in:1]；Unpack [out:3] → engagementBlend [in:1]；Unpack [out:4] → allocationError_N [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Outputs | 4 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. tensionRefLeft_N（SID 130）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:1] → tensionRefLeft_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. tensionRefRight_N（SID 131）

类型：`Outport`。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:2] → tensionRefRight_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. engagementBlend（SID 132）

类型：`Outport`。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:3] → engagementBlend [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. allocationError_N（SID 133）

类型：`Outport`。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:4] → allocationError_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| Unpack [out:1] | tensionRefLeft_N [in:1] |
| uLy [out:1] | Pack [in:4] |
| controlMode [out:1] | Pack [in:8] |
| Pack [out:1] | Regularized_Force_Allocation [in:1] |
| uLx [out:1] | Pack [in:3] |
| xHook_m [out:1] | Pack [in:7] |
| Fy_N [out:1] | Pack [in:2] |
| uRy [out:1] | Pack [in:6] |
| FxBrake_N [out:1] | Pack [in:1] |
| uRx [out:1] | Pack [in:5] |
| Regularized_Force_Allocation [out:1] | Unpack [in:1] |
| Unpack [out:2] | tensionRefRight_N [in:1] |
| Unpack [out:3] | engagementBlend [in:1] |
| Unpack [out:4] | allocationError_N [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### arrest_tension_allocator.m

[在程序目录打开源码](../../../02_模型与参数/arrest_tension_allocator.m)

```matlab
function y = arrest_tension_allocator(u,P) % 把纵向制动幅值和横向力需求按当前索方向分配为左右非负张力参考。
%ARREST_TENSION_ALLOCATOR Convert desired planar force to branch tensions.
% u = [FxBrakeMagnitude Fy uLx uLy uRx uRy xHook controlMode].
fxMag = max(u(1),0); % 读取纵向制动力需求的正幅值N并限制非负；真正的负x制动方向在后续目标合力中赋予。
fy = u(2); % 计算或保存期望横向索合力，单位N；正向左。
uL = [u(3);u(4)]; % 计算或保存左索朝向固定导向点的二维单位方向列向量。
uR = [u(5);u(6)]; % 计算或保存右索朝向固定导向点的二维单位方向列向量。
xHook = max(u(7),0); % 读取尾钩纵向位置m并限制非负，用于生成接索渐入系数；此处不是重新计算尾钩几何。
mode = round(u(8)); % 把模式或离散步计数转换为整数，避免浮点表示影响周期判定；结果保存为原精细模型的整数控制模式0、1或2。

if mode < 1 % 恒流模式不需要上层张力分配，直接返回零参考与诊断；判定条件为“mode < 1”。
    y = [0 0 0 0]; % 恒流模式不使用上层分配，按4维接口返回零张力参考、零渐入系数与零分配残差。
    return % 立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if mode == 1 % 仅纵向控制模式把横向力需求清零，不执行差动纠偏；判定条件为“mode == 1”。
    fy = 0; % 仅纵向闭环模式明确取消横向力需求，不让侧向引导参与左右张力差动分配。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

% Avoid asking the transverse cable for longitudinal force before a useful
% pull-out angle has formed.
engage = min(max(xHook/P.allocatorEngageDistance_m,0),1); % 按尾钩前进距离线性生成0～1渐入系数，避免刚接索时就要求几何上尚不可实现的完整纵向制动力。
desired = engage*[-fxMag;fy]; % 将制动纵向力写成负x方向、横向力保留方向，再乘接索渐入系数，形成2×1目标合力N。
A = [uL uR]; % 将左右索二维单位方向作为两列组成2×2方向矩阵，满足合力=A×[TL;TR]。
lambda = P.allocatorRegularization; % 计算或保存张力分配矩阵的正则化系数。
t = A'/(A*A'+lambda^2*eye(2))*desired; % 用带lambda²I的正则化最小范数分配求左右张力N，缓解初始两索接近横向时矩阵病态；/在这里是矩阵右除。
t = min(max(t,P.tensionReferenceMin_N),P.tensionReferenceMax_N); % 把求得的左右张力逐侧裁剪到非负和参考上限，物理上索不能承受压力；裁剪后目标合力可能无法精确实现。
achieved = A*t; % 用裁剪后的左右张力重新计算实际可实现的二维参考合力N，而不是继续使用裁剪前的理想解。
allocationError = norm(desired-achieved); % 记录目标合力与可实现合力之间的欧氏距离N，用它辨别几何不足与内环跟踪误差。
y = [t(1) t(2) engage allocationError]; % 按[左参考N,右参考N,渐入系数,合力分配误差N]输出，后续日志按此固定顺序读取。
end % 结束当前把纵向制动幅值和横向力需求按当前索方向分配为左右非负张力参考的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

观察期望力、参考张力与分配误差；参考变大但分配误差仍大，通常表示当前几何或限幅使目标不可实现。

建议一次只在软件副本改变一个参数：只改变正则化或渐入距离，比较接索阶段残差，不把残差简单当作张力PI误差。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
