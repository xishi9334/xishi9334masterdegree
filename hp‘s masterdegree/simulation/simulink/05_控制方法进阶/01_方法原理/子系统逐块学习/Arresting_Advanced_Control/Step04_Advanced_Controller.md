# 进阶控制器（Step04_Advanced_Controller）：放索量（S）函数内部的完整离散控制链

对应模型：`Arresting_Advanced_Control.slx`；层级：`Arresting_Advanced_Control/Step04_Advanced_Controller`。中文名称、配图和模块连接说明于2026-11-18同步更新，参数值已与当前模型核对。本页原参数快照依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Arresting_Advanced_Control_5.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

12路输入先用于几何和距离速度包线计算。按C.method选择原引导、LQR/LQI或MPC；生成左右参考并作斜率/幅值限制，再做前馈PI、调度和抗饱和。放索量（S）函数Outputs读取保持的输出，Update用当前输入计算下一步，并把积分、参考、诊断保存在Dwork。

```text
内环Ts=5ms；MPC每10个内环步求解一次，周期50ms；保持输出带一个5ms离散延迟。模型外只有3个方块，主要算法在advanced_controller_step与advanced_mpc中。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

### 在放索量（S）函数里面再分七步看

1. **读取测量并重算几何**：u按[TL,TR,纵向位置（x）,横向位置（y）,纵向速度（vx）,横向速度（vy）,偏航角（psi）,r,omegaL,omegaR,tempL,tempR]排列。TL/TR是滤波张力N，位置m、速度m/s、角度rad、角速度rad/s、温度℃。arrest_geometry只取u(3:8)，参考管理只取质心纵向位置（x）和纵向速度（vx）。
2. **形成上层目标**：原引导使用横向位置（y）、横向速度（vy）、偏航角（psi）、r反馈；方法3改为LQR的Fy=−Kx；方法4增加横向积分，积分是参考0减横向位置（y）。工作点增益按纵向制动力插值，不能把增益调度当作物理阻尼变化。
3. **从力到参考张力**：除MPC外，上层目标经过几何分配器变成左右张力参考。LQI检查横向力饱和和实际可分配力，不可实现时暂停积分增长并泄漏。方法5每10个内环步求一次QP，中间保持上次参考。
4. **整形参考**：方法1～5先限制相对上一参考的增量，再作非负/幅值限制；停车释放另作清零。变化率80N/s配合5ms采样，单侧每步最多变化0.4N；这限制参考，不保证实际索力不会出现冲击。
5. **把参考变成命令**：先算Iff=Tref×r/(Kτ×eta)，再加Kp×张力误差和积分。调度方法按左右实测卷筒转速及索纵向投影调Kp/Ki，但不重置原积分状态。然后电流限幅，积分使用限幅前后差值反算。
6. **保存记忆**：z(1:2)是左右积分电流，z(3:4)是上一张力参考，z(5)是LQI横向积分，z(6:7)是MPC保持参考，z(8:11)是QP退出标记/毫秒耗时/松弛/残差，z(12)是调度计数。z不是飞机物理状态。
7. **按采样时序交给模型**：Outputs读HeldOutputs，Update才用当前输入调用步进函数并写回两组Dwork。t=0输出初始化为0，第一步算出的命令在下一控制周期可见。这解释了为什么图中测量改变后命令不是同一步立即跳变。

### MPC内部怎样继续往下看

按源程序顺序：组成8维状态[行程,纵向速度（vx）,横向位置（y）,横向速度（vy）,偏航角（psi）,r,TL,TR] → 每个预测步更新索方向 → 建立连续A/B/仿射项 → 用增广矩阵指数离散化 → 递推Phi/Gamma/offset → 写入目标与状态权重 → 加参考幅值及增量代价 → 建立幅值/变化率硬约束与状态软边界 → quadprog求解 → 检查退出标记与残差 → 只施加第一步参考。失败时使用带幅值/变化率限制的几何分配回退，并保留失败标记。

预测张力内环是0.12s滞后近似，30步×50ms=1.5s预测范围；软边界可以因松弛而放宽，不能解释为真实状态永不越界。下面完整源程序的每行注释对应上述计算顺序。

## 本模块与上层其他部件的实际连接

下面按父层模型中的实际连线列出接口，端口编号用于和模型核对。

| 来源部件 | 输出口 | 接收部件 | 输入口 |
|---|---:|---|---:|
| 测量状态向量 | 1 | 进阶控制器 | 1 |
| 进阶控制器 | 1 | 记录控制器诊断 | 1 |
| 进阶控制器 | 1 | 拆分命令和参考 | 1 |

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | 测量状态向量（measuredState） | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | 命令和参考向量（commandsAndReferences） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `C.Klqi` | [[19.1584916564489,47.659892667448794,-10.812683547223036,-2.7032710902997286,-1.5811388300841895],[17.9100337931015,34.24665332081502,-9.538585294600873,-4.218170992073445,-1.581138830084181],[17.611…（完整矩阵见本页配套参数快照） | 各制动力工作点对应的LQI反馈增益表；每行有5个增广状态增益。 |
| `C.Klqr` | [[14.433756729740619,41.278309617644915,-10.595916229915165,-3.3580268654221017],[14.433756729740592,30.896301622553256,-9.11855823780212,-4.4115398908867],[14.433756729740624,28.38347301675335,-7.993…（完整矩阵见本页配套参数快照） | 各制动力工作点对应的LQR反馈增益表；每行有4个状态增益。 |
| `C.Ts` | 0.005 | 内环离散采样周期，单位s；控制状态按该周期更新。 |
| `C.angleScale` | [0.65,0.8,1,1] | 索夹角对应的增益倍率；初始纵向控制能力较弱时减小内环增益。 |
| `C.forceGrid_N` | [5,15,25,40,55,75] | 用于设计侧向LQR/LQI的纵向制动力工作点，单位N。 |
| `C.forceMpcFailure` | false | 仅供验证使用的强制QP失败开关；开启后走明确记录失败的回退分支。 |
| `C.gainAngleBreakpoints` | [0,0.25,0.65,1] | 索方向纵向投影绝对值的调度断点；无量纲，范围0～1。 |
| `C.gainSpeedBreakpoints` | [0,30,100,200] | 卷筒角速度调度断点，单位rad/s；用于插值比例和积分增益倍率。 |
| `C.horizon` | 30 | 以参数函数与字段单位后缀为准；本值用于本页对应表达式。 |
| `C.kiScale` | [0.7,0.8,1,1.1] | 以参数函数与字段单位后缀为准；本值用于本页对应表达式。 |
| `C.kpScale` | [0.8,0.9,1.1,1.3] | 不同卷筒转速下的比例或积分增益倍率；无量纲；不同卷筒转速下的比例或积分增益倍率；无量纲。 |
| `C.lateralIntegralLeak_pS` | 0.05 | 横向积分泄漏系数，单位1/s；减轻长期饱和造成的状态积累。 |
| `C.lateralIntegralMax_ms` | 0.5 | 横向误差积分状态的绝对值上限，单位m·s；字段ms在这里不是毫秒。 |
| `C.method` | 0 | 05控制算法编号：0固定PI、1平滑PI、2调度PI、3 LQR、4 LQI、5约束MPC。 |
| `C.mpcGuidanceWeight` | 5 | 偏离原横向力引导的代价权重；缓解短预测时域中的过度纠偏。 |
| `C.mpcInputWeight` | 0.002 | 张力参考幅值的二次惩罚权重；相邻MPC控制步张力参考增量的二次惩罚权重。 |
| `C.mpcLateralSoftBound_m` | 1.2 | MPC预测横偏软边界，单位m。 |
| `C.mpcPredictedTensionMax_N` | 50 | MPC预测张力软边界，单位N；真实接索张力仍可能因模型误差超出。 |
| `C.mpcQ` | [[0.4,0,0,0,0,0,0,0],[0,7,0,0,0,0,0,0],[0,0,20,0,0,0,0,0],[0,0,0,8,0,0,0,0],[0,0,0,0,8,0,0,0],[0,0,0,0,0,1,0,0],[0,0,0,0,0,0,0.002,0],[0,0,0,0,0,0,0,0.002]] | 八维预测状态的代价矩阵，对应[行程,纵向速度（vx）,横向位置（y）,横向速度（vy）,偏航角（psi）,r,TL,TR]。 |
| `C.mpcRateWeight` | 0.08 | 以参数函数与字段单位后缀为准；本值用于本页对应表达式。 |
| `C.mpcSlackWeight` | 100000 | 共同无量纲松弛变量的二次惩罚权重；越大越不愿放宽预测软边界。 |
| `C.mpcTensionRate_Nps` | 80 | MPC参考变化率硬边界，单位N/s；乘上上层周期得到每步变化限值。 |
| `C.mpcTerminalFactor` | 4 | 预测末端状态代价放大系数；此处不是严格终端停车约束。 |
| `C.mpcTs` | 0.05 | MPC上层采样周期，单位s；应当是内环周期的整数倍；MPC预测步数；乘上mpcTs才得到以s表示的预测时域。 |
| `C.mpcYawSoftBound_rad` | 0.3490658503988659 | MPC预测偏航角软边界，单位rad。 |
| `C.referenceRate_Nps` | 80 | 运动期间每侧张力参考允许的最大变化率，单位N/s。 |
| `C.scheduledInner` | true | 是否在方法2～5中启用张力PI增益调度的开关。 |
| `C.tensionLag_s` | 0.12 | MPC内部张力闭环预测模型的一阶时间常数，单位s；不是已辨识的真实装置数据。 |
| `P.brakeTorqueConstant_NmPerA` | 7.5 | 转矩对电流的一阶比例系数，单位N·m/A；由参考额定点估算；右侧计算表达式在下一物理行继续。 |
| `P.controllerSampleTime_s` | 0.005 | 数字张力控制器采样周期，单位s；与物理积分步长不是同一概念。 |
| `P.currentCommandMax_A` | 0.4 | 每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。 |
| `P.currentCommandMin_A` | 0 | 每侧电流命令下限或上限，单位A；不直接等同于驱动器绝对额定能力。 |
| `P.drumRadius_m` | 0.1 | 卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。 |
| `P.gravity_mps2` | 9.80665 | 重力加速度，单位m/s²；用于滚阻和以g为单位的指标换算。 |
| `P.hookBehindCG_m` | 0.6 | 尾钩位于质心后方的距离，单位m；索横向力通过该力臂产生偏航力矩。 |
| `P.initialCGX_m` | 0.5991777208527442 | 根据初始偏航与尾钩力臂确定质心纵向初位置，使尾钩位于接索横跨线。 |
| `P.initialSpeed_mps` | 20 | 接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。 |
| `P.lateralDamping_Nspm` | 0.8 | 横向速度阻尼系数，单位N·s/m；当前为待辨识的轮地侧向近似。 |
| `P.lateralForceMax_N` | 12 | 期望横向索合力的绝对值上限，单位N。 |
| `P.lateralPositionGain_Npm` | 8 | 横向位移反馈增益，单位N/m；偏向左侧时提出向右回中的力。 |
| `P.lateralVelocityGain_Nspm` | 10 | 横向速度反馈增益，单位N·s/m；抑制横向运动。 |
| `P.longitudinalViscous_Nspm` | 0.02 | 纵向速度阻尼系数，单位N·s/m；产生与纵向速度相反的阻力。 |
| `P.mass_kg` | 20 | 无人机质量，单位kg；在动力学中把合力换算为加速度。 |
| `P.nominalDeceleration_mps2` | 2 | 名义减速度的正幅值，单位m/s²；由v0²/(2×停车距离)计算；右侧计算表达式在下一物理行继续。 |
| `P.rollingResistanceCoeff` | 0.012 | 无量纲滚动阻力系数；当前为待滑行试验辨识的工程假设。 |
| `P.stopSpeedThreshold_mps` | 0.05 | 低速释放及滚阻使能门限，单位m/s；03/05在纵向速度（vx）大于此值时施加滚阻，与0.10m/s停车统计阈值不同。 |
| `P.targetStopTime_s` | 10 | 名义停车时间，单位s；用于生成参考，不代表仿真被强制在此停车。 |
| `P.tensionAntiWindupGain_pS` | 20 | 电流饱和反算增益，单位1/s；把饱和前后命令差反馈至积分器。 |
| `P.tensionIntegratorMax_A` | 0.4 | 张力控制器积分电流状态的边界，单位A。 |
| `P.tensionIntegratorMin_A` | -0.2 | 张力控制器积分电流状态的边界，单位A。 |
| `P.tensionKi_ApNs` | 0.012 | 张力PI积分增益，单位A/(N·s)；积累张力误差以减小稳态偏差。 |
| `P.tensionKp_ApN` | 0.0025 | 张力PI比例增益，单位A/N；将瞬时张力误差转成电流修正。 |
| `P.tensionReferenceMax_N` | 30 | 左右张力参考的下限或上限，单位N；约束的是参考，不保证真实冲击张力不超限。 |
| `P.tensionReferenceMin_N` | 0 | 左右张力参考的下限或上限，单位N；约束的是参考，不保证真实冲击张力不超限。 |
| `P.transmissionEfficiency` | 0.95 | 无量纲传动效率；用于张力前馈到制动电流的换算。 |
| `P.yawAngleGain_NpRad` | 4 | 偏航角反馈增益，单位N/rad；符号需结合尾钩位于质心后方的力矩关系理解。 |
| `P.yawDamping_NmspRad` | 0.25 | 偏航角速度阻尼，单位N·m·s/rad；限制偏航振荡。 |
| `P.yawInertia_kgm2` | 1.8 | 无人机绕质心的偏航惯量，单位kg·m²；当前需由CAD或试验确认。 |
| `P.yawRateGain_NspRad` | 3 | 偏航角速度反馈增益，单位N·s/rad。 |

[完整参数矩阵快照](Step04_Advanced_Controller_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. 测量状态向量（measuredState）（SID 361）

类型：输入接口（`Inport`）。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：测量状态向量（measuredState） [out:1] → 离散进阶控制算法（Discrete_Algorithms） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. 离散进阶控制算法（Discrete_Algorithms）（SID 367）

类型：离散算法S函数（`M-S-Function`）。调用Level-2 放索量（S）函数 advanced_controller_sfun；Parameters给出P/C，Outputs与Update及Dwork决定离散执行时序，详见本页算法展开。

输入来源：测量状态向量（measuredState） [out:1] → 离散进阶控制算法（Discrete_Algorithms） [in:1]

输出去向：离散进阶控制算法（Discrete_Algorithms） [out:1] → 命令和参考向量（commandsAndReferences） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| FunctionName | advanced_controller_sfun | 字面设定或块内部规则，不是另一个待加载变量 |
| Parameters | P,C | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. 命令和参考向量（commandsAndReferences）（SID 362）

类型：输出接口（`Outport`）。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：离散进阶控制算法（Discrete_Algorithms） [out:1] → 命令和参考向量（commandsAndReferences） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| 离散进阶控制算法（Discrete_Algorithms） [out:1] | 命令和参考向量（commandsAndReferences） [in:1] |
| 测量状态向量（measuredState） [out:1] | 离散进阶控制算法（Discrete_Algorithms） [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### advanced_controller_sfun.m

[在程序目录打开源码](../../../02_模型与程序/advanced_controller_sfun.m)

```matlab
function advanced_controller_sfun(block) % 把控制步进函数封装成Simulink Level 2离散S函数，每个块实例独立保存状态。
% Level-2 discrete controller: explicit per-instance states, no persistents.
block.NumDialogPrms=2; % 声明S函数需要两个对话框参数：物理参数P与控制配置C；正常编译时必须同时提供。
% During block insertion FunctionName is assigned before Parameters. Only
% that editor-only initialization can temporarily have no dialog values.
sample=0.005; % 计算或保存S函数离散采样周期s；创建块尚未赋对话框参数时暂用0.005，正常编译由P提供。
try % 开始捕获本段可预期的编辑或参数访问异常；正常成功时直接继续，不将失败伪装成有效仿真结果。
    P=block.DialogPrm(1).Data; % 计算或保存当前模型物理、控制和统计参数结构P。
    if isstruct(P),sample=P.controllerSampleTime_s;end % 当条件“isstruct(P)”成立时执行本行分支；计算或保存S函数离散采样周期s；创建块尚未赋对话框参数时暂用0.005，正常编译由P提供。
catch % 进入紧邻try的异常处理分支；此处保留或处理原始错误信息，具体恢复动作见随后代码。
    % Actual compilation requires both dialog parameters and validates them.
end % 结束当前异常捕获区的语句块；返回上一层流程，不额外产生控制信号或数值状态。
block.NumInputPorts=1; block.NumOutputPorts=1; % 设定S函数输入或输出端口数量；这里用单个向量端口传递整组测量或命令；设定S函数输入或输出端口数量；这里用单个向量端口传递整组测量或命令。
block.SetPreCompInpPortInfoToDynamic; block.SetPreCompOutPortInfoToDynamic; % 先把S函数端口属性设为动态传播，随后再明确本模型输入12维、输出16维的固定接口；先把S函数端口属性设为动态传播，随后再明确本模型输入12维、输出16维的固定接口。
block.InputPort(1).Dimensions=12; block.InputPort(1).DirectFeedthrough=false; % 指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致；声明当前输出不直接依赖当前输入；输出使用上一控制步保持值，从结构上保留一个采样周期延迟并避免代数环。
block.OutputPort(1).Dimensions=16; % 指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致。
block.SampleTimes=[sample 0]; % 设定S函数离散采样周期与零相位偏移；该周期控制回调触发，不等于连续物理求解器的最大步长。
block.SimStateCompliance='DefaultSimState'; % 采用默认SimState状态保存规则，让Simulink按Dwork状态管理仿真状态恢复。
block.RegBlockMethod('PostPropagationSetup',@post); % 注册S函数的“PostPropagationSetup”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
block.RegBlockMethod('InitializeConditions',@init); % 注册S函数的“InitializeConditions”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
block.RegBlockMethod('Outputs',@outputs); % 注册S函数的“Outputs”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
block.RegBlockMethod('Update',@update); % 注册S函数的“Update”回调，使Simulink在维度传播、初始化、输出或离散更新阶段调用相应本地函数。
end % 结束当前把控制步进函数封装成Simulink Level 2离散S函数，每个块实例独立保存状态的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function post(b) % 在信号维度传播结束后为控制器分配独立Dwork离散状态。
b.NumDworks=2; % 为S函数声明两个独立Dwork区域：控制器离散记忆和上一控制步保持的输出。
b.Dwork(1).Name='ControllerMemory'; b.Dwork(1).Dimensions=12; % 给Dwork状态区命名，便于调试时区分积分、上次参考等控制记忆与保持输出；指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致。
b.Dwork(2).Name='HeldOutputs'; b.Dwork(2).Dimensions=16; % 给Dwork状态区命名，便于调试时区分积分、上次参考等控制记忆与保持输出；指定端口或Dwork状态的元素个数；维度必须与12维测量、12维记忆和16维输出的接口约定一致。
for k=1:2, b.Dwork(k).DatatypeID=0; b.Dwork(k).Complexity='Real'; b.Dwork(k).UsedAsDiscState=true; end % 令k遍历“1:2”，逐项处理1:2；将该Dwork设为double实数并标记为离散状态，使Simulink正确初始化、保存和更新每个控制器实例；将此Dwork声明为离散状态，避免不同实例或不同仿真之间共享隐式持久缓存。
end % 结束当前在信号维度传播结束后为控制器分配独立Dwork离散状态的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function init(b) % 在每次仿真开始或重置时清零控制记忆和保持输出。
b.Dwork(1).Data=zeros(12,1); b.Dwork(2).Data=zeros(16,1); % 在仿真开始时把对应状态区清零，防止上次仿真的积分、参考或诊断残留到新工况；在仿真开始时把对应状态区清零，防止上次仿真的积分、参考或诊断残留到新工况。
end % 结束当前在每次仿真开始或重置时清零控制记忆和保持输出的语句块；返回上一层流程，不额外产生控制信号或数值状态。
function outputs(b), b.OutputPort(1).Data=b.Dwork(2).Data; end % 把上一控制步保持的16维结果送到输出端口，显式保留一个控制周期延迟；同一物理行还完成其简短实现并结束该函数。
function update(b) % 在采样时刻读取测量、计算控制步并写回Dwork状态与保持输出。
[out,z]=advanced_controller_step(b.CurrentTime,b.InputPort(1).Data(:)',b.Dwork(1).Data, ... % 根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态；按函数签名分别取回out,z，~表示忽略该项输出。
    b.DialogPrm(1).Data,b.DialogPrm(2).Data); % 给控制步进函数传入该S函数实例的物理参数P与控制配置C；不是跨实例共享的隐藏持久状态。
b.Dwork(1).Data=z; b.Dwork(2).Data=out; % 在对应S函数回调中复制或保存实际向量数据；输出回调读取保持值，更新回调写入下一步状态和命令；在对应S函数回调中复制或保存实际向量数据；输出回调读取保持值，更新回调写入下一步状态和命令。
end % 结束当前在采样时刻读取测量、计算控制步并写回Dwork状态与保持输出的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

### advanced_controller_step.m

[在程序目录打开源码](../../../02_模型与程序/advanced_controller_step.m)

```matlab
function [out,z]=advanced_controller_step(t,u,z,P,C) % 根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态。
% Input: [TL TR x y vx vy psi r omegaL omegaR tempL tempR].
% State: [I_L I_R refL refR intY mpcRefL mpcRefR flag ms slack viol tick ...].
% Output: [iL iR refL refR vref Fy engage allocErr qpFlag qpMs slack qpViol kpL kpR intY method].
dt=C.Ts; method=C.method; % 取内环周期dt（s）及本次算法编号method；以下在相同采样周期上选择固定PI、调度或预测控制。
g=arrest_geometry([u(3:8)],P); % 将输入中的[x,y,vx,vy,psi,r]交给几何函数，得到两侧索长、变化率、单位方向及尾钩位置。
r=arrest_reference_manager([u(3) u(5)],P); % 用测量质心x和纵向速度vx生成[vRef,纵向制动力正幅值,行程]，后续上层分配使用该参考。
state=[u(4);u(6);u(7);u(8)]; % 组成4×1侧向状态[y,vy,psi,r]，分别为m、m/s、rad、rad/s，供LQR/LQI反馈。
fy=-P.lateralPositionGain_Npm*state(1)-P.lateralVelocityGain_Nspm*state(2) ... % 先由横偏与横向速度产生回中及阻尼力（N）；两项负号使其反抗现有偏移与横向运动，下一行继续叠加偏航反馈。
   +P.yawAngleGain_NpRad*state(3)+P.yawRateGain_NspRad*state(4); % 加入偏航角和偏航角速度反馈形成完整Fy；正号来自尾钩位于质心后方的耦合关系，不能照搬普通平移负反馈符号。
integralNew=z(5); % 先保留上一步横向积分状态z(5)，只有LQI分支才按照误差或泄漏更新它。
if method==3 || method==4 % 只有LQR或LQI方案才用工作点最优状态反馈替换原侧向引导；判定条件为“method==3 || method==4”。
    force=max(min(r(2),C.forceGrid_N(end)),C.forceGrid_N(1)); % 将纵向制动力限制在已设计增益表的首末工作点之间，避免interp1越界后返回NaN。
    if method==3 % LQR分支使用4维侧向状态，不加入横向积分；判定条件为“method==3”。
        K=interp1(C.forceGrid_N,C.Klqr,force,'linear'); % 按当前纵向制动力线性插值四个LQR状态增益，得到1×4反馈矩阵K。
        fy=-K*state; % 采用LQR负状态反馈Fy=−K[y,vy,psi,r]ᵀ，输出期望横向索力，单位N。
    else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
        K=interp1(C.forceGrid_N,C.Klqi,force,'linear'); % 按相同制动力工作点插值五个LQI增广状态增益，最后一项用于横向误差积分。
        % lqi uses integral(reference-output), hence the negative y update.
        integralNew=min(max(z(5)+dt*(-state(1)-C.lateralIntegralLeak_pS*z(5)), ... % 用前向欧拉积累参考0减实测y，同时按泄漏系数衰减旧积分；下一行把结果裁剪到积分上下界。
            -C.lateralIntegralMax_ms),C.lateralIntegralMax_ms); % 对横向积分施加对称幅值边界，单位m·s；这能限制积分状态，但并不单独保证非线性闭环稳定。
        fy=-K*[state;integralNew]; % 将4个侧向状态与1个积分状态组成5×1增广向量，通过LQI负反馈得到横向力N。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
fyUnsat=fy; fy=min(max(fy,-P.lateralForceMax_N),P.lateralForceMax_N); % 保存未限幅横向力，随后将Fy裁剪到±横向力上限；两者差异用于判断LQI是否因饱和而暂停积分。
a=arrest_tension_allocator([r(2) fy g(5:9) 2],P); % 把纵向制动力、Fy、四个索方向分量、尾钩x及模式2传入分配器，返回左右张力参考、渐入系数和分配误差。
desired=a(1:2); % 只取分配器前两项作为左右目标张力，单位N；此时尚未经过本控制步的参考斜率限制。
if method==4 % LQI分支需要检查横向积分在饱和或几何不可实现时是否应暂停增长；判定条件为“method==4”。
    achievable=g(6)*a(1)+g(8)*a(2); % 将左右张力参考分别乘其横向单位方向，计算当前几何下能够提供的横向合力N。
    % Freeze integral when a growing integral asks for unavailable force.
    if abs(fyUnsat-fy)>1e-6 || abs(achievable-fy)>0.5 % 判断“abs(fyUnsat-fy)>1e-6 || abs(achievable-fy)>0.5”；只有条件成立才执行随后的这一分支，用于根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态。
        integralNew=z(5)*exp(-C.lateralIntegralLeak_pS*dt); % 暂停加入新横偏误差，仅让已有积分按指数规律泄漏，缓解饱和后的积分滞留。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if method==5 % MPC方案需要按独立上层采样时钟求解并保持参考；判定条件为“method==5”。
    stride=round(C.mpcTs/dt); % 将MPC的50 ms周期除以内环5 ms周期，得到每10个内环步执行一次上层QP的调度倍数。
    if mod(round(z(12)),stride)==0 % 利用离散步计数器取余判断是否到达MPC更新时刻；其余内环时刻只保持上次参考。
        [desired,diag]=advanced_mpc(t,u,z(3:4),P,C); % 以当前时间、测量及上次已施加参考求解约束MPC；同时取得退出标记、耗时、松弛与约束残差。
        z(6:11)=[desired(:);diag(:)]; % 将2项上层参考和4项诊断存入6个离散记忆位置，使两次MPC求解之间仍能输出最近结果。
    else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
        desired=z(6:7)'; % 非MPC采样时刻读取保持的两侧参考，并转成行向量供内环计算；此处不重新求解QP。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
    fy=g(6)*desired(1)+g(8)*desired(2); % 将MPC给出的左右参考投影为当前横向力，用于统一日志与分配误差显示。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if method>=1 % 方法1～5采用参考平滑，固定PI基准不经过此处理；判定条件为“method>=1”。
    ref=z(3:4)'+min(max(desired-z(3:4)',-C.referenceRate_Nps*dt),C.referenceRate_Nps*dt); % 把本步目标与上次参考之差限制在±变化率×dt内，再加回旧参考；逐步逼近目标而不产生任意参考跳变。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    ref=desired; % 固定PI基准直接使用分配器目标，不引入参考平滑，作为与后续方案的公平比较起点。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
ref=min(max(ref,P.tensionReferenceMin_N),P.tensionReferenceMax_N); % 对左右张力参考再次执行非负及上限裁剪；限制的是命令参考，而非已经发生的真实机械冲击。
if u(5)<=P.stopSpeedThreshold_mps, ref=[0 0]; integralNew=0; end % 纵向速度降至制动释放阈值时把两侧参考和横向积分清零，进入停车终止处理；该清零不计入运动期间斜率指标。
kp=P.tensionKp_ApN*[1 1]; ki=P.tensionKi_ApNs*[1 1]; % 以同一名义张力PI参数初始化左右通道：Kp单位A/N，Ki单位A/(N·s)，后续可按各侧转速分别调度。
if method>=2 && C.scheduledInner % 只有调度方案且内环调度开关开启时才按卷筒速度和索路几何调整PI增益；判定条件为“method>=2 && C.scheduledInner”。
    speed=min(max(abs(u(9:10)),C.gainSpeedBreakpoints(1)),C.gainSpeedBreakpoints(end)); % 取左右卷筒角速度绝对值，并限制到调度断点范围，防止增益插值越界。
    angle=min(max(mean(abs(g([5 7]))),0),1); % 求两条索纵向单位方向绝对值的平均值，作为0～1的索路几何调度量；不是以rad表示的夹角。
    angleScale=interp1(C.gainAngleBreakpoints,C.angleScale,angle,'linear'); % 按索的纵向投影查得几何增益倍率，接索初期纵向力能力较弱时通常降低增益。
    kp=kp.*interp1(C.gainSpeedBreakpoints,C.kpScale,speed,'linear')*angleScale; % 分别用左右转速倍率与公共几何倍率修正比例增益；.*是逐通道相乘，不是矩阵乘法。
    ki=ki.*interp1(C.gainSpeedBreakpoints,C.kiScale,speed,'linear')*angleScale; % 同样修正左右积分增益，保留原积分状态而不因调度跳变而将积分清零。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
err=ref-u(1:2); % 计算左右张力参考减滤波实测张力的误差，单位N；正误差要求增加制动电流。
ff=ref*P.drumRadius_m/(P.brakeTorqueConstant_NmPerA*P.transmissionEfficiency); % 将张力参考经τ=T×r及电流转矩常数换成前馈电流A，并用效率补偿传动损失。
raw=ff+kp.*err+z(1:2)'; % 前馈电流、比例电流与积分电流相加，得到还未限幅的左右电流命令A。
cmd=min(max(raw,P.currentCommandMin_A),P.currentCommandMax_A); % 将两侧电流命令裁剪到允许上下界；独立安全层与执行器动态仍会在其后继续作用。
z(1:2)=min(max(z(1:2)+dt*(ki.*err+P.tensionAntiWindupGain_pS*(cmd-raw))', ... % 离散更新两侧积分电流：Ki×张力误差加上饱和差反算项；cmd−raw让积分朝消除饱和的方向回退，下一行施加状态限幅。
    P.tensionIntegratorMin_A),P.tensionIntegratorMax_A); % 把更新后的左右积分电流限制在独立积分状态上下界，单位A，避免长期饱和产生过大积分记忆。
if u(5)<=P.stopSpeedThreshold_mps, cmd=[0 0]; z(1:2)=0; end % 到达制动释放速度后同时清零电流输出和左右积分状态，避免停车后残留制动命令。
z(3:4)=ref(:); z(5)=integralNew; z(12)=z(12)+1; % 保存本步左右参考和横向积分，并把离散步计数加1，供下一步平滑及MPC周期调度使用。
out=[cmd ref r(1) fy a(3) norm(a(3)*[-r(2);fy]-[g(5) g(7);g(6) g(8)]*ref(:)) ... % 开始按统一顺序打包电流、张力参考、速度参考、横向力、渐入系数和二维分配残差；norm给出合力误差N。
    z(8:11)' kp integralNew method]'; % 继续追加4项MPC诊断、左右Kp、横向积分和方法编号，最后转成16×1列向量供Simulink输出。
assert(numel(out)==16 && all(isfinite(out)),'Invalid controller output'); % 同时验证输出维度为16且所有分量均有限；尺寸不符或NaN/Inf时立即报错，避免无效控制继续运行。
end % 结束当前根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

### advanced_mpc.m

[在程序目录打开源码](../../../02_模型与程序/advanced_mpc.m)

```matlab
function [command,diagnostic]=advanced_mpc(t,u,previous,P,C) % 构造带张力参考幅值、斜率与预测软边界的QP，并返回当前双侧参考和求解诊断。
% Successive geometry scheduling, affine prediction, 2 tension references.
% QP hard constraints: reference amplitude and per-upper-tick rate.
% Shared dimensionless slack softens predicted tension, y and yaw bounds.
N=C.horizon; h=C.mpcTs; nx=8; nu=2; % 定义预测步数N、上层周期h（s）、8维预测状态和每步2维左右张力参考，确定全部预测矩阵尺寸。
x=[u(3)-P.initialCGX_m;u(5);u(4);u(6);u(7);u(8);u(1);u(2)]; % 组成8×1初始预测状态[行程,vx,y,vy,psi,r,TL,TR]；行程减去初始质心x以统一停车距离零点。
F=eye(nx); G=zeros(nx,nu*N); affine=zeros(nx,1); % 从初始状态的单位传播、零控制响应和零仿射响应开始递推，F为8×8，G为8×2N。
Phi=zeros(nx*N,nx); Gamma=zeros(nx*N,nu*N); offset=zeros(nx*N,1); target=zeros(nx*N,1); % 预分配N步堆叠预测矩阵和目标：Phi为8N×8、Gamma为8N×2N，偏置和目标均为8N×1。
Q=zeros(nx*N); % 预分配8N×8N状态代价矩阵，稍后按每一步的预测几何写入相应8×8对角块。
for j=1:N % 令j遍历“1:N”，按预测时域逐步建立状态传播、控制传播和目标代价。
    future=j*h; % 当前预测步距现在的时间为j×h，单位s；用于外推位置与参考停车轨迹。
    xn=x(1)+max(x(2)*future-0.5*P.nominalDeceleration_mps2*future^2,0); % 按当前速度及名义减速度外推纵向行程，并使预计增加的行程不为负；用于更新未来索夹角。
    g=arrest_geometry([P.initialCGX_m+xn x(3) max(x(2)-P.nominalDeceleration_mps2*future,0) x(4:6)'],P); % 用预测纵向位置、当前横向姿态及非负预测速度重算索路；这是按预计几何调度的近似，不是完整非线性滚动优化。
    A=zeros(nx); B=zeros(nx,2); c=zeros(nx,1); % 为当前预测步建立连续模型ẋ=A×x+B×张力参考+c，分别预分配8×8、8×2和8×1矩阵。
    A(1,2)=1; A(2,2)=-P.longitudinalViscous_Nspm/P.mass_kg; % 行程导数等于vx；纵向速度导数包含−纵向阻尼/m×vx，对应A的第1、2行。
    A(2,7:8)=g([5 7])/P.mass_kg; % 将左右真实张力通过各索纵向方向投影并除以质量，得到它们对纵向加速度的作用。
    c(2)=-P.rollingResistanceCoeff*P.gravity_mps2; % 以负方向恒定项加入滚阻加速度−μg；预测中的此项是近似，不是停车后的接触静力学模型。
    A(3,4)=1; A(4,4)=-P.lateralDamping_Nspm/P.mass_kg; % 横向位置导数等于vy，横向速度受到−横向阻尼/m的衰减作用。
    A(4,7:8)=g([6 8])/P.mass_kg; % 将左右索张力的横向分量除以质量，写入横向加速度对张力的线性关系。
    A(5,6)=1; A(6,6)=-P.yawDamping_NmspRad/P.yawInertia_kgm2; % 偏航角导数等于r，偏航角速度受到−偏航阻尼/J的衰减作用。
    rx=-P.hookBehindCG_m*cos(x(5)); ry=-P.hookBehindCG_m*sin(x(5)); % 根据当前预测偏航角求尾钩相对质心的二维力臂，单位m；负号表示尾钩位于机体后方。
    A(6,7:8)=(rx*g([6 8])-ry*g([5 7]))/P.yawInertia_kgm2; % 用二维叉积rx×Fy−ry×Fx除以偏航惯量，得到左右张力分别引起的偏航角加速度。
    Fx=g([5 7])*x(7:8); Fy=g([6 8])*x(7:8); % 按当前张力工作点计算纵横向索合力N，供偏航方程对姿态的局部线性化使用。
    A(6,5)=P.hookBehindCG_m*(sin(x(5))*Fy+cos(x(5))*Fx)/P.yawInertia_kgm2; % 计算尾钩力矩对偏航角的局部导数并除以惯量，将纵向制动对偏航的恢复作用纳入预测模型。
    c(6)=-A(6,5)*x(5); % 补偿新增姿态线性项在当前工作点造成的常数偏移，使近似模型在此点保持一致而不重复计入力矩。
    A(7:8,7:8)=-eye(2)/C.tensionLag_s; B(7:8,:)=eye(2)/C.tensionLag_s; % 用Ṫ=(Tref−T)/τ近似两侧张力内环；τ来自预测配置，不是实物已辨识值。
    Z=expm([A B c;zeros(3,11)]*h); % 对11×11增广矩阵取指数，按零阶保持一次求出8状态、2输入和1常数项的离散传播。
    Ad=Z(1:nx,1:nx); Bd=Z(1:nx,nx+(1:nu)); cd=Z(1:nx,end); % 从增广指数矩阵取离散模型Ad（8×8）、Bd（8×2）和cd（8×1）。
    F=Ad*F; G=Ad*G; G(:,2*j-1:2*j)=G(:,2*j-1:2*j)+Bd; affine=Ad*affine+cd; % 递推自由状态、已布置的控制序列和仿射项传播，并把当前第j步控制输入Bd放到对应两列。
    rows=(j-1)*nx+(1:nx); Phi(rows,:)=F; Gamma(rows,:)=G; offset(rows)=affine; % 将第j步的8行传播关系写入堆叠矩阵，后续统一表达未来全部状态=Phi×当前状态+Gamma×控制序列+offset。
    % Penalize departure from the verified lateral force guidance as well as
    % raw state error; this prevents a short horizon from over-correcting y.
    guide=[0 0 P.lateralPositionGain_Npm P.lateralVelocityGain_Nspm ... % 开始组成横向力引导残差的线性系数，前两项不作用于纵向状态，接着加入横偏及横向速度反馈项。
        -P.yawAngleGain_NpRad -P.yawRateGain_NspRad g(6) g(8)]; % 加上偏航反馈的相反号及左右张力横向投影，使guide×预测状态表示实际横向索力减去原引导需求。
    Q(rows,rows)=C.mpcQ+C.mpcGuidanceWeight*(guide'*guide); % 当前预测步的代价由八状态权重与横向力引导误差平方两部分组成；guideᵀguide为8×8半正定矩阵。
    tr=min(t+future,P.targetStopTime_s); % 取未来绝对时间并限制在名义停车时刻以内，避免参考轨迹停车后又反向运动。
    target(rows)=[P.initialSpeed_mps*tr-0.5*P.nominalDeceleration_mps2*tr^2; ... % 设置预测目标的纵向行程为v0×时间−名义减速度×时间²/2，单位m；目标其余分量在下一行补齐。
        max(P.initialSpeed_mps-P.nominalDeceleration_mps2*tr,0);0;0;0;0;0;0]; % 目标速度为非负的v0−a×时间，侧向和偏航状态目标为0；末两项0与小张力权重共同抑制过大张力，并非强制张力必须为零。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
Q(end-nx+1:end,end-nx+1:end)=C.mpcTerminalFactor*Q(end-nx+1:end,end-nx+1:end); % 放大最后一个预测步的8×8代价块，提高对预测末端误差的重视，但没有添加硬停车终端约束。
D=kron(eye(N)-diag(ones(N-1,1),-1),eye(2)); % 构造2N×2N双侧一阶差分矩阵；D乘参考序列得到首步参考及后续相邻步的参考差。
prev=zeros(2*N,1); prev(1:2)=previous; % 只在前两项存上次实际参考，使D×未来参考−prev的首步也表示相对旧参考的真实增量。
H=2*(Gamma'*Q*Gamma+C.mpcInputWeight*eye(2*N)+C.mpcRateWeight*(D'*D)); % 展开状态误差、输入幅值和输入增量的二次代价，乘2以符合quadprog的0.5×UᵀHU记号。
f=2*(Gamma'*Q*(Phi*x+offset-target)-C.mpcRateWeight*D'*prev); % 展开目标函数对参考序列的一次项，包含自由响应误差及首步相对旧参考的变化率代价。
H=blkdiag((H+H')/2+1e-8*eye(2*N),2*C.mpcSlackWeight); f=[f;0]; % 对称化并轻微正则化H，再扩展一个共同松弛变量；松弛采用二次惩罚，其线性系数为0。
rate=C.mpcTensionRate_Nps*h; % 把每秒参考变化率N/s换为每个50 ms上层周期允许变化的张力N。
Aineq=[D zeros(2*N,1);-D zeros(2*N,1)]; bineq=[rate+prev;rate-prev]; % 用正反两组不等式表达−rate≤D×参考−prev≤rate；松弛列为0，因此参考变化率是硬约束。
% Normalize soft constraints so one common slack has a defined scale.
S=zeros(4,nx); S(1,7)=1/C.mpcPredictedTensionMax_N; S(2,8)=1/C.mpcPredictedTensionMax_N; % 开始构造4×8软边界选择矩阵，前两行分别按50 N参考尺度归一化左右预测张力。
S(3,3)=1/C.mpcLateralSoftBound_m; S(4,5)=1/C.mpcYawSoftBound_rad; % 后两行分别按允许横偏m和偏航rad归一化相应预测状态，使共同松弛具有统一无量纲意义。
select=kron(eye(N),S); SG=select*Gamma; sb=select*(Phi*x+offset); % 将4个归一化软边界复制到所有预测步，得到控制序列映射SG及自由响应sb。
Aineq=[Aineq;SG -ones(4*N,1);-SG -ones(4*N,1)]; % 为正反方向预测软边界追加不等式，松弛以负系数进入两组限制，因此增大松弛可以放宽边界。
bineq=[bineq;ones(4*N,1)-sb;ones(4*N,1)+sb]; % 把预测软边界右端统一设为归一化幅值1，并扣除或加上当前自由响应。
lower=[zeros(2*N,1);0]; upper=[P.tensionReferenceMax_N*ones(2*N,1);inf]; % 参考张力均在0～参考上限内，共同松弛非负且无有限上界；这约束的是决策变量，不是所有真实物理状态。
clock=tic; % 在quadprog调用前开始计时；此前构建模型和矩阵所用时间不包含在该耗时指标中。
if C.forceMpcFailure % 此开关只用于强制QP失败验证，开启后应明确记录−99并使用回退；判定条件为“C.forceMpcFailure”。
    solution=[]; flag=-99; % 人为测试时不调用优化器，明确设置空解及−99退出标记，随后验证回退逻辑。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    [solution,~,flag]=quadprog(H,f,Aineq,bineq,[],[],lower,upper,[],C.qpOptions); % 求解带线性不等式和变量边界的凸QP；此处没有等式约束，也未传入初始解，第三个输出为退出标记。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
elapsed=1000*toc(clock); violation=0; slack=0; % 将优化器耗时换为ms，并初始化约束残差与松弛记录；失败情况不会假装具有有效优化解。
if flag>0 && ~isempty(solution) % 只有优化器报告成功且返回非空解时，才继续校验约束残差；判定条件为“flag>0 && ~isempty(solution)”。
    violation=max([Aineq*solution-bineq;lower-solution;solution-upper;0]); % 检查解对全部不等式和变量上下界的最大违反量，额外0保证指标不会为负。
    if violation<=1e-5 % 约束最大残差不超过1e−5才接受优化解，否则即使退出标记为正也转入回退；判定条件为“violation<=1e-5”。
        command=solution(1:2)'; slack=solution(end); % 只施加最优控制序列的第一步左右参考，并记录最后一项共同松弛；其余未来控制步将在下次重新规划。
        diagnostic=[flag elapsed slack violation]; return % 打包退出标记、QP耗时、松弛和残差，并在可行解通过检查后立即返回，跳过回退分支。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
    flag=-98; % 即使优化器标记成功，只要残差不合格也改记为−98，并转入明确的失败回退。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
% Explicit non-optimizing fallback; retains amplitude and slew constraints.
r=arrest_reference_manager([u(3) u(5)],P); g=arrest_geometry(u(3:8),P); % 计算距离速度包线、纵向制动力参考和相对行程；结果保存为距离包线参考[vRef,纵向制动力N,行程m]；计算左右索长、变化率与方向，以及尾钩位置，供受力投影或未来几何调度使用；结果保存为10维索路几何结果：[lL,lR,lDotL,lDotR,uLx,uLy,uRx,uRy,xHook,yHook]。
fy=-P.lateralPositionGain_Npm*u(4)-P.lateralVelocityGain_Nspm*u(6) ... % 计算或保存期望横向索合力，单位N；正向左；表达式在下一行继续。
    +P.yawAngleGain_NpRad*u(7)+P.yawRateGain_NspRad*u(8); % 为QP失败回退的横向引导补齐偏航角和偏航角速度反馈，符号与后置尾钩的力矩约定一致。
a=arrest_tension_allocator([r(2) min(max(fy,-P.lateralForceMax_N),P.lateralForceMax_N) g(5:9) 2],P); % 按索方向正则化求解左右张力参考，并记录几何不可实现的合力残差；结果保存为读取出的纵向加速度时间序列对象，单位m/s²。
command=previous(:)'+min(max(a(1:2)-previous(:)',-rate),rate); % 求解失败后，以原几何张力分配为目标，但仍限制每个上层步相对旧参考的增量，避免回退命令跳变。
command=min(max(command,0),P.tensionReferenceMax_N); % 再次将回退参考限制在非负和张力参考上界内，维持输入幅值约束。
diagnostic=[flag elapsed slack violation]; % 返回失败状态及对应诊断；回退控制能运行并不表示QP已求解成功。
end % 结束当前构造带张力参考幅值、斜率与预测软边界的QP，并返回当前双侧参考和求解诊断的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

同时看controller_data的参考、电流、增益、方法号和QP诊断；同一个QP结果在多个内环步保持，不应重复计为多次求解。

建议一次只在软件副本改变一个参数：先运行方法0，再方法1比较参考整形；之后逐个比较调度、LQR、LQI、MPC，保持P不变。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
