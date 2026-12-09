# 右侧制动执行器（Step12_Right_Brake_Actuator）：从电流命令到制动力矩与温升

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step12_Right_Brake_Actuator`。中文名称、配图和模块连接说明于2026-11-18同步更新，参数值已与当前模型核对。本页原参数快照依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_13.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

命令先经过上升/下降斜率限制、一阶电流动态与实际电流限幅。实际电流和角速度绝对值送二维转矩表；表输出乘温度降额得到转矩。转矩乘角速度得到机械吸收功率，扣除散热后经热容量积分成温度。命令电压换算是另一条接口观察通路。

```text
τ=Map(I,|ω|)·d(温度)；功率=τ|ω|；Cth·温升速度=功率−(温度−环境温度)/Rth。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 本模块与上层其他部件的实际连接

下面按父层模型中的实际连线列出接口，端口编号用于和模型核对。

| 来源部件 | 输出口 | 接收部件 | 输入口 |
|---|---:|---|---:|
| 右侧制动执行器 | 1 | 仿真信号记录 | 14 |
| 右侧制动执行器 | 2 | 右侧索与卷筒 | 3 |
| 执行器保护限幅 | 2 | 右侧制动执行器 | 1 |
| 右侧索与卷筒 | 2 | 右侧制动执行器 | 2 |
| 右侧制动执行器 | 3 | 仿真信号记录 | 18 |
| 右侧制动执行器 | 3 | 执行器保护限幅 | 8 |
| 右侧制动执行器 | 5 | 仿真信号记录 | 26 |

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | 电流命令（currentCommand_A） | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | 卷筒角速度（drumSpeed_radps） | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | 实际电流（actualCurrent_A） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | 制动力矩（brakeTorque_Nm） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | 制动器温度（temperature_degC） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | 制动吸收功率（power_W） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 5 | 命令电压（commandVoltage_V） | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.ambientTemperature_degC` | 25 | 环境温度，单位°C；热模型的散热参考温度。 |
| `P.brakeDerateStart_degC` | 70 | 开始热降额的温度，单位°C。 |
| `P.brakeInitialTemperature_degC` | 25 | 制动器初始温度，单位°C。 |
| `P.brakeThermalCapacity_JpK` | 850 | 制动器等效热容量，单位J/K；把净热流换成温升速率。 |
| `P.brakeThermalResistance_KpW` | 0.2 | 制动器到环境的热阻，单位K/W；决定温差对应的散热功率。 |
| `P.brakeTorqueTable_Nm` | [[0,0,0,0,0,0],[0.375,0.375,0.375,0.375,0.375,0.375],[0.75,0.75,0.75,0.75,0.75,0.75],[1.5,1.5,1.5,1.5,1.5,1.5],[2.25,2.25,2.25,2.25,2.25,2.25],[3,3,3,3,3,3],[3,3,3,3,3,3]] | 电流与转速对应的制动力矩表，单位N·m；当前为待实测替换的占位表面；右侧计算表达式在下一物理行继续。 |
| `P.brakeTripTemperature_degC` | 90 | 触发过温保护的温度，单位°C。 |
| `P.commandVoltageMax_V` | 5 | 模拟给定接口满量程电压，单位V；是控制信号幅度而非线圈供电电压。 |
| `P.controllerRatedCurrent_A` | 0.5 | 原恒流驱动器参考最大输出电流，单位A；用于实际电流限幅和电压映射。 |
| `P.currentActuatorTimeConstant_s` | 0.03 | 线圈电流一阶响应时间常数，单位s；描述命令到实际电流的滞后。 |
| `P.currentBreakpoints_A` | [0,0.05,0.1,0.2,0.3,0.4,0.5] | 二维转矩查表的电流断点数组，单位A。 |
| `P.currentFallRate_Aps` | -4 | 电流命令允许的下降斜率，单位A/s；Simulink下降斜率采用负值。 |
| `P.currentRiseRate_Aps` | 3 | 电流命令允许的上升斜率，单位A/s。 |
| `P.speedBreakpoints_radps` | [0,100,250,500,800,1256.6370614359173] | 二维转矩查表的角速度断点数组，单位rad/s。 |

[完整参数矩阵快照](Step12_Right_Brake_Actuator_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. 电流命令（currentCommand_A）（SID 210）

类型：输入接口（`Inport`）。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：电流命令（currentCommand_A） [out:1] → 命令电流斜率限制（Command_Slew_Limit） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. 卷筒角速度（drumSpeed_radps）（SID 211）

类型：输入接口（`Inport`）。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：卷筒角速度（drumSpeed_radps） [out:1] → 速度绝对值（Absolute_Speed） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. 速度绝对值（Absolute_Speed）（SID 215）

类型：绝对值（`Abs`）。取输入绝对值，用于速度幅值查表或功率计算；不保留转向信息。

输入来源：卷筒角速度（drumSpeed_radps） [out:1] → 速度绝对值（Absolute_Speed） [in:1]

输出去向：速度绝对值（Absolute_Speed） [out:1] → 制动吸收功率（Mechanical_Power） [in:2]；速度绝对值（Absolute_Speed） [out:1] → 电流转力矩查表（Torque_Map_2D） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. 实际电流限幅（Actual_Current_Limit）（SID 214）

类型：限幅（`Saturate`）。把输入裁剪至[0,P.controllerRatedCurrent_A]；检查是执行器限制、非负约束还是数值保护，不能把所有限值都解释为额定载荷。

输入来源：一阶电流响应（Current_Dynamics） [out:1] → 实际电流限幅（Actual_Current_Limit） [in:1]

输出去向：实际电流限幅（Actual_Current_Limit） [out:1] → 电流转力矩查表（Torque_Map_2D） [in:1]；实际电流限幅（Actual_Current_Limit） [out:1] → 实际电流（actualCurrent_A） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| LowerLimit | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperLimit | P.controllerRatedCurrent_A | 0.5 |

### 05. 环境温度（Ambient_Temperature）（SID 220）

类型：常量（`Constant`）。持续输出 P.ambientTemperature_degC；若表达式引用P，应修改参数函数并刷新本阶段START，而不是误改基础工作区。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：环境温度（Ambient_Temperature） [out:1] → 相对环境温升（Temperature_Rise） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Value | P.ambientTemperature_degC | 25 |
| SampleTime | inf | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. 施加温度降额（Apply_Derating）（SID 218）

类型：乘除运算（`Product`）。按规则 2 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：电流转力矩查表（Torque_Map_2D） [out:1] → 施加温度降额（Apply_Derating） [in:1]；温度降额系数（Temperature_Derating） [out:1] → 施加温度降额（Apply_Derating） [in:2]

输出去向：施加温度降额（Apply_Derating） [out:1] → 制动吸收功率（Mechanical_Power） [in:1]；施加温度降额（Apply_Derating） [out:1] → 制动力矩（brakeTorque_Nm） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. 制动器温度（Brake_Temperature）（SID 225）

类型：张力误差积分（`Integrator`）。把输入按时间积分为连续状态；初值=P.brakeInitialTemperature_degC。积分下限/上限可能限制状态，不表示输入本身已经清零。

输入来源：热容量倒数（Inverse_Thermal_Capacity） [out:1] → 制动器温度（Brake_Temperature） [in:1]

输出去向：制动器温度（Brake_Temperature） [out:1] → 温度降额系数（Temperature_Derating） [in:1]；制动器温度（Brake_Temperature） [out:1] → 相对环境温升（Temperature_Rise） [in:1]；制动器温度（Brake_Temperature） [out:1] → 制动器温度（temperature_degC） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | P.brakeInitialTemperature_degC | 25 |
| LowerSaturationLimit | -inf | 字面设定或块内部规则，不是另一个待加载变量 |
| UpperSaturationLimit | inf | 字面设定或块内部规则，不是另一个待加载变量 |
| LimitOutput | off | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. 命令电流斜率限制（Command_Slew_Limit）（SID 212）

类型：斜率限制（`RateLimiter`）。分别限制上升斜率 P.currentRiseRate_Aps 和下降斜率 P.currentFallRate_Aps；不同于对幅值作限幅。

输入来源：电流命令（currentCommand_A） [out:1] → 命令电流斜率限制（Command_Slew_Limit） [in:1]

输出去向：命令电流斜率限制（Command_Slew_Limit） [out:1] → 一阶电流响应（Current_Dynamics） [in:1]；命令电流斜率限制（Command_Slew_Limit） [out:1] → 命令电流转电压（Current_to_0_5V） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| InitialCondition | 0 | 字面设定或块内部规则，不是另一个待加载变量 |
| RisingSlewLimit | P.currentRiseRate_Aps | 3 |
| FallingSlewLimit | P.currentFallRate_Aps | -4 |

### 09. 散热导纳（Cooling_Conductance）（SID 222）

类型：增益（`Gain`）。输出=输入×增益 1/P.brakeThermalResistance_KpW。用于单位换算或物理系数，不是独立状态。

输入来源：相对环境温升（Temperature_Rise） [out:1] → 散热导纳（Cooling_Conductance） [in:1]

输出去向：散热导纳（Cooling_Conductance） [out:1] → 净热流（Net_Heat_Flow） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.brakeThermalResistance_KpW | 5 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. 一阶电流响应（Current_Dynamics）（SID 213）

类型：传递函数（`TransferFcn`）。传递函数分子 1，分母 [P.currentActuatorTimeConstant_s 1]；用于低通、执行器动态或模态，分母时间常数决定响应快慢。

输入来源：命令电流斜率限制（Command_Slew_Limit） [out:1] → 一阶电流响应（Current_Dynamics） [in:1]

输出去向：一阶电流响应（Current_Dynamics） [out:1] → 实际电流限幅（Actual_Current_Limit） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Numerator | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| Denominator | [P.currentActuatorTimeConstant_s 1] | [0.03,1] |

### 11. 命令电流转电压（Current_to_0_5V）（SID 226）

类型：增益（`Gain`）。输出=输入×增益 P.commandVoltageMax_V/P.controllerRatedCurrent_A。用于单位换算或物理系数，不是独立状态。

输入来源：命令电流斜率限制（Command_Slew_Limit） [out:1] → 命令电流转电压（Current_to_0_5V） [in:1]

输出去向：命令电流转电压（Current_to_0_5V） [out:1] → 命令电压（commandVoltage_V） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | P.commandVoltageMax_V/P.controllerRatedCurrent_A | 10 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. 热容量倒数（Inverse_Thermal_Capacity）（SID 224）

类型：增益（`Gain`）。输出=输入×增益 1/P.brakeThermalCapacity_JpK。用于单位换算或物理系数，不是独立状态。

输入来源：净热流（Net_Heat_Flow） [out:1] → 热容量倒数（Inverse_Thermal_Capacity） [in:1]

输出去向：热容量倒数（Inverse_Thermal_Capacity） [out:1] → 制动器温度（Brake_Temperature） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Gain | 1/P.brakeThermalCapacity_JpK | 0.001176470588235294 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. 制动吸收功率（Mechanical_Power）（SID 219）

类型：乘除运算（`Product`）。按规则 2 对输入逐项乘/除；用于投影、功率或使能门控，注意乘法与除法端口顺序。

输入来源：速度绝对值（Absolute_Speed） [out:1] → 制动吸收功率（Mechanical_Power） [in:2]；施加温度降额（Apply_Derating） [out:1] → 制动吸收功率（Mechanical_Power） [in:1]

输出去向：制动吸收功率（Mechanical_Power） [out:1] → 净热流（Net_Heat_Flow） [in:1]；制动吸收功率（Mechanical_Power） [out:1] → 制动吸收功率（power_W） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. 净热流（Net_Heat_Flow）（SID 223）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：制动吸收功率（Mechanical_Power） [out:1] → 净热流（Net_Heat_Flow） [in:1]；散热导纳（Cooling_Conductance） [out:1] → 净热流（Net_Heat_Flow） [in:2]

输出去向：净热流（Net_Heat_Flow） [out:1] → 热容量倒数（Inverse_Thermal_Capacity） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. 温度降额系数（Temperature_Derating）（SID 217）

类型：调用MATLAB函数（`MATLABFcn`）。执行 arrest_temperature_derate(u,arresting_model_data('双侧张力与纠偏模型（Detailed_Dual_Brake_Arresting）'))；方块不是空壳，实际几何/分配/保护逻辑位于对应.m文件，见本页函数展开。

输入来源：制动器温度（Brake_Temperature） [out:1] → 温度降额系数（Temperature_Derating） [in:1]

输出去向：温度降额系数（Temperature_Derating） [out:1] → 施加温度降额（Apply_Derating） [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| MATLABFcn | arrest_temperature_derate(u,arresting_model_data('双侧张力与纠偏模型（Detailed_Dual_Brake_Arresting）')) | 运行时表达式，输入到来后才计算 |
| OutputDimensions | 1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 16. 相对环境温升（Temperature_Rise）（SID 221）

类型：求和或求差（`Sum`）。按输入端口顺序执行 +-；每个符号对应一个输入，负号方向决定反馈与物理力方向。

输入来源：环境温度（Ambient_Temperature） [out:1] → 相对环境温升（Temperature_Rise） [in:2]；制动器温度（Brake_Temperature） [out:1] → 相对环境温升（Temperature_Rise） [in:1]

输出去向：相对环境温升（Temperature_Rise） [out:1] → 散热导纳（Cooling_Conductance） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | +- | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 17. 电流转力矩查表（Torque_Map_2D）（SID 216）

类型：多维查表（`Lookup_n-D`）。按各维断点在表中插值；本模型第1维是电流、第2维是转速。固定电流行是否随速度变化，要看真实表值，不能只看端口。

输入来源：实际电流限幅（Actual_Current_Limit） [out:1] → 电流转力矩查表（Torque_Map_2D） [in:1]；速度绝对值（Absolute_Speed） [out:1] → 电流转力矩查表（Torque_Map_2D） [in:2]

输出去向：电流转力矩查表（Torque_Map_2D） [out:1] → 施加温度降额（Apply_Derating） [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| BreakpointsForDimension1 | P.currentBreakpoints_A | [0,0.05,0.1,0.2,0.3,0.4,0.5] |
| BreakpointsForDimension2 | P.speedBreakpoints_radps | [0,100,250,500,800,1256.6370614359173] |
| Table | P.brakeTorqueTable_Nm | [[0,0,0,0,0,0],[0.375,0.375,0.375,0.375,0.375,0.375],[0.75,0.75,0.75,0.75,0.75,0.75],[1.5,1.5,1.5,1.5,1.5,1.5],[2.25,2.25,2.25,2.25,2.25,2.25],[3,3,3,3,3,3],[3,3,3,3,3,3]] |
| InterpMethod | Linear point-slope | 字面设定或块内部规则，不是另一个待加载变量 |
| ExtrapMethod | Clip | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. 实际电流（actualCurrent_A）（SID 227）

类型：输出接口（`Outport`）。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：实际电流限幅（Actual_Current_Limit） [out:1] → 实际电流（actualCurrent_A） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. 制动力矩（brakeTorque_Nm）（SID 228）

类型：输出接口（`Outport`）。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：施加温度降额（Apply_Derating） [out:1] → 制动力矩（brakeTorque_Nm） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 20. 制动器温度（temperature_degC）（SID 229）

类型：输出接口（`Outport`）。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：制动器温度（Brake_Temperature） [out:1] → 制动器温度（temperature_degC） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 21. 制动吸收功率（power_W）（SID 230）

类型：输出接口（`Outport`）。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：制动吸收功率（Mechanical_Power） [out:1] → 制动吸收功率（power_W） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 22. 命令电压（commandVoltage_V）（SID 231）

类型：输出接口（`Outport`）。本层输出接口，端口号 5；数值来自下面列出的上游块，供父层连接或记录。

输入来源：命令电流转电压（Current_to_0_5V） [out:1] → 命令电压（commandVoltage_V） [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| 制动吸收功率（Mechanical_Power） [out:1] | 净热流（Net_Heat_Flow） [in:1] |
| 制动吸收功率（Mechanical_Power） [out:1] | 制动吸收功率（power_W） [in:1] |
| 命令电流斜率限制（Command_Slew_Limit） [out:1] | 一阶电流响应（Current_Dynamics） [in:1] |
| 命令电流斜率限制（Command_Slew_Limit） [out:1] | 命令电流转电压（Current_to_0_5V） [in:1] |
| 电流转力矩查表（Torque_Map_2D） [out:1] | 施加温度降额（Apply_Derating） [in:1] |
| 净热流（Net_Heat_Flow） [out:1] | 热容量倒数（Inverse_Thermal_Capacity） [in:1] |
| 电流命令（currentCommand_A） [out:1] | 命令电流斜率限制（Command_Slew_Limit） [in:1] |
| 实际电流限幅（Actual_Current_Limit） [out:1] | 电流转力矩查表（Torque_Map_2D） [in:1] |
| 实际电流限幅（Actual_Current_Limit） [out:1] | 实际电流（actualCurrent_A） [in:1] |
| 环境温度（Ambient_Temperature） [out:1] | 相对环境温升（Temperature_Rise） [in:2] |
| 一阶电流响应（Current_Dynamics） [out:1] | 实际电流限幅（Actual_Current_Limit） [in:1] |
| 卷筒角速度（drumSpeed_radps） [out:1] | 速度绝对值（Absolute_Speed） [in:1] |
| 速度绝对值（Absolute_Speed） [out:1] | 制动吸收功率（Mechanical_Power） [in:2] |
| 速度绝对值（Absolute_Speed） [out:1] | 电流转力矩查表（Torque_Map_2D） [in:2] |
| 命令电流转电压（Current_to_0_5V） [out:1] | 命令电压（commandVoltage_V） [in:1] |
| 温度降额系数（Temperature_Derating） [out:1] | 施加温度降额（Apply_Derating） [in:2] |
| 施加温度降额（Apply_Derating） [out:1] | 制动吸收功率（Mechanical_Power） [in:1] |
| 施加温度降额（Apply_Derating） [out:1] | 制动力矩（brakeTorque_Nm） [in:1] |
| 相对环境温升（Temperature_Rise） [out:1] | 散热导纳（Cooling_Conductance） [in:1] |
| 散热导纳（Cooling_Conductance） [out:1] | 净热流（Net_Heat_Flow） [in:2] |
| 热容量倒数（Inverse_Thermal_Capacity） [out:1] | 制动器温度（Brake_Temperature） [in:1] |
| 制动器温度（Brake_Temperature） [out:1] | 温度降额系数（Temperature_Derating） [in:1] |
| 制动器温度（Brake_Temperature） [out:1] | 相对环境温升（Temperature_Rise） [in:1] |
| 制动器温度（Brake_Temperature） [out:1] | 制动器温度（temperature_degC） [in:1] |

## 7. 函数内部展开

下列是当前配套源程序，行尾中文注释说明每步作用。u(k)等位置必须先对照上游Mux的端口顺序；P来自本模型工作区，不能拿别的阶段P来解释。

### arrest_temperature_derate.m

[在程序目录打开源码](../../../02_模型与参数/arrest_temperature_derate.m)

```matlab
function factor = arrest_temperature_derate(temperature,P) % 根据制动器温度计算0～1的转矩降额系数。
%ARREST_TEMPERATURE_DERATE Linear placeholder between derate and trip.
if temperature <= P.brakeDerateStart_degC % 判断“temperature <= P.brakeDerateStart_degC”；只有条件成立才执行随后的这一分支，用于根据制动器温度计算0～1的转矩降额系数。
    factor = 1; % 温度未达到降额起点，保留100%模型制动力矩能力。
elseif temperature >= P.brakeTripTemperature_degC % 仅在前面分支未满足时继续判断“temperature >= P.brakeTripTemperature_degC”，选择对应工况或绘图处理。
    factor = 0; % 温度达到跳闸边界，把模型转矩降额系数置0；这只是当前热保护建模规则。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    factor = (P.brakeTripTemperature_degC-temperature)/ ... % 用跳闸温度减当前温度作为线性降额分子；温度越高，该系数越小，分母在下一行补齐。
        (P.brakeTripTemperature_degC-P.brakeDerateStart_degC); % 用跳闸点与降额起点之间的温差归一化，令中间温区降额系数从1线性降到0。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前根据制动器温度计算0～1的转矩降额系数的语句块；返回上一层流程，不额外产生控制信号或数值状态。
```

## 8. 运行时怎样判断自己看懂了

依次观察命令、斜率限制后命令、实际电流、查表转矩和降额后转矩。当前恢复版各转速列相同，固定电流/固定温度下转矩近似不随转速变；功率仍随转速变。

建议一次只在软件副本改变一个参数：固定一行电流，查看二维表所有速度列。切勿把速度接入表端口误当成表面必然具有速度依赖。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
