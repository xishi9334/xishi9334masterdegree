# 2124 跑道边界复核

在 START.html 选择第 13 步。本地可直接打开 Runway/Study/Models/analysis1/Yasuo_Analysis1.CATAnalysis。GitHub 版避免重复上传整机，在完整下载 motion 和 Git LFS 文件后，用 PowerShell 运行 Runway/MakeStudy.ps1。它只建立 Study 目录，保留原模型。若已有 Study 则停止。也可以手动复制 Models 和 Tables 到空的 Runway/Study，再用这里的 GlobalFixedToGroundPart.CATPart 替换副本 Models/analysis1 下的同名零件。

关闭其他同名工程。核对外部表格链接，右键 Solution Set，选择 Set Working Folder to Model Folder，确认输出路径包含 Study，再运行 Compute。复制过来的旧结果不能用于判断本次是否成功。此例没有修改实际跑道尺寸假设之外的制动参数。若实际要求 +90 m 内停车，本工况仍不合格。

Results.csv 中 Base 为原配置复算，CAD 为副本图形界面计算，Fine 是长跑道 0.10 ms，Flat 为加长组再将平路样条端点扩展。位置 m，时间 s，速度 m/s，力 N，能量 J。cross 是前轮第一次超过 +90 m 的采样时间。speed 是机身纵向速度。noseMax 是前轮中心最大纵向坐标。peakX 是三轮中心最大绝对横坐标。压缩量取轮心与路面间距导出的几何代理量。判定不包含机头外伸或真实安全余量。

脚本复算需要在本目录下用 Python 运行 Replay.py Base Long Fine Flat。它以本机导出的 2124 基准输入为模板，逐组运行 motionslv.exe，各组输出到独立目录。Long 与 CAD 的动力学输入一致，图形工作目录字段不同。Review.py 在脚本复算后从本机 13.3 的该模型专用二进制布局读取指标，另存 ReplayResults.csv。原始测量值保留在 Results.csv。每次全套复算预留至少 2 GB。