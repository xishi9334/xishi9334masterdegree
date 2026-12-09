# 纵向速度与力参考（Step04_Longitudinal_Reference）：按剩余距离生成纵向目标

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step04_Longitudinal_Reference`。中文名称、配图和模块连接说明于2026-11-18同步更新，参数值已与当前模型核对。本页原参数快照依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_5.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

读取质心纵向位置（x）和速度；先减初始位置得到非负行程，按剩余距离生成速度包线。名义减速力扣除滚阻后加速度误差修正，最后限制到允许纵向力；低速释放时清零力要求。

```text
vref=v0·sqrt(max(1−行程/S,0))；Fref=clip(m·a_nom−Frr+Kv(v−vref),0,Fmax)。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 本模块与上层其他部件的实际连接

下面按父层模型中的实际连线列出接口，端口编号用于和模型核对。

| 来源部件 | 输出口 | 接收部件 | 输入口 |
|---|---:|---|---:|
| 纵向速度与力参考 | 3 | 仿真信号记录 | 1 |
| 纵向速度与力参考 | 2 | 左右张力分配 | 1 |
| 传感器滤波与采样 | 5 | 纵向速度与力参考 | 2 |
| 传感器滤波与采样 | 3 | 纵向速度与力参考 | 1 |
| 纵向速度与力参考 | 1 | 仿真信号记录 | 3 |

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | 纵向位置测量（xMeasured_m） | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | 纵向速度测量（vxMeasured_mps） | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | 参考纵向速度（speedReference_mps） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | 纵向力参考（longitudinalForceReference_N） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | 拦阻行程（travel_m） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.gravity_mps2` | 9.80665 | 重力加速度，单位m/s²；用于滚阻和以g为单位的指标换算。 |
| `P.initialCGX_m` | 0.5991777208527442 | 根据初始偏航与尾钩力臂确定质心纵向初位置，使尾钩位于接索横跨线。 |
| `P.initialSpeed_mps` | 20 | 接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。 |
| `P.longitudinalForceMax_N` | 75 | 纵向制动力参考上限，单位N；防止速度外层提出过大的制动要求。 |
| `P.mass_kg` | 20 | 无人机质量，单位kg；在动力学中把合力换算为加速度。 |
| `P.nominalDeceleration_mps2` | 2 | 名义减速度的正幅值，单位m/s²；由v0²/(2×停车距离)计算；右侧计算表达式在下一物理行继续。 |
| `P.rollingResistanceCoeff` | 0.012 | 无量纲滚动阻力系数；当前为待滑行试验辨识的工程假设。 |
| `P.speedFeedbackGain_Nspm` | 5 | 纵向速度误差转成制动力修正的增益，单位N·s/m。 |
| `P.stopSpeedThreshold_mps` | 0.05 | 低速释放及滚阻使能门限，单位m/s；03/05在纵向速度（vx）大于此值时施加滚阻，与0.10m/s停车统计阈值不同。 |
| `P.targetStopDistance_m` | 100 | 参考停车距离，单位m；用于距离速度包线和名义减速度计算。 |

[完整参数矩阵快照](Step04_Longitudinal_Reference_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. 纵向位置测量（xMeasured_m）（SID 95）

类型：输入接口（`Inport`）。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：纵向位置测量（xMeasured_m） [out:1] → 按端口打包输入（Pack） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. 纵向速度测量（vxMeasured_mps）（SID 96）

类型：输入接口（`Inport`）。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：纵向速度测量（vxMeasured_mps） [out:1] → 按端口打包输入（Pack） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. 按距离生成速度包线（Distance_Based_Profile）（SID 98）

类型：调用MATLAB函数（`MATLABFcn`）。执行 arrest_reference_manager(u,arresting_model_data('双侧张力与纠偏模型（Detailed_Dual_Brake_Arresting）'))；方块不是空壳，实际几何/分配/保护逻辑位于对应.m文件，见本页函数展开。

输入来源：按端口打包输入（Pack） [out:1] → 按距离生成速度包线（Distance_Based_Profile） [in:1]

输出去向：按距离生成速度包线（Distance_Based_Profile） [out:1] → 拆分信号（Unpack） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| MATLABFcn | arrest_reference_manager(u,arresting_model_data('双侧张力与纠偏模型（Detailed_Dual_Brake_Arresting）')) | 运行时表达式，输入到来后才计算 |
| OutputDimensions | 3 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. 按端口打包输入（Pack）（SID 97）

类型：信号打包（`Mux`）。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：纵向速度测量（vxMeasured_mps） [out:1] → 按端口打包输入（Pack） [in:2]；纵向位置测量（xMeasured_m） [out:1] → 按端口打包输入（Pack） [in:1]

输出去向：按端口打包输入（Pack） [out:1] → 按距离生成速度包线（Distance_Based_Profile） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. 拆分信号（Unpack）（SID 99）

类型：信号拆分（`Demux`）。按Outputs=3 将向量拆分为端口；顺序错位会把不同单位的信号接错。

输入来源：按距离生成速度包线（Distance_Based_Profile） [out:1] → 拆分信号（Unpack） [in:1]

输出去向：拆分信号（Unpack） [out:3] → 拦阻行程（travel_m） [in:1]；拆分信号（Unpack） [out:2] → 纵向力参考（longitudinalForceReference_N） [in:1]；拆分信号（Unpack） [out:1] → 参考纵向速度（speedReference_mps） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Outputs | 3 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. 参考纵向速度（speedReference_mps）（SID 100）

类型：输出接口（`Outport`）。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：拆分信号（Unpack） [out:1] → 参考纵向速度（speedReference_mps） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. 纵向力参考（longitudinalForceReference_N）（SID 101）

类型：输出接口（`Outport`）。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：拆分信号（Unpack） [out:2] → 纵向力参考（longitudinalForceReference_N） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. 拦阻行程（travel_m）（SID 102）

类型：输出接口（`Outport`）。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：拆分信号（Unpack） [out:3] → 拦阻行程（travel_m） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| 按距离生成速度包线（Distance_Based_Profile） [out:1] | 拆分信号（Unpack） [in:1] |
| 纵向速度测量（vxMeasured_mps） [out:1] | 按端口打包输入（Pack） [in:2] |
| 纵向位置测量（xMeasured_m） [out:1] | 按端口打包输入（Pack） [in:1] |
| 拆分信号（Unpack） [out:3] | 拦阻行程（travel_m） [in:1] |
| 拆分信号（Unpack） [out:2] | 纵向力参考（longitudinalForceReference_N） [in:1] |
| 拆分信号（Unpack） [out:1] | 参考纵向速度（speedReference_mps） [in:1] |
| 按端口打包输入（Pack） [out:1] | 按距离生成速度包线（Distance_Based_Profile） [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### arrest_reference_manager.m

[在程序目录打开源码](../../../02_模型与参数/arrest_reference_manager.m)

```matlab
function y = arrest_reference_manager(u,P) % 从纵向位置与速度生成距离速度包线、制动力参考和行程。
%ARREST_REFERENCE_MANAGER Distance-based speed and braking-force reference.
% u = [xCG vx].  A constant-deceleration speed envelope is used.
xTravel = max(u(1)-P.initialCGX_m,0); % 由质心纵坐标减初始位置得到行程m，负值截为0，使速度包线从接索起点开始计算。
vx = max(u(2),0); % 读取纵向速度m/s并把负数截为0，当前参考管理只处理向前滑跑与停车。
remainingRatio = max(1-xTravel/P.targetStopDistance_m,0); % 将剩余停车距离除以目标距离形成无量纲比例；超过目标距离后置0，避免后续平方根出现负数。
vRef = P.initialSpeed_mps*sqrt(remainingRatio); % 计算或保存按距离包线计算的参考纵向速度，单位m/s。

rollingForce = P.rollingResistanceCoeff*P.mass_kg*P.gravity_mps2; % 计算或保存滚动阻力幅值，单位N。
feedforwardForce = P.mass_kg*P.nominalDeceleration_mps2-rollingForce; % 计算或保存名义减速需求扣除滚阻后的制动力前馈，单位N。
feedbackForce = P.speedFeedbackGain_Nspm*(vx-vRef); % 计算或保存实际速度相对包线速度产生的制动力修正，单位N。
forceRef = min(max(feedforwardForce+feedbackForce,0), ... % 取最小值或施加上界，具体含义由当前指标或限幅上下文确定；结果保存为纵向制动力参考正幅值，单位N；经过0和最大力限制。
    P.longitudinalForceMax_N); % 完成纵向制动力上限裁剪；上一行max已将下界限制为0，避免提出负的制动幅值。
if vx <= P.stopSpeedThreshold_mps % 判断“vx <= P.stopSpeedThreshold_mps”；只有条件成立才执行随后的这一分支，用于从纵向位置与速度生成距离速度包线、制动力参考和行程。
    forceRef = 0; % 计算或保存纵向制动力参考正幅值，单位N；经过0和最大力限制。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
y = [vRef forceRef xTravel]; % 输出[距离速度参考m/s,纵向制动力正幅值N,相对纵向行程m]，供根层控制与日志使用。
end % 结束当前从纵向位置与速度生成距离速度包线、制动力参考和行程的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

观察实际速度相对距离包线偏高时制动力要求如何增加；Fref是正幅值，后续分配时才赋予负纵向位置（x）方向。

建议一次只在软件副本改变一个参数：只修改目标停车距离，比较包线和制动力需求；不能仅改一个派生字段后假定所有量已同步重算。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
