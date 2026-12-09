# Step15_Force_Resolution：把左右张力合成质心力和力矩

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step15_Force_Resolution`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_16.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

分别把左右张力乘各自索方向，求得Fx和Fy。由偏航角确定尾钩相对质心力臂，使用二维叉积求偏航力矩；力幅值只是观察量，不替代Fx/Fy。

```text
Fx=TL·uLx+TR·uRx；Fy=TL·uLy+TR·uRy；Mz=rx·Fy−ry·Fx。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | tensionLeft_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | tensionRight_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | uLx | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | uLy | 由父层连线提供；内部去向见连接表 |
| 输入 | 5 | uRx | 由父层连线提供；内部去向见连接表 |
| 输入 | 6 | uRy | 由父层连线提供；内部去向见连接表 |
| 输入 | 7 | psi_rad | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | forceX_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | forceY_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | yawMoment_Nm | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | forceMagnitude_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.hookBehindCG_m` | 0.6 | 尾钩位于质心后方的距离，单位m；索横向力通过该力臂产生偏航力矩。 |

[完整参数矩阵快照](Step15_Force_Resolution_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. tensionLeft_N（SID 279）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionLeft_N [out:1] → Pack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. tensionRight_N（SID 280）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionRight_N [out:1] → Pack [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. uLx（SID 281）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uLx [out:1] → Pack [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. uLy（SID 282）

类型：`Inport`。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uLy [out:1] → Pack [in:4]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. uRx（SID 283）

类型：`Inport`。本层输入接口，端口号 5；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uRx [out:1] → Pack [in:5]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. uRy（SID 284）

类型：`Inport`。本层输入接口，端口号 6；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：uRy [out:1] → Pack [in:6]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. psi_rad（SID 285）

类型：`Inport`。本层输入接口，端口号 7；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：psi_rad [out:1] → Pack [in:7]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. Pack（SID 286）

类型：`Mux`。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：uLy [out:1] → Pack [in:4]；uLx [out:1] → Pack [in:3]；tensionRight_N [out:1] → Pack [in:2]；tensionLeft_N [out:1] → Pack [in:1]；psi_rad [out:1] → Pack [in:7]；uRy [out:1] → Pack [in:6]；uRx [out:1] → Pack [in:5]

输出去向：Pack [out:1] → Resolve_Forces_and_Hook_Moment [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 7 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. Resolve_Forces_and_Hook_Moment（SID 287）

类型：`MATLABFcn`。执行 arrest_force_resolution(u,arresting_model_data('Detailed_Dual_Brake_Arresting'))；方块不是空壳，实际几何/分配/保护逻辑位于对应.m文件，见本页函数展开。

输入来源：Pack [out:1] → Resolve_Forces_and_Hook_Moment [in:1]

输出去向：Resolve_Forces_and_Hook_Moment [out:1] → Unpack [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| MATLABFcn | arrest_force_resolution(u,arresting_model_data('Detailed_Dual_Brake_Arresting')) | 运行时表达式，输入到来后才计算 |
| OutputDimensions | 4 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. Unpack（SID 288）

类型：`Demux`。按Outputs=4 将向量拆分为端口；顺序错位会把不同单位的信号接错。

输入来源：Resolve_Forces_and_Hook_Moment [out:1] → Unpack [in:1]

输出去向：Unpack [out:2] → forceY_N [in:1]；Unpack [out:1] → forceX_N [in:1]；Unpack [out:3] → yawMoment_Nm [in:1]；Unpack [out:4] → forceMagnitude_N [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Outputs | 4 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. forceX_N（SID 289）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:1] → forceX_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. forceY_N（SID 290）

类型：`Outport`。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:2] → forceY_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. yawMoment_Nm（SID 291）

类型：`Outport`。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:3] → yawMoment_Nm [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. forceMagnitude_N（SID 292）

类型：`Outport`。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack [out:4] → forceMagnitude_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| uLy [out:1] | Pack [in:4] |
| uLx [out:1] | Pack [in:3] |
| tensionRight_N [out:1] | Pack [in:2] |
| tensionLeft_N [out:1] | Pack [in:1] |
| Pack [out:1] | Resolve_Forces_and_Hook_Moment [in:1] |
| Unpack [out:2] | forceY_N [in:1] |
| psi_rad [out:1] | Pack [in:7] |
| uRy [out:1] | Pack [in:6] |
| Resolve_Forces_and_Hook_Moment [out:1] | Unpack [in:1] |
| uRx [out:1] | Pack [in:5] |
| Unpack [out:1] | forceX_N [in:1] |
| Unpack [out:3] | yawMoment_Nm [in:1] |
| Unpack [out:4] | forceMagnitude_N [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### arrest_force_resolution.m

[在程序目录打开源码](../../../02_模型与参数/arrest_force_resolution.m)

```matlab
function y = arrest_force_resolution(u,P) % 将左右索张力投影为纵横向合力，并按尾钩力臂计算偏航力矩。
%ARREST_FORCE_RESOLUTION Resolve cable tensions at the hook into CG loads.
% u = [TL TR uLx uLy uRx uRy psi].
forceX = u(1)*u(3)+u(2)*u(5); % 将左右张力分别乘各自纵向单位方向分量并求和，得到带方向的纵向索力N。
forceY = u(1)*u(4)+u(2)*u(6); % 将左右张力分别乘各自横向单位方向分量并求和，得到横向索合力N。
rx = -P.hookBehindCG_m*cos(u(7)); % 计算或保存尾钩相对质心力臂的纵向分量，单位m；位于后方时为负。
ry = -P.hookBehindCG_m*sin(u(7)); % 计算或保存尾钩相对质心力臂的横向分量，单位m。
momentZ = rx*forceY-ry*forceX; % 用二维叉积Mz=rx×Fy−ry×Fx计算索合力在尾钩处关于质心的偏航力矩，单位N·m。
y = [forceX forceY momentZ hypot(forceX,forceY)]; % 按[纵向力N,横向力N,偏航力矩N·m,合力幅值N]打包输出，hypot计算二维合力长度。
end % 结束当前将左右索张力投影为纵横向合力，并按尾钩力臂计算偏航力矩的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

左右对称时横向合力应接近抵消；一侧张力增加后同时影响横向与偏航。

建议一次只在软件副本改变一个参数：用同一组几何方向手算一次Fx/Fy/Mz，再与函数输出比较，注意rad和度的转换。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
