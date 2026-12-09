# Step02_Cable_Geometry：由质心状态重建尾钩与索路

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step02_Cable_Geometry`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_3.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

将x、y、vx、vy、psi、r按接口顺序打包。挂钩相对质心力臂随psi旋转，挂钩速度还包含偏航转动项。由挂钩到左右固定导向点的向量求长度、单位方向，再用挂钩速度求长度变化率。解包端口顺序必须与函数输出顺序一致。

```text
rh=[−h cosψ,−h sinψ]；vh=[vx−r·rh_y,vy+r·rh_x]；ui=(pi−ph)/li；lDot_i=−ui·vh。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | x_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | y_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | vx_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | vy_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 5 | psi_rad | 由父层连线提供；内部去向见连接表 |
| 输入 | 6 | yawRate_radps | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | lengthLeft_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | lengthRight_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | lengthRateLeft_mps | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | lengthRateRight_mps | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 5 | uLx | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 6 | uLy | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 7 | uRx | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 8 | uRy | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 9 | xHook_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 10 | yHook_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.anchorX_m` | 0 | 固定导向点的纵向坐标，单位m。 |
| `P.geometryEpsilon_m` | 0.0001 | 索长计算的最小正数，单位m；防止长度归一化时除以零。 |
| `P.hookBehindCG_m` | 0.6 | 尾钩位于质心后方的距离，单位m；索横向力通过该力臂产生偏航力矩。 |
| `P.leftAnchorY_m` | 5 | 左侧固定导向点横向坐标，单位m。 |
| `P.rightAnchorY_m` | -5 | 右侧固定导向点横向坐标，单位m。 |

[完整参数矩阵快照](Step02_Cable_Geometry_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. x_m（SID 50）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：x_m [out:1] → Pack_States [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. y_m（SID 51）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：y_m [out:1] → Pack_States [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. vx_mps（SID 52）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vx_mps [out:1] → Pack_States [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. vy_mps（SID 53）

类型：`Inport`。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vy_mps [out:1] → Pack_States [in:4]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. psi_rad（SID 54）

类型：`Inport`。本层输入接口，端口号 5；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：psi_rad [out:1] → Pack_States [in:5]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. yawRate_radps（SID 55）

类型：`Inport`。本层输入接口，端口号 6；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：yawRate_radps [out:1] → Pack_States [in:6]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. Nonlinear_Hook_Geometry（SID 57）

类型：`MATLABFcn`。执行 arrest_geometry(u,arresting_model_data('Detailed_Dual_Brake_Arresting'))；方块不是空壳，实际几何/分配/保护逻辑位于对应.m文件，见本页函数展开。

输入来源：Pack_States [out:1] → Nonlinear_Hook_Geometry [in:1]

输出去向：Nonlinear_Hook_Geometry [out:1] → Unpack_Geometry [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| MATLABFcn | arrest_geometry(u,arresting_model_data('Detailed_Dual_Brake_Arresting')) | 运行时表达式，输入到来后才计算 |
| OutputDimensions | 10 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. Pack_States（SID 56）

类型：`Mux`。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：x_m [out:1] → Pack_States [in:1]；y_m [out:1] → Pack_States [in:2]；vy_mps [out:1] → Pack_States [in:4]；vx_mps [out:1] → Pack_States [in:3]；psi_rad [out:1] → Pack_States [in:5]；yawRate_radps [out:1] → Pack_States [in:6]

输出去向：Pack_States [out:1] → Nonlinear_Hook_Geometry [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 6 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. Unpack_Geometry（SID 58）

类型：`Demux`。按Outputs=10 将向量拆分为端口；顺序错位会把不同单位的信号接错。

输入来源：Nonlinear_Hook_Geometry [out:1] → Unpack_Geometry [in:1]

输出去向：Unpack_Geometry [out:2] → lengthRight_m [in:1]；Unpack_Geometry [out:4] → lengthRateRight_mps [in:1]；Unpack_Geometry [out:1] → lengthLeft_m [in:1]；Unpack_Geometry [out:3] → lengthRateLeft_mps [in:1]；Unpack_Geometry [out:9] → xHook_m [in:1]；Unpack_Geometry [out:5] → uLx [in:1]；Unpack_Geometry [out:6] → uLy [in:1]；Unpack_Geometry [out:7] → uRx [in:1]；Unpack_Geometry [out:8] → uRy [in:1]；Unpack_Geometry [out:10] → yHook_m [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Outputs | 10 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. lengthLeft_m（SID 59）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:1] → lengthLeft_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. lengthRight_m（SID 60）

类型：`Outport`。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:2] → lengthRight_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. lengthRateLeft_mps（SID 61）

类型：`Outport`。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:3] → lengthRateLeft_mps [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. lengthRateRight_mps（SID 62）

类型：`Outport`。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:4] → lengthRateRight_mps [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. uLx（SID 63）

类型：`Outport`。本层输出接口，端口号 5；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:5] → uLx [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. uLy（SID 64）

类型：`Outport`。本层输出接口，端口号 6；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:6] → uLy [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 16. uRx（SID 65）

类型：`Outport`。本层输出接口，端口号 7；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:7] → uRx [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 17. uRy（SID 66）

类型：`Outport`。本层输出接口，端口号 8；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:8] → uRy [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. xHook_m（SID 67）

类型：`Outport`。本层输出接口，端口号 9；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:9] → xHook_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 9 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. yHook_m（SID 68）

类型：`Outport`。本层输出接口，端口号 10；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Unpack_Geometry [out:10] → yHook_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 10 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| Unpack_Geometry [out:2] | lengthRight_m [in:1] |
| x_m [out:1] | Pack_States [in:1] |
| Unpack_Geometry [out:4] | lengthRateRight_mps [in:1] |
| Pack_States [out:1] | Nonlinear_Hook_Geometry [in:1] |
| y_m [out:1] | Pack_States [in:2] |
| vy_mps [out:1] | Pack_States [in:4] |
| vx_mps [out:1] | Pack_States [in:3] |
| psi_rad [out:1] | Pack_States [in:5] |
| yawRate_radps [out:1] | Pack_States [in:6] |
| Nonlinear_Hook_Geometry [out:1] | Unpack_Geometry [in:1] |
| Unpack_Geometry [out:1] | lengthLeft_m [in:1] |
| Unpack_Geometry [out:3] | lengthRateLeft_mps [in:1] |
| Unpack_Geometry [out:9] | xHook_m [in:1] |
| Unpack_Geometry [out:5] | uLx [in:1] |
| Unpack_Geometry [out:6] | uLy [in:1] |
| Unpack_Geometry [out:7] | uRx [in:1] |
| Unpack_Geometry [out:8] | uRy [in:1] |
| Unpack_Geometry [out:10] | yHook_m [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### arrest_geometry.m

[在程序目录打开源码](../../../02_模型与参数/arrest_geometry.m)

```matlab
function y = arrest_geometry(u,P) % 把质心位置、速度与姿态换算为尾钩位置、左右索长、索长变化率及单位方向。
%ARREST_GEOMETRY Cable lengths, rates and force directions.
% u = [x y vx vy psi yawRate].  The hook is behind the CG.
x = u(1); lat = u(2); vx = u(3); vy = u(4); % 计算或保存测量质心纵向坐标，单位m；计算或保存质心横向坐标，单位m；计算或保存测量质心纵向速度，单位m/s；计算或保存横向速度，单位m/s。
psi = u(5); yawRate = u(6); % 计算或保存偏航角，单位rad；计算或保存偏航角速度，单位rad/s。

rx = -P.hookBehindCG_m*cos(psi); % 计算或保存尾钩相对质心力臂的纵向分量，单位m；位于后方时为负。
ry = -P.hookBehindCG_m*sin(psi); % 计算或保存尾钩相对质心力臂的横向分量，单位m。
xHook = x + rx; % 计算或保存尾钩纵向位置，单位m。
yHook = lat + ry; % 计算或保存尾钩横向位置，单位m。
vxHook = vx - yawRate*ry; % 计算或保存由质心平动与偏航转动共同产生的尾钩纵向速度，单位m/s。
vyHook = vy + yawRate*rx; % 计算或保存尾钩横向速度，单位m/s。

[lL,lDotL,uLx,uLy] = branch(P.anchorX_m,P.leftAnchorY_m, ... % 计算单条索从尾钩指向导向点的单位方向、长度及长度变化率；按函数签名分别取回lL,lDotL,uLx,uLy，~表示忽略该项输出。
    xHook,yHook,vxHook,vyHook,P.geometryEpsilon_m); % 为上一行的单侧索几何函数补齐尾钩位置、速度和最小索长保护值，确保长度归一化时不除零。
[lR,lDotR,uRx,uRy] = branch(P.anchorX_m,P.rightAnchorY_m, ... % 计算单条索从尾钩指向导向点的单位方向、长度及长度变化率；按函数签名分别取回lR,lDotR,uRx,uRy，~表示忽略该项输出。
    xHook,yHook,vxHook,vyHook,P.geometryEpsilon_m); % 为上一行的单侧索几何函数补齐尾钩位置、速度和最小索长保护值，确保长度归一化时不除零。

y = [lL lR lDotL lDotR uLx uLy uRx uRy xHook yHook]; % 按固定10通道顺序输出左右索长m、长度变化率m/s、四个单位方向分量与尾钩位置m，必须与解包端口一致。
end % 结束当前把质心位置、速度与姿态换算为尾钩位置、左右索长、索长变化率及单位方向的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function [len,lenRate,ux,uy] = branch(ax,ay,xh,yh,vxh,vyh,epsLen) % 计算单条索从尾钩指向导向点的单位方向、长度及长度变化率。
% Unit vector points from hook toward the fixed fairlead.
dx = ax-xh; % 计算或保存固定导向点减尾钩的纵向位移m。
dy = ay-yh; % 计算或保存固定导向点减尾钩的横向位移m。
len = max(hypot(dx,dy),epsLen); % 用勾股距离求索路长度m，并以epsLen作为最小值；这样后续计算单位方向和长度变化率时不会除以零。
ux = dx/len; % 计算或保存从尾钩指向导向点的索单位方向纵向分量。
uy = dy/len; % 计算或保存索单位方向横向分量。
% d|hook-anchor|/dt; anchors are stationary.
lenRate = ((xh-ax)*vxh + (yh-ay)*vyh)/len; % 计算或保存索长变化率，单位m/s；正值表示几何索路增长。
end % 结束当前计算单条索从尾钩指向导向点的单位方向、长度及长度变化率的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

观察初始尾钩x接近横跨线、左右索长因偏心不同；长度变化率的正号表示索路增长。

建议一次只在软件副本改变一个参数：把初始横偏和偏航同时反号，左右几何量应交换，横向方向分量相应反号。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
