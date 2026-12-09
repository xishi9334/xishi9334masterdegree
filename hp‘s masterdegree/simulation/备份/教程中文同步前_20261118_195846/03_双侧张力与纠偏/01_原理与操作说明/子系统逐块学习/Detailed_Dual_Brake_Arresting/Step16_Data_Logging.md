# Step16_Data_Logging：按固定通道保存仿真量

对应模型：`Detailed_Dual_Brake_Arresting.slx`；层级：`Detailed_Dual_Brake_Arresting/Step16_Data_Logging`。本页依据2026-11-04磁盘模型、正式参数函数及模型工作区读取，不依赖旧版示意图。

[返回本阶段索引](../00_从这里开始.md)

## 1. 怎样对着模型学习

从阶段根目录运行START入口后，按层级名称打开对应模块。先读下一节的计算链，再对照图片认块，最后按第5节逐个检查输入、计算与参数。修改参数函数后重新运行START刷新；本页数值为本次读取的默认值，临时SimulationInput覆盖另算。

![实际模型内部方块图](图片/Detailed_Dual_Brake_Arresting_17.png)

图片中文字较小时，可直接打开原图或在Simulink缩放；下面的块名、SID和连接表提供可搜索对应关系。

## 2. 内部运行顺序与方程

输入端口按固定顺序进入日志总线并送工作区；它记录信号，不参与物理反馈。需要从通道名/端口序号找到物理量，不能根据矩阵列号凭记忆猜测。

```text
sim_data保留28路定义；05另有16路controller_data，两个日志采样时间网格不同。
```

连续子系统的状态随求解器积分，反馈回路并非按屏幕从左至右逐块执行一次；离散控制器则在采样时刻更新。图中位置是显示布局，实际关系以端口和连线为准。

## 3. 输入输出接口

| 方向 | 端口 | 名称 | 来源或用途 |
|---|---:|---|---|
| 输入 | 1 | travel_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 2 | vx_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 3 | vRef_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 4 | ax_mps2 | 由父层连线提供；内部去向见连接表 |
| 输入 | 5 | y_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 6 | vy_mps | 由父层连线提供；内部去向见连接表 |
| 输入 | 7 | psi_rad | 由父层连线提供；内部去向见连接表 |
| 输入 | 8 | yawRate_radps | 由父层连线提供；内部去向见连接表 |
| 输入 | 9 | tensionLeft_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 10 | tensionRight_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 11 | tensionRefLeft_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 12 | tensionRefRight_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 13 | currentLeft_A | 由父层连线提供；内部去向见连接表 |
| 输入 | 14 | currentRight_A | 由父层连线提供；内部去向见连接表 |
| 输入 | 15 | omegaLeft_radps | 由父层连线提供；内部去向见连接表 |
| 输入 | 16 | omegaRight_radps | 由父层连线提供；内部去向见连接表 |
| 输入 | 17 | tempLeft_degC | 由父层连线提供；内部去向见连接表 |
| 输入 | 18 | tempRight_degC | 由父层连线提供；内部去向见连接表 |
| 输入 | 19 | forceX_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 20 | forceY_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 21 | forceYRef_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 22 | faultCode | 由父层连线提供；内部去向见连接表 |
| 输入 | 23 | engagementBlend | 由父层连线提供；内部去向见连接表 |
| 输入 | 24 | allocationError_N | 由父层连线提供；内部去向见连接表 |
| 输入 | 25 | voltageLeft_V | 由父层连线提供；内部去向见连接表 |
| 输入 | 26 | voltageRight_V | 由父层连线提供；内部去向见连接表 |
| 输入 | 27 | payoutLeft_m | 由父层连线提供；内部去向见连接表 |
| 输入 | 28 | payoutRight_m | 由父层连线提供；内部去向见连接表 |

## 4. 参数是什么、现在是多少

本节每个值来自本模型工作区。详细块参数见下一节；P/C字段不是运行中测得的状态。

| 字段 | 当前默认值 | 物理含义/源码说明 |
|---|---|---|
| 本层未直接引用P/C | — | 内部状态或数学常数见下节块参数；子系统参数见各自学习页 |

[完整参数矩阵快照](Step16_Data_Logging_参数快照.json)。方程和表面参数仍可能是待辨识假设，数值存在不代表已经实测。

## 5. 每个方块具体做什么

### 01. travel_m（SID 325）

类型：`Inport`。本层输入接口，端口号 1；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：travel_m [out:1] → Pack_All_Channels [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 1 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 02. vx_mps（SID 326）

类型：`Inport`。本层输入接口，端口号 2；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vx_mps [out:1] → Pack_All_Channels [in:2]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 2 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 03. vRef_mps（SID 327）

类型：`Inport`。本层输入接口，端口号 3；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vRef_mps [out:1] → Pack_All_Channels [in:3]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 3 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 04. ax_mps2（SID 328）

类型：`Inport`。本层输入接口，端口号 4；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：ax_mps2 [out:1] → Pack_All_Channels [in:4]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 4 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 05. y_m（SID 329）

类型：`Inport`。本层输入接口，端口号 5；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：y_m [out:1] → Pack_All_Channels [in:5]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 5 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 06. vy_mps（SID 330）

类型：`Inport`。本层输入接口，端口号 6；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：vy_mps [out:1] → Pack_All_Channels [in:6]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 6 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 07. psi_rad（SID 331）

类型：`Inport`。本层输入接口，端口号 7；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：psi_rad [out:1] → Pack_All_Channels [in:7]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 7 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 08. yawRate_radps（SID 332）

类型：`Inport`。本层输入接口，端口号 8；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：yawRate_radps [out:1] → Pack_All_Channels [in:8]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 8 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 09. tensionLeft_N（SID 333）

类型：`Inport`。本层输入接口，端口号 9；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionLeft_N [out:1] → Pack_All_Channels [in:9]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 9 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 10. tensionRight_N（SID 334）

类型：`Inport`。本层输入接口，端口号 10；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionRight_N [out:1] → Pack_All_Channels [in:10]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 10 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 11. tensionRefLeft_N（SID 335）

类型：`Inport`。本层输入接口，端口号 11；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionRefLeft_N [out:1] → Pack_All_Channels [in:11]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 11 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 12. tensionRefRight_N（SID 336）

类型：`Inport`。本层输入接口，端口号 12；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tensionRefRight_N [out:1] → Pack_All_Channels [in:12]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 12 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 13. currentLeft_A（SID 337）

类型：`Inport`。本层输入接口，端口号 13；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：currentLeft_A [out:1] → Pack_All_Channels [in:13]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 13 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 14. currentRight_A（SID 338）

类型：`Inport`。本层输入接口，端口号 14；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：currentRight_A [out:1] → Pack_All_Channels [in:14]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 14 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 15. omegaLeft_radps（SID 339）

类型：`Inport`。本层输入接口，端口号 15；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：omegaLeft_radps [out:1] → Pack_All_Channels [in:15]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 15 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 16. omegaRight_radps（SID 340）

类型：`Inport`。本层输入接口，端口号 16；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：omegaRight_radps [out:1] → Pack_All_Channels [in:16]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 16 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 17. tempLeft_degC（SID 341）

类型：`Inport`。本层输入接口，端口号 17；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tempLeft_degC [out:1] → Pack_All_Channels [in:17]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 17 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 18. tempRight_degC（SID 342）

类型：`Inport`。本层输入接口，端口号 18；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：tempRight_degC [out:1] → Pack_All_Channels [in:18]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 18 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 19. forceX_N（SID 343）

类型：`Inport`。本层输入接口，端口号 19；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：forceX_N [out:1] → Pack_All_Channels [in:19]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 19 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 20. forceY_N（SID 344）

类型：`Inport`。本层输入接口，端口号 20；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：forceY_N [out:1] → Pack_All_Channels [in:20]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 20 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 21. forceYRef_N（SID 345）

类型：`Inport`。本层输入接口，端口号 21；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：forceYRef_N [out:1] → Pack_All_Channels [in:21]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 21 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 22. faultCode（SID 346）

类型：`Inport`。本层输入接口，端口号 22；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：faultCode [out:1] → Pack_All_Channels [in:22]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 22 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 23. engagementBlend（SID 347）

类型：`Inport`。本层输入接口，端口号 23；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：engagementBlend [out:1] → Pack_All_Channels [in:23]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 23 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 24. allocationError_N（SID 348）

类型：`Inport`。本层输入接口，端口号 24；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：allocationError_N [out:1] → Pack_All_Channels [in:24]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 24 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 25. voltageLeft_V（SID 349）

类型：`Inport`。本层输入接口，端口号 25；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：voltageLeft_V [out:1] → Pack_All_Channels [in:25]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 25 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 26. voltageRight_V（SID 350）

类型：`Inport`。本层输入接口，端口号 26；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：voltageRight_V [out:1] → Pack_All_Channels [in:26]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 26 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 27. payoutLeft_m（SID 351）

类型：`Inport`。本层输入接口，端口号 27；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：payoutLeft_m [out:1] → Pack_All_Channels [in:27]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 27 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 28. payoutRight_m（SID 352）

类型：`Inport`。本层输入接口，端口号 28；数值由上层实际连线提供，本块不产生控制计算。

输入来源：接口/常量/标签/封装块，当前层没有显式输入连线；按块类型和上层接口解释，不能推断为信号值为0。

输出去向：payoutRight_m [out:1] → Pack_All_Channels [in:28]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Port | 28 | 字面设定或块内部规则，不是另一个待加载变量 |
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |

### 29. Pack_All_Channels（SID 353）

类型：`Mux`。按输入端口1、2、3…的顺序组成向量；后续函数u(k)与这个顺序逐项对应。

输入来源：travel_m [out:1] → Pack_All_Channels [in:1]；vx_mps [out:1] → Pack_All_Channels [in:2]；vRef_mps [out:1] → Pack_All_Channels [in:3]；ax_mps2 [out:1] → Pack_All_Channels [in:4]；y_m [out:1] → Pack_All_Channels [in:5]；vy_mps [out:1] → Pack_All_Channels [in:6]；psi_rad [out:1] → Pack_All_Channels [in:7]；yawRate_radps [out:1] → Pack_All_Channels [in:8]；tensionLeft_N [out:1] → Pack_All_Channels [in:9]；tensionRight_N [out:1] → Pack_All_Channels [in:10]；tensionRefLeft_N [out:1] → Pack_All_Channels [in:11]；tensionRefRight_N [out:1] → Pack_All_Channels [in:12]；currentLeft_A [out:1] → Pack_All_Channels [in:13]；currentRight_A [out:1] → Pack_All_Channels [in:14]；omegaLeft_radps [out:1] → Pack_All_Channels [in:15]；omegaRight_radps [out:1] → Pack_All_Channels [in:16]；tempLeft_degC [out:1] → Pack_All_Channels [in:17]；tempRight_degC [out:1] → Pack_All_Channels [in:18]；forceX_N [out:1] → Pack_All_Channels [in:19]；forceY_N [out:1] → Pack_All_Channels [in:20]；forceYRef_N [out:1] → Pack_All_Channels [in:21]；faultCode [out:1] → Pack_All_Channels [in:22]；engagementBlend [out:1] → Pack_All_Channels [in:23]；allocationError_N [out:1] → Pack_All_Channels [in:24]；voltageLeft_V [out:1] → Pack_All_Channels [in:25]；voltageRight_V [out:1] → Pack_All_Channels [in:26]；payoutLeft_m [out:1] → Pack_All_Channels [in:27]；payoutRight_m [out:1] → Pack_All_Channels [in:28]

输出去向：Pack_All_Channels [out:1] → sim_data [in:1]

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| Inputs | 28 | 字面设定或块内部规则，不是另一个待加载变量 |

### 30. sim_data（SID 354）

类型：`ToWorkspace`。按VariableName=sim_data 保存输入及时间；只记录，不反向影响物理对象。

输入来源：Pack_All_Channels [out:1] → sim_data [in:1]

输出去向：本层没有显式去向；若为Outport则到父层继续，若为Goto则经标签路由。其他类型需在实际模型确认是否属于保留/未使用输出。

| 块参数 | 表达式/设定 | 解析结果 |
|---|---|---|
| SampleTime | -1 | 字面设定或块内部规则，不是另一个待加载变量 |
| VariableName | sim_data | 字面设定或块内部规则，不是另一个待加载变量 |
| SaveFormat | Structure With Time | 字面设定或块内部规则，不是另一个待加载变量 |

## 6. 用连线把上面的运算串起来

| 上游块与输出口 | 下游块与输入口 |
|---|---|
| travel_m [out:1] | Pack_All_Channels [in:1] |
| vx_mps [out:1] | Pack_All_Channels [in:2] |
| vRef_mps [out:1] | Pack_All_Channels [in:3] |
| ax_mps2 [out:1] | Pack_All_Channels [in:4] |
| y_m [out:1] | Pack_All_Channels [in:5] |
| vy_mps [out:1] | Pack_All_Channels [in:6] |
| psi_rad [out:1] | Pack_All_Channels [in:7] |
| yawRate_radps [out:1] | Pack_All_Channels [in:8] |
| tensionLeft_N [out:1] | Pack_All_Channels [in:9] |
| tensionRight_N [out:1] | Pack_All_Channels [in:10] |
| tensionRefLeft_N [out:1] | Pack_All_Channels [in:11] |
| tensionRefRight_N [out:1] | Pack_All_Channels [in:12] |
| currentLeft_A [out:1] | Pack_All_Channels [in:13] |
| currentRight_A [out:1] | Pack_All_Channels [in:14] |
| omegaLeft_radps [out:1] | Pack_All_Channels [in:15] |
| omegaRight_radps [out:1] | Pack_All_Channels [in:16] |
| tempLeft_degC [out:1] | Pack_All_Channels [in:17] |
| tempRight_degC [out:1] | Pack_All_Channels [in:18] |
| forceX_N [out:1] | Pack_All_Channels [in:19] |
| forceY_N [out:1] | Pack_All_Channels [in:20] |
| forceYRef_N [out:1] | Pack_All_Channels [in:21] |
| faultCode [out:1] | Pack_All_Channels [in:22] |
| engagementBlend [out:1] | Pack_All_Channels [in:23] |
| allocationError_N [out:1] | Pack_All_Channels [in:24] |
| voltageLeft_V [out:1] | Pack_All_Channels [in:25] |
| voltageRight_V [out:1] | Pack_All_Channels [in:26] |
| payoutLeft_m [out:1] | Pack_All_Channels [in:27] |
| payoutRight_m [out:1] | Pack_All_Channels [in:28] |
| Pack_All_Channels [out:1] | sim_data [in:1] |

## 8. 运行时怎样判断自己看懂了

检查时间数组长度、通道顺序和单位；27/28路是左右放索量，并不是伸长量。

建议一次只在软件副本改变一个参数：从本页输入表任选一通道，追到上游物理块，再在MAT数据中找到相同通道。

自查：能否说出输入顺序与单位？能否指出哪个块保存状态、哪个只作代数运算？能否从一个输出反向找到来源？能否解释限幅前后差值和参数改变后的趋势？若这些仍不清楚，先沿第6节的一条完整通路逐块读，不必一次理解全部闭环。
