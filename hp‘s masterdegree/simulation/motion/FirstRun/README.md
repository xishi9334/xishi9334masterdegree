# 整机拦阻入门算例 1111

只需复制整个 FirstRun 文件夹。请使用英文短路径，在已安装 LMS Virtual.Lab Motion 13.3 且有可用求解许可、Python 3.8 以上的 Windows 电脑上双击 Run.cmd。默认使用本机 Simcenter 随附的 Python，其他电脑可将 Python 加入 PATH。更换安装目录时用 VL_HOME 指向含 DynMotionSolver 的 VirtualLab 目录。

- Case.LMSMotionSolverInput 保存整机动力学求解输入和数值曲线，工作路径使用当前目录。它可独立求解，无需 CAD、历史结果、Excel 或旧项目文件。图形编辑请使用上级 Models 下的整机。
- Run.py 只用标准库，读取本算例对应的固定二进制通道布局，校验输入指纹与参考值。请保留原输入。要研究其他工况，回到主项目运行 Dynamics.cmd。
- 运行时预留 1 GB。再次运行会更新 Output 下同名结果。请关闭占用结果文件的程序，勿同时运行两次。
- 看到 PASS 1111 后，打开 Output/Summary.txt。首帧至停车约 4.307 s，纵向位移约 143.41 m，停车事件触发速度约 1 m/s。完整曲线见 Output/Trace.csv。警告及停止事件见 Output/Case.LMSMotionInfo。
- 这是沿跑道入场的数值示例，使用 0.10 ms 最大步长、1 ms 输出间隔。PASS 仅表示在教学基准容差内。出现 [1027] 需要结合停止事件、积分统计和时程判断。
