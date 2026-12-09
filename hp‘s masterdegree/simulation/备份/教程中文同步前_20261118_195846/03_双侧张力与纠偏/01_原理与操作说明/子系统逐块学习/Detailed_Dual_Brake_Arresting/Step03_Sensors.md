# Step03_Sensors：把真实物理量变成控制器测量

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step03_Sensors`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_4.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

张力通过一阶低通，状态通过配置的测量环节后采样保持；按输出端口固定顺序送入控制层。真实张力、滤波张力和参考张力是三种不同信号。

```text
一阶低通H(s)=1/(τs+1)；采样保持在两个采样点之间维持上一测量值。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | tensionLeft_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | tensionRight_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | x_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | y_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 5 | vx_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 6 | vy_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 7 | psi_rad | 由父层连线提供；内部去向见连接表 |
| 输入 | 8 | yawRate_radps | 由父层连线提供；内部去向见连接表 |
| 输出 | 1 | measured_tensionLeft_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 2 | measured_tensionRight_N | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 3 | measured_x_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 4 | measured_y_m | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 5 | measured_vx_mps | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 6 | measured_vy_mps | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 7 | measured_psi_rad | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |
| 输出 | 8 | measured_yawRate_radps | 由内部上游计算；父层可继续反馈、驱动物理对象或记录 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| `P.controllerSampleTime_s` | 0.005 | 数字张力控制器采样周期，单位s；与物理积分步长不是同一概念。 |
| `P.tensionSensorTimeConstant_s` | 0.006 | 张力测量一阶低通时间常数，单位s；抑制高频波动并引入测量滞后。 |

[完整参数矩阵快照](Step03_Sensors_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. tensionLeft_N（SID 70）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionLeft_N [out:1] → Tension_LPF_1 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. tensionRight_N（SID 71）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionRight_N [out:1] → Tension_LPF_2 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. x_m（SID 72）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：x_m [out:1] → Sample_State_3 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. y_m（SID 73）

类型：`Inport`。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：y_m [out:1] → Sample_State_4 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. vx_mps（SID 74）

类型：`Inport`。本层输入接口，端口号 5；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vx_mps [out:1] → Sample_State_5 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. vy_mps（SID 75）

类型：`Inport`。本层输入接口，端口号 6；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vy_mps [out:1] → Sample_State_6 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. psi_rad（SID 76）

类型：`Inport`。本层输入接口，端口号 7；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：psi_rad [out:1] → Sample_State_7 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. yawRate_radps（SID 77）

类型：`Inport`。本层输入接口，端口号 8；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：yawRate_radps [out:1] → Sample_State_8 [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. Sample_State_3（SID 80）

类型：`ZeroOrderHold`。每隔 P.controllerSampleTime_s 秒采样一次，间隔内保持上一值；不等于连续直通。

输入来源：x_m [out:1] → Sample_State_3 [in:1]

输出去向：Sample_State_3 [out:1] → measured_x_m [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | P.controllerSampleTime_s | 0.005 |

### 10. Sample_State_4（SID 81）

类型：`ZeroOrderHold`。每隔 P.controllerSampleTime_s 秒采样一次，间隔内保持上一值；不等于连续直通。

输入来源：y_m [out:1] → Sample_State_4 [in:1]

输出去向：Sample_State_4 [out:1] → measured_y_m [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | P.controllerSampleTime_s | 0.005 |

### 11. Sample_State_5（SID 82）

类型：`ZeroOrderHold`。每隔 P.controllerSampleTime_s 秒采样一次，间隔内保持上一值；不等于连续直通。

输入来源：vx_mps [out:1] → Sample_State_5 [in:1]

输出去向：Sample_State_5 [out:1] → measured_vx_mps [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | P.controllerSampleTime_s | 0.005 |

### 12. Sample_State_6（SID 83）

类型：`ZeroOrderHold`。每隔 P.controllerSampleTime_s 秒采样一次，间隔内保持上一值；不等于连续直通。

输入来源：vy_mps [out:1] → Sample_State_6 [in:1]

输出去向：Sample_State_6 [out:1] → measured_vy_mps [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | P.controllerSampleTime_s | 0.005 |

### 13. Sample_State_7（SID 84）

类型：`ZeroOrderHold`。每隔 P.controllerSampleTime_s 秒采样一次，间隔内保持上一值；不等于连续直通。

输入来源：psi_rad [out:1] → Sample_State_7 [in:1]

输出去向：Sample_State_7 [out:1] → measured_psi_rad [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | P.controllerSampleTime_s | 0.005 |

### 14. Sample_State_8（SID 85）

类型：`ZeroOrderHold`。每隔 P.controllerSampleTime_s 秒采样一次，间隔内保持上一值；不等于连续直通。

输入来源：yawRate_radps [out:1] → Sample_State_8 [in:1]

输出去向：Sample_State_8 [out:1] → measured_yawRate_radps [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | P.controllerSampleTime_s | 0.005 |

### 15. Tension_LPF_1（SID 78）

类型：`TransferFcn`。传递函数分子 1，分母 [P.tensionSensorTimeConstant_s 1]；用于低通、执行器动态或模态，分母时间常数决定响应快慢。

输入来源：tensionLeft_N [out:1] → Tension_LPF_1 [in:1]

输出去向：Tension_LPF_1 [out:1] → measured_tensionLeft_N [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Numerator | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| Denominator | [P.tensionSensorTimeConstant_s 1] | [0.006,1] |

### 16. Tension_LPF_2（SID 79）

类型：`TransferFcn`。传递函数分子 1，分母 [P.tensionSensorTimeConstant_s 1]；用于低通、执行器动态或模态，分母时间常数决定响应快慢。

输入来源：tensionRight_N [out:1] → Tension_LPF_2 [in:1]

输出去向：Tension_LPF_2 [out:1] → measured_tensionRight_N [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Numerator | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| Denominator | [P.tensionSensorTimeConstant_s 1] | [0.006,1] |

### 17. measured_tensionLeft_N（SID 86）

类型：`Outport`。本层输出接口，端口号 1；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Tension_LPF_1 [out:1] → measured_tensionLeft_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. measured_tensionRight_N（SID 87）

类型：`Outport`。本层输出接口，端口号 2；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Tension_LPF_2 [out:1] → measured_tensionRight_N [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. measured_x_m（SID 88）

类型：`Outport`。本层输出接口，端口号 3；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Sample_State_3 [out:1] → measured_x_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 20. measured_y_m（SID 89）

类型：`Outport`。本层输出接口，端口号 4；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Sample_State_4 [out:1] → measured_y_m [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 21. measured_vx_mps（SID 90）

类型：`Outport`。本层输出接口，端口号 5；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Sample_State_5 [out:1] → measured_vx_mps [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 22. measured_vy_mps（SID 91）

类型：`Outport`。本层输出接口，端口号 6；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Sample_State_6 [out:1] → measured_vy_mps [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 23. measured_psi_rad（SID 92）

类型：`Outport`。本层输出接口，端口号 7；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Sample_State_7 [out:1] → measured_psi_rad [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 24. measured_yawRate_radps（SID 93）

类型：`Outport`。本层输出接口，端口号 8；数值来自下面列出的上游块，供父层连接或记录。

输入来源：Sample_State_8 [out:1] → measured_yawRate_radps [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| tensionLeft_N [out:1] | Tension_LPF_1 [in:1] |
| tensionRight_N [out:1] | Tension_LPF_2 [in:1] |
| Tension_LPF_1 [out:1] | measured_tensionLeft_N [in:1] |
| Tension_LPF_2 [out:1] | measured_tensionRight_N [in:1] |
| x_m [out:1] | Sample_State_3 [in:1] |
| Sample_State_3 [out:1] | measured_x_m [in:1] |
| y_m [out:1] | Sample_State_4 [in:1] |
| Sample_State_4 [out:1] | measured_y_m [in:1] |
| vx_mps [out:1] | Sample_State_5 [in:1] |
| Sample_State_5 [out:1] | measured_vx_mps [in:1] |
| vy_mps [out:1] | Sample_State_6 [in:1] |
| Sample_State_6 [out:1] | measured_vy_mps [in:1] |
| psi_rad [out:1] | Sample_State_7 [in:1] |
| Sample_State_7 [out:1] | measured_psi_rad [in:1] |
| yawRate_radps [out:1] | Sample_State_8 [in:1] |
| Sample_State_8 [out:1] | measured_yawRate_radps [in:1] |

## 8. 运行时怎样判断自己看懂了

同时显示传感器前后同一张力，比较接索峰值及延迟。滤波不能消除已经作用于结构的真实冲击。

建议一次只在软件副本改变一个参数：小幅增加张力传感器时间常数，比较测量滞后与实际峰值，保持物理对象参数不变。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
