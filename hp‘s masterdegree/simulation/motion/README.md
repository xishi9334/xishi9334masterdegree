# Virtual.Lab Motion 13.3 整机实操

最新整机方案见[第 17 步](START.html#17)和[统一步长试验](Uniform/Review.html)。双击 Uniform/Run.cmd 复算统一档，或用 Uniform/RunMatrix.cmd 复算降低重试的分组方案。144 组均以 0.20 ms 最大步长完成。详情见[复算说明](Uniform/README.md)。

上一轮对照见[第 16 步](START.html#16)和[横漂复核](Lateral/Review.html)。双击 Lateral/Run.cmd 复算。144 组通过三档初筛，其中 1213、1223、1233 因 0.20 ms 超时使用更细的步长组合。详情见[复算说明](Lateral/README.md)。

在电脑上用 Git LFS 拉取本目录。确认 Models 内的大文件已下载，再用浏览器打开 START.html。网页需要旁边的 Course 文件夹。第 4 步直接计算，第 5 步回放，第 6 步绘图与导出。

图形工程保留本机的绝对引用。原工作路径为 D:/masterdegree/simulation/motion/1T_UAV_192，入口为 Models/analysis1/Yasuo_Analysis1.CATAnalysis。迁移时请用软件的桌面功能检查链接，勿覆盖已有工作目录。完整界面需要 Virtual.Lab 13.3 及有效许可。仅运行 1111 示例可单独复制 FirstRun 目录，按其中的 README 操作。

Grid 是批量计算的源输入，Reports 是统计结果。批算工具依赖本机 Python 环境和工程路径。历史大批量输出和原始压缩包不在此目录。请先备份解集，Compute 可能覆盖同名输出。


第 13 步的 [长跑道验证副本](Runway/README.md) 与基准模型分开。原 +90 m 工况仍越界。

第 14、15 步介绍矩阵重试、能量核算和步长敏感性。打开 [整机对照页](Audit/Review.html)，按 [复算说明](Audit/README.md) 运行独立输入。该批为横漂修正前的历史对照，108 组同时通过两项初筛。
