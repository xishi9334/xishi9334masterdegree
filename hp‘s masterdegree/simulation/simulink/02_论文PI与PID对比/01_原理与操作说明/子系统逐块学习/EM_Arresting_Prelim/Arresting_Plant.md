# 一维拦阻动力学（Arresting_Plant）：论文式一维对称对象的内部运动

对应模型：`EM_Arresting_Prelim.slx`；层级：`EM_Arresting_Prelim/Arresting_Plant`。中文名称、配图和模块连接说明于2026-11-18同步更新，参数值已与当前模型核对。本页原参数快照依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/EM_Arresting_Prelim_2.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

位置经几何函数求索的几何增长量及投影速度；减去卷筒放索得到等效伸长和伸长速度，形成含预张力的弹簧阻尼力；再经二阶索力模态及只受拉限制得到单侧张力。左右两侧纵向投影进入飞机加速度。卷筒受张力转矩、控制转矩及损耗驱动。

```text
Sg=sqrt(x²+Lo²)−Lo；Fbase=F0+k(Sg−S)+c(Vsg−rω)；qDDot+2ζωn qDot+ωn²q=ωn²Fbase；Ma·a=FH−2x/sqrt(x²+Lo²)·Fc。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 本模块与上层其他部件的实际连接

下面按父层模型中的实际连线列出接口，端口编号用于和模型核对。

| 来源部件 | 输出口 | 接收部件 | 输入口 |
|---|---:|---|---:|
| 一维拦阻动力学 | 3 | 放索量 | 1 |
| 一维拦阻动力学 | 8 | 索伸长 | 1 |
| 一维拦阻动力学 | 7 | 飞机加速度 | 1 |
| 一维拦阻动力学 | 6 | 索张力 | 1 |
| 参考生成与速度控制 | 2 | 一维拦阻动力学 | 2 |
| 参考生成与速度控制 | 1 | 一维拦阻动力学 | 1 |
| 一维拦阻动力学 | 5 | 参考生成与速度控制 | 4 |
| 一维拦阻动力学 | 4 | 参考生成与速度控制 | 3 |
| 一维拦阻动力学 | 4 | 卷筒角速度 | 1 |
| 一维拦阻动力学 | 2 | 参考生成与速度控制 | 2 |
| 一维拦阻动力学 | 2 | 飞机纵向速度 | 1 |
| 一维拦阻动力学 | 1 | 参考生成与速度控制 | 1 |
| 一维拦阻动力学 | 1 | 纵向位置 | 1 |

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | 命令力矩（Tcmd） | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | 索路长度变化率（xiDot） | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | 纵向位置（x） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | 飞机纵向速度（Va） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | 放索量（S） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | 卷筒角速度（omega） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 5 | 索路几何伸长（xi） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 6 | 索张力（tension） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 7 | 飞机加速度（accel） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 8 | 索伸长（extension） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.BDrum` | 180 | 卷筒黏性阻尼，单位N·m·s/rad；产生反向损耗转矩。 |
| `P.FH` | 0 | 作用于纵向的其他合力，单位N；02忽略该项，04用负值近似滚动阻力。 |
| `P.JDrum` | 1450 | 卷筒及传动折算惯量，单位kg·m²；显著影响接索瞬间的放索响应。 |
| `P.Lo` | 15 | 左右导向点间距的一半，单位m；决定索夹角与横向控制能力。 |
| `P.Ma` | 24000 | 无人机质量，单位kg；在动力学中把合力换算为加速度。 |
| `P.V0` | 80 | 接索初始纵向速度，单位m/s；决定初始动能和参考停车轨迹。 |
| `P.cableDamping` | 3000 | 等效索的轴向阻尼，单位N·s/m；将相对伸长速度转成阻尼力。 |
| `P.cableStiffness` | 52500 | 等效索及串联缓冲器的轴向刚度，单位N/m；尚需拉伸试验辨识。 |
| `P.integratorLimit` | 40 | 论文式速度环积分状态的幅值界限；属于状态限幅，不等于完整跟踪抗饱和。 |
| `P.rDrum` | 0.75 | 卷筒有效半径，单位m；在张力与转矩、放索速度与角速度之间换算。 |
| `P.tensionPreload` | 80000 | 每侧等效预张力，单位N；是论文式一维模型的初始建模假设。 |
| `P.waveDamping` | 0.03 | 等效索力模态的无量纲阻尼比；影响冲击与衰减振荡。 |
| `P.waveOmega` | 81.68140899333463 | 把等效模态频率换成角频率2πf，单位rad/s。 |
| `P.x0` | 0 | 纵向位置初值，单位m；04统计停车距离时需减去该初值。 |

[完整参数矩阵快照](Arresting_Plant_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. 命令力矩（Tcmd）（SID 17）

类型：输入接口（`Inport`）。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：命令力矩（Tcmd） [out:1] → 卷筒净力矩（Drum_Torque_Balance） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. 索路长度变化率（xiDot）（SID 18）

类型：输入接口（`Inport`）。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：索路长度变化率（xiDot） [out:1] → 速度误差积分状态（PI_State） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. 飞机加速度（Aircraft_Acceleration）（SID 85）

类型：增益（`Gain`）。输出=输入×增益 1/P.Ma。用于单位换算或物理系数，不是独立状态。

输入来源：飞机合力（Aircraft_Force_Balance） [out:1] → 飞机加速度（Aircraft_Acceleration） [in:1]

输出去向：飞机加速度（Aircraft_Acceleration） [out:1] → 飞机纵向速度（Aircraft_Speed_State） [in:1]；飞机加速度（Aircraft_Acceleration） [out:1] → 飞机加速度（accel） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.Ma | 4.1666666666666665e-05 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. 飞机合力（Aircraft_Force_Balance）（SID 84）

类型：求和或求差（`Sum`）。按输入端口顺序执行 ++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：双侧索力合计（Two_Cable_Sides） [out:1] → 飞机合力（Aircraft_Force_Balance） [in:2]；飞机纵向合力（Aircraft_Resultant_Force） [out:1] → 飞机合力（Aircraft_Force_Balance） [in:1]

输出去向：飞机合力（Aircraft_Force_Balance） [out:1] → 飞机加速度（Aircraft_Acceleration） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | ++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. 飞机纵向合力（Aircraft_Resultant_Force）（SID 83）

类型：常量（`Constant`）。持续输出 P.FH；若表达式引用P，应修改参数函数并刷新本阶段START，而不是误改基础工作区。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：飞机纵向合力（Aircraft_Resultant_Force） [out:1] → 飞机合力（Aircraft_Force_Balance） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Value | P.FH | 0 |
| SampleTime | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. 飞机纵向速度（Aircraft_Speed_State）（SID 59）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.V0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：飞机加速度（Aircraft_Acceleration） [out:1] → 飞机纵向速度（Aircraft_Speed_State） [in:1]

输出去向：飞机纵向速度（Aircraft_Speed_State） [out:1] → 纵向位置（Position_State） [in:1]；飞机纵向速度（Aircraft_Speed_State） [out:1] → 索路几何放出速度（Geometric_Payout_Speed） [in:2]；飞机纵向速度（Aircraft_Speed_State） [out:1] → 飞机纵向速度（Va） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.V0 | 80 |
| LowerSaturationLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | P.V0 | 80 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. 预张力与弹阻力合成（Base_Cable_Tension）（SID 74）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：索阻尼张力（Damping_Tension） [out:1] → 预张力与弹阻力合成（Base_Cable_Tension） [in:3]；索弹性张力（Elastic_Tension） [out:1] → 预张力与弹阻力合成（Base_Cable_Tension） [in:2]；索预张力（Cable_Preload） [out:1] → 预张力与弹阻力合成（Base_Cable_Tension） [in:1]

输出去向：预张力与弹阻力合成（Base_Cable_Tension） [out:1] → 索只受拉限制（Unilateral_Base_Tension） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. 索伸长（Cable_Extension）（SID 69）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：索路几何放出量（Geometric_Payout） [out:1] → 索伸长（Cable_Extension） [in:1]；放索量（Cable_Payout_State） [out:1] → 索伸长（Cable_Extension） [in:2]

输出去向：索伸长（Cable_Extension） [out:1] → 索伸长（extension） [in:1]；索伸长（Cable_Extension） [out:1] → 索弹性张力（Elastic_Tension） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. 放索量（Cable_Payout_State）（SID 60）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：卷筒表面线速度（Drum_to_Payout_Speed） [out:1] → 放索量（Cable_Payout_State） [in:1]

输出去向：放索量（Cable_Payout_State） [out:1] → 放索量（S） [in:1]；放索量（Cable_Payout_State） [out:1] → 索伸长（Cable_Extension） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerSaturationLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. 索预张力（Cable_Preload）（SID 73）

类型：常量（`Constant`）。持续输出 P.tensionPreload；若表达式引用P，应修改参数函数并刷新本阶段START，而不是误改基础工作区。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：索预张力（Cable_Preload） [out:1] → 预张力与弹阻力合成（Base_Cable_Tension） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Value | P.tensionPreload | 80000 |
| SampleTime | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. 索拉力矩（Cable_Torque）（SID 86）

类型：增益（`Gain`）。输出=输入×增益 P.rDrum。用于单位换算或物理系数，不是独立状态。

输入来源：索只受拉限制（Unilateral_Cable_Tension） [out:1] → 索拉力矩（Cable_Torque） [in:1]

输出去向：索拉力矩（Cable_Torque） [out:1] → 卷筒净力矩（Drum_Torque_Balance） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.rDrum | 0.75 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. 索阻尼张力（Damping_Tension）（SID 72）

类型：增益（`Gain`）。输出=输入×增益 P.cableDamping。用于单位换算或物理系数，不是独立状态。

输入来源：索伸长速度（Relative_Cable_Speed） [out:1] → 索阻尼张力（Damping_Tension） [in:1]

输出去向：索阻尼张力（Damping_Tension） [out:1] → 预张力与弹阻力合成（Base_Cable_Tension） [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.cableDamping | 3000 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. 卷筒角加速度（Drum_Acceleration）（SID 89）

类型：增益（`Gain`）。输出=输入×增益 1/P.JDrum。用于单位换算或物理系数，不是独立状态。

输入来源：卷筒净力矩（Drum_Torque_Balance） [out:1] → 卷筒角加速度（Drum_Acceleration） [in:1]

输出去向：卷筒角加速度（Drum_Acceleration） [out:1] → 卷筒角速度（Drum_Speed_State） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.JDrum | 0.000689655172413793 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. 卷筒角速度（Drum_Speed_State）（SID 61）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：卷筒角加速度（Drum_Acceleration） [out:1] → 卷筒角速度（Drum_Speed_State） [in:1]

输出去向：卷筒角速度（Drum_Speed_State） [out:1] → 卷筒角速度（omega） [in:1]；卷筒角速度（Drum_Speed_State） [out:1] → 卷筒表面线速度（Drum_to_Payout_Speed） [in:1]；卷筒角速度（Drum_Speed_State） [out:1] → 卷筒黏性阻力矩（Drum_Viscous_Torque） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerSaturationLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. 卷筒净力矩（Drum_Torque_Balance）（SID 88）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +++；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：卷筒黏性阻力矩（Drum_Viscous_Torque） [out:1] → 卷筒净力矩（Drum_Torque_Balance） [in:3]；索拉力矩（Cable_Torque） [out:1] → 卷筒净力矩（Drum_Torque_Balance） [in:2]；命令力矩（Tcmd） [out:1] → 卷筒净力矩（Drum_Torque_Balance） [in:1]

输出去向：卷筒净力矩（Drum_Torque_Balance） [out:1] → 卷筒角加速度（Drum_Acceleration） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +++ | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 16. 卷筒黏性阻力矩（Drum_Viscous_Torque）（SID 87）

类型：增益（`Gain`）。输出=输入×增益 -P.BDrum。用于单位换算或物理系数，不是独立状态。

输入来源：卷筒角速度（Drum_Speed_State） [out:1] → 卷筒黏性阻力矩（Drum_Viscous_Torque） [in:1]

输出去向：卷筒黏性阻力矩（Drum_Viscous_Torque） [out:1] → 卷筒净力矩（Drum_Torque_Balance） [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | -P.BDrum | -180 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 17. 卷筒表面线速度（Drum_to_Payout_Speed）（SID 68）

类型：增益（`Gain`）。输出=输入×增益 P.rDrum。用于单位换算或物理系数，不是独立状态。

输入来源：卷筒角速度（Drum_Speed_State） [out:1] → 卷筒表面线速度（Drum_to_Payout_Speed） [in:1]

输出去向：卷筒表面线速度（Drum_to_Payout_Speed） [out:1] → 放索量（Cable_Payout_State） [in:1]；卷筒表面线速度（Drum_to_Payout_Speed） [out:1] → 索伸长速度（Relative_Cable_Speed） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.rDrum | 0.75 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. 索弹性张力（Elastic_Tension）（SID 71）

类型：增益（`Gain`）。输出=输入×增益 P.cableStiffness。用于单位换算或物理系数，不是独立状态。

输入来源：索伸长（Cable_Extension） [out:1] → 索弹性张力（Elastic_Tension） [in:1]

输出去向：索弹性张力（Elastic_Tension） [out:1] → 预张力与弹阻力合成（Base_Cable_Tension） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.cableStiffness | 52500 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. 索路几何放出量（Geometric_Payout）（SID 66）

类型：公式计算（`Fcn`）。按表达式 sqrt(u^2+P.Lo^2)-P.Lo 直接计算；u(1)、u(2)等顺序由上游Mux端口决定，下面的接线表用于展开这些输入。

输入来源：纵向位置（Position_State） [out:1] → 索路几何放出量（Geometric_Payout） [in:1]

输出去向：索路几何放出量（Geometric_Payout） [out:1] → 索伸长（Cable_Extension） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Expr | sqrt(u^2+P.Lo^2)-P.Lo | 运行时表达式，输入到来后才计算 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 20. 索路几何放出速度（Geometric_Payout_Speed）（SID 67）

类型：乘除运算（`Product`）。按规则 2 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：索路几何投影比（Geometry_Ratio） [out:1] → 索路几何放出速度（Geometric_Payout_Speed） [in:1]；飞机纵向速度（Aircraft_Speed_State） [out:1] → 索路几何放出速度（Geometric_Payout_Speed） [in:2]

输出去向：索路几何放出速度（Geometric_Payout_Speed） [out:1] → 索伸长速度（Relative_Cable_Speed） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 21. 索路几何投影比（Geometry_Ratio）（SID 65）

类型：公式计算（`Fcn`）。按表达式 u/sqrt(u^2+P.Lo^2) 直接计算；u(1)、u(2)等顺序由上游Mux端口决定，下面的接线表用于展开这些输入。

输入来源：纵向位置（Position_State） [out:1] → 索路几何投影比（Geometry_Ratio） [in:1]

输出去向：索路几何投影比（Geometry_Ratio） [out:1] → 索路几何放出速度（Geometric_Payout_Speed） [in:1]；索路几何投影比（Geometry_Ratio） [out:1] → 索力纵向投影（Longitudinal_Tension） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Expr | u/sqrt(u^2+P.Lo^2) | 运行时表达式，输入到来后才计算 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 22. 索力纵向投影（Longitudinal_Tension）（SID 81）

类型：乘除运算（`Product`）。按规则 2 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：索只受拉限制（Unilateral_Cable_Tension） [out:1] → 索力纵向投影（Longitudinal_Tension） [in:2]；索路几何投影比（Geometry_Ratio） [out:1] → 索力纵向投影（Longitudinal_Tension） [in:1]

输出去向：索力纵向投影（Longitudinal_Tension） [out:1] → 双侧索力合计（Two_Cable_Sides） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 23. 速度误差积分状态（PI_State）（SID 62）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：索路长度变化率（xiDot） [out:1] → 速度误差积分状态（PI_State） [in:1]

输出去向：速度误差积分状态（PI_State） [out:1] → 索路几何伸长（xi） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerSaturationLimit | -P.integratorLimit | -40 |
| UpperSaturationLimit | P.integratorLimit | 40 |
| LimitOutput | on | 字面设定或块内部规则，不是另一个待加载变量 |

### 24. 纵向位置（Position_State）（SID 58）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.x0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：飞机纵向速度（Aircraft_Speed_State） [out:1] → 纵向位置（Position_State） [in:1]

输出去向：纵向位置（Position_State） [out:1] → 索路几何投影比（Geometry_Ratio） [in:1]；纵向位置（Position_State） [out:1] → 索路几何放出量（Geometric_Payout） [in:1]；纵向位置（Position_State） [out:1] → 纵向位置（x） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.x0 | 0 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 25. 索伸长速度（Relative_Cable_Speed）（SID 70）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：索路几何放出速度（Geometric_Payout_Speed） [out:1] → 索伸长速度（Relative_Cable_Speed） [in:1]；卷筒表面线速度（Drum_to_Payout_Speed） [out:1] → 索伸长速度（Relative_Cable_Speed） [in:2]

输出去向：索伸长速度（Relative_Cable_Speed） [out:1] → 索阻尼张力（Damping_Tension） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 26. 双侧索力合计（Two_Cable_Sides）（SID 82）

类型：增益（`Gain`）。输出=输入×增益 -2。用于单位换算或物理系数，不是独立状态。

输入来源：索力纵向投影（Longitudinal_Tension） [out:1] → 双侧索力合计（Two_Cable_Sides） [in:1]

输出去向：双侧索力合计（Two_Cable_Sides） [out:1] → 飞机合力（Aircraft_Force_Balance） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | -2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 27. 索只受拉限制（Unilateral_Base_Tension）（SID 75）

类型：限幅（`Saturate`）。把输入裁剪至[0,2e6]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：预张力与弹阻力合成（Base_Cable_Tension） [out:1] → 索只受拉限制（Unilateral_Base_Tension） [in:1]

输出去向：索只受拉限制（Unilateral_Base_Tension） [out:1] → 索力模态跟踪误差（Wave_Tracking_Error） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperLimit | 2e6 | 字面设定或块内部规则，不是另一个待加载变量 |

### 28. 索只受拉限制（Unilateral_Cable_Tension）（SID 80）

类型：限幅（`Saturate`）。把输入裁剪至[0,2e6]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：索力模态状态（Wave_Tension_State） [out:1] → 索只受拉限制（Unilateral_Cable_Tension） [in:1]

输出去向：索只受拉限制（Unilateral_Cable_Tension） [out:1] → 索张力（tension） [in:1]；索只受拉限制（Unilateral_Cable_Tension） [out:1] → 索力纵向投影（Longitudinal_Tension） [in:2]；索只受拉限制（Unilateral_Cable_Tension） [out:1] → 索拉力矩（Cable_Torque） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperLimit | 2e6 | 字面设定或块内部规则，不是另一个待加载变量 |

### 29. 索力模态二阶变化率（Wave_Acceleration）（SID 79）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：索力模态阻尼项（Wave_Damping） [out:1] → 索力模态二阶变化率（Wave_Acceleration） [in:2]；索力模态刚度项（Wave_Stiffness） [out:1] → 索力模态二阶变化率（Wave_Acceleration） [in:1]

输出去向：索力模态二阶变化率（Wave_Acceleration） [out:1] → 索力模态变化率（Wave_Rate_State） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 30. 索力模态阻尼项（Wave_Damping）（SID 78）

类型：增益（`Gain`）。输出=输入×增益 2*P.waveDamping*P.waveOmega。用于单位换算或物理系数，不是独立状态。

输入来源：索力模态变化率（Wave_Rate_State） [out:1] → 索力模态阻尼项（Wave_Damping） [in:1]

输出去向：索力模态阻尼项（Wave_Damping） [out:1] → 索力模态二阶变化率（Wave_Acceleration） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 2*P.waveDamping*P.waveOmega | 4.900884539600077 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 31. 索力模态变化率（Wave_Rate_State）（SID 64）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=0。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：索力模态二阶变化率（Wave_Acceleration） [out:1] → 索力模态变化率（Wave_Rate_State） [in:1]

输出去向：索力模态变化率（Wave_Rate_State） [out:1] → 索力模态阻尼项（Wave_Damping） [in:1]；索力模态变化率（Wave_Rate_State） [out:1] → 索力模态状态（Wave_Tension_State） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 32. 索力模态刚度项（Wave_Stiffness）（SID 77）

类型：增益（`Gain`）。输出=输入×增益 P.waveOmega^2。用于单位换算或物理系数，不是独立状态。

输入来源：索力模态跟踪误差（Wave_Tracking_Error） [out:1] → 索力模态刚度项（Wave_Stiffness） [in:1]

输出去向：索力模态刚度项（Wave_Stiffness） [out:1] → 索力模态二阶变化率（Wave_Acceleration） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.waveOmega^2 | 6671.852575136407 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 33. 索力模态状态（Wave_Tension_State）（SID 63）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.tensionPreload。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：索力模态变化率（Wave_Rate_State） [out:1] → 索力模态状态（Wave_Tension_State） [in:1]

输出去向：索力模态状态（Wave_Tension_State） [out:1] → 索力模态跟踪误差（Wave_Tracking_Error） [in:2]；索力模态状态（Wave_Tension_State） [out:1] → 索只受拉限制（Unilateral_Cable_Tension） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.tensionPreload | 80000 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 34. 索力模态跟踪误差（Wave_Tracking_Error）（SID 76）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：索力模态状态（Wave_Tension_State） [out:1] → 索力模态跟踪误差（Wave_Tracking_Error） [in:2]；索只受拉限制（Unilateral_Base_Tension） [out:1] → 索力模态跟踪误差（Wave_Tracking_Error） [in:1]

输出去向：索力模态跟踪误差（Wave_Tracking_Error） [out:1] → 索力模态刚度项（Wave_Stiffness） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 35. 纵向位置（x）（SID 19）

类型：输出接口（`Outport`）。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：纵向位置（Position_State） [out:1] → 纵向位置（x） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 36. 飞机纵向速度（Va）（SID 20）

类型：输出接口（`Outport`）。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：飞机纵向速度（Aircraft_Speed_State） [out:1] → 飞机纵向速度（Va） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 37. 放索量（S）（SID 21）

类型：输出接口（`Outport`）。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：放索量（Cable_Payout_State） [out:1] → 放索量（S） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 38. 卷筒角速度（omega）（SID 22）

类型：输出接口（`Outport`）。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：卷筒角速度（Drum_Speed_State） [out:1] → 卷筒角速度（omega） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 39. 索路几何伸长（xi）（SID 23）

类型：输出接口（`Outport`）。本层输出接口，端口号 5；数值来自下面列出的上游块，供父层连接或记录。

输入来源：速度误差积分状态（PI_State） [out:1] → 索路几何伸长（xi） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 40. 索张力（tension）（SID 24）

类型：输出接口（`Outport`）。本层输出接口，端口号 6；数值来自下面列出的上游块，供父层连接或记录。

输入来源：索只受拉限制（Unilateral_Cable_Tension） [out:1] → 索张力（tension） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 41. 飞机加速度（accel）（SID 25）

类型：输出接口（`Outport`）。本层输出接口，端口号 7；数值来自下面列出的上游块，供父层连接或记录。

输入来源：飞机加速度（Aircraft_Acceleration） [out:1] → 飞机加速度（accel） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 42. 索伸长（extension）（SID 26）

类型：输出接口（`Outport`）。本层输出接口，端口号 8；数值来自下面列出的上游块，供父层连接或记录。

输入来源：索伸长（Cable_Extension） [out:1] → 索伸长（extension） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| 索路长度变化率（xiDot） [out:1] | 速度误差积分状态（PI_State） [in:1] |
| 卷筒角加速度（Drum_Acceleration） [out:1] | 卷筒角速度（Drum_Speed_State） [in:1] |
| 卷筒净力矩（Drum_Torque_Balance） [out:1] | 卷筒角加速度（Drum_Acceleration） [in:1] |
| 卷筒黏性阻力矩（Drum_Viscous_Torque） [out:1] | 卷筒净力矩（Drum_Torque_Balance） [in:3] |
| 索拉力矩（Cable_Torque） [out:1] | 卷筒净力矩（Drum_Torque_Balance） [in:2] |
| 命令力矩（Tcmd） [out:1] | 卷筒净力矩（Drum_Torque_Balance） [in:1] |
| 飞机加速度（Aircraft_Acceleration） [out:1] | 飞机纵向速度（Aircraft_Speed_State） [in:1] |
| 飞机加速度（Aircraft_Acceleration） [out:1] | 飞机加速度（accel） [in:1] |
| 飞机合力（Aircraft_Force_Balance） [out:1] | 飞机加速度（Aircraft_Acceleration） [in:1] |
| 双侧索力合计（Two_Cable_Sides） [out:1] | 飞机合力（Aircraft_Force_Balance） [in:2] |
| 飞机纵向合力（Aircraft_Resultant_Force） [out:1] | 飞机合力（Aircraft_Force_Balance） [in:1] |
| 索力纵向投影（Longitudinal_Tension） [out:1] | 双侧索力合计（Two_Cable_Sides） [in:1] |
| 索只受拉限制（Unilateral_Cable_Tension） [out:1] | 索张力（tension） [in:1] |
| 索只受拉限制（Unilateral_Cable_Tension） [out:1] | 索力纵向投影（Longitudinal_Tension） [in:2] |
| 索只受拉限制（Unilateral_Cable_Tension） [out:1] | 索拉力矩（Cable_Torque） [in:1] |
| 索力模态二阶变化率（Wave_Acceleration） [out:1] | 索力模态变化率（Wave_Rate_State） [in:1] |
| 索力模态阻尼项（Wave_Damping） [out:1] | 索力模态二阶变化率（Wave_Acceleration） [in:2] |
| 索力模态刚度项（Wave_Stiffness） [out:1] | 索力模态二阶变化率（Wave_Acceleration） [in:1] |
| 索力模态变化率（Wave_Rate_State） [out:1] | 索力模态阻尼项（Wave_Damping） [in:1] |
| 索力模态变化率（Wave_Rate_State） [out:1] | 索力模态状态（Wave_Tension_State） [in:1] |
| 索力模态跟踪误差（Wave_Tracking_Error） [out:1] | 索力模态刚度项（Wave_Stiffness） [in:1] |
| 索力模态状态（Wave_Tension_State） [out:1] | 索力模态跟踪误差（Wave_Tracking_Error） [in:2] |
| 索力模态状态（Wave_Tension_State） [out:1] | 索只受拉限制（Unilateral_Cable_Tension） [in:1] |
| 索只受拉限制（Unilateral_Base_Tension） [out:1] | 索力模态跟踪误差（Wave_Tracking_Error） [in:1] |
| 预张力与弹阻力合成（Base_Cable_Tension） [out:1] | 索只受拉限制（Unilateral_Base_Tension） [in:1] |
| 索阻尼张力（Damping_Tension） [out:1] | 预张力与弹阻力合成（Base_Cable_Tension） [in:3] |
| 索弹性张力（Elastic_Tension） [out:1] | 预张力与弹阻力合成（Base_Cable_Tension） [in:2] |
| 索预张力（Cable_Preload） [out:1] | 预张力与弹阻力合成（Base_Cable_Tension） [in:1] |
| 索伸长速度（Relative_Cable_Speed） [out:1] | 索阻尼张力（Damping_Tension） [in:1] |
| 索路几何放出速度（Geometric_Payout_Speed） [out:1] | 索伸长速度（Relative_Cable_Speed） [in:1] |
| 索伸长（Cable_Extension） [out:1] | 索伸长（extension） [in:1] |
| 索伸长（Cable_Extension） [out:1] | 索弹性张力（Elastic_Tension） [in:1] |
| 索路几何放出量（Geometric_Payout） [out:1] | 索伸长（Cable_Extension） [in:1] |
| 卷筒表面线速度（Drum_to_Payout_Speed） [out:1] | 放索量（Cable_Payout_State） [in:1] |
| 卷筒表面线速度（Drum_to_Payout_Speed） [out:1] | 索伸长速度（Relative_Cable_Speed） [in:2] |
| 索路几何投影比（Geometry_Ratio） [out:1] | 索路几何放出速度（Geometric_Payout_Speed） [in:1] |
| 索路几何投影比（Geometry_Ratio） [out:1] | 索力纵向投影（Longitudinal_Tension） [in:1] |
| 速度误差积分状态（PI_State） [out:1] | 索路几何伸长（xi） [in:1] |
| 卷筒角速度（Drum_Speed_State） [out:1] | 卷筒角速度（omega） [in:1] |
| 卷筒角速度（Drum_Speed_State） [out:1] | 卷筒表面线速度（Drum_to_Payout_Speed） [in:1] |
| 卷筒角速度（Drum_Speed_State） [out:1] | 卷筒黏性阻力矩（Drum_Viscous_Torque） [in:1] |
| 放索量（Cable_Payout_State） [out:1] | 放索量（S） [in:1] |
| 放索量（Cable_Payout_State） [out:1] | 索伸长（Cable_Extension） [in:2] |
| 纵向位置（Position_State） [out:1] | 索路几何投影比（Geometry_Ratio） [in:1] |
| 纵向位置（Position_State） [out:1] | 索路几何放出量（Geometric_Payout） [in:1] |
| 纵向位置（Position_State） [out:1] | 纵向位置（x） [in:1] |
| 飞机纵向速度（Aircraft_Speed_State） [out:1] | 纵向位置（Position_State） [in:1] |
| 飞机纵向速度（Aircraft_Speed_State） [out:1] | 索路几何放出速度（Geometric_Payout_Speed） [in:2] |
| 飞机纵向速度（Aircraft_Speed_State） [out:1] | 飞机纵向速度（Va） [in:1] |

## 8. 运行时怎样判断自己看懂了

同时看几何伸长、放索、原始索力、模态索力、实际张力与飞机加速度。模态状态与真实索波传播不是同一个概念。

建议一次只在软件副本改变一个参数：保持控制器不变，仅改变模态频率或阻尼比，观察初始峰值敏感性。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
