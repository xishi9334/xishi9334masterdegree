# Model Bus 与 Simulink 通信对照

[单向基准](ModelBus_Simulink.csv)比较模型交换和协同仿真。[双向反馈](feedback_v1.0.csv)对比原生 Simulink、两类 FMU 和三种 TCP 调度。[逐帧计时](frames_v1.0.csv)记录回包仿真时间和发包至读完耗时。

优先在相同通信周期下比较。TCP 每帧的往返耗时、解曲线达到同一阈值的时间偏移、整次仿真墙钟时间是三个不同指标。结果来自简化通信试验，不能直接当作整机控制延迟。

随附 MATLAB 测试和通信函数供查阅。复现实验需要本机 Model Bus 工程、导出的 FMU、相应 TCP 服务和路径设置。安装日志、会话配置及中间文件留在本机。
