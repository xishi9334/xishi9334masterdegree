# AEDT Workflow MCP

## Maxwell 3D 完整求解工程备份

**[下载 Maxwell_D_solved.zip（644.4 MB）](https://github.com/xishi9334/xishi9334masterdegree/releases/download/simulation-backups/Maxwell_D_solved.zip)** · [查看同一 Release 中的 Motion、Simulink 备份](https://github.com/xishi9334/xishi9334masterdegree/releases/tag/simulation-backups)

压缩包包含双盘电涡流制动器 D 模型的 27 组 Maxwell 3D 工程及求解结果，涵盖 24 个恒流查表节点、1 个独立插值验证点和 2 个 24 V 直供算例。完整解压后，保持每个 `.aedt` 文件与对应的 `.aedtresults` 文件夹同级，用 AEDT 2024 R2 打开工程。[查看工况说明、转矩表和原始曲线](AD3D/LUT24/)。

文件大小为 644,423,681 字节。SHA-256 校验值为 `ffd739b3ade4c6b5b2cf293f88d5724ff2525da6e1b186fc7a2f6781488b7d1d`。

## MCP 工具

面向 Windows 上的 Ansys Electronics Desktop。通过 stdio 提供 19 个工具，默认连接 `127.0.0.1:50051` 上已启动的 AEDT 2024 R2。

| 操作 | 工具 |
| --- | --- |
| 会话 | `status`、`connect_aedt`、`disconnect_aedt` |
| 工程和设计 | `list_projects`、`list_designs`、`new_project`、`open_project`、`save_project`、`create_design`、`inspect_design` |
| 参数和几何 | `set_variable`、`create_box`、`create_cylinder` |
| Maxwell 3D 静磁分析 | `create_air_region`、`assign_face_current`、`create_static_setup`、`create_linear_sweep`、`solve_setup`、`export_static_field` |

设计创建覆盖 Maxwell 3D 的 Magnetostatic、EddyCurrent、Transient 和 HFSS 的 DrivenModal。完整的专用建模、激励和场导出流程适用于 Maxwell 3D 静磁分析。`solve_setup` 也可以运行已经配置好的分析或 Optimetrics 设置。扫参成功以 AEDT 求解调用返回值为准，普通分析另检查是否有可读解。

## 接入 Codex

请先安装 AEDT 并确认 Maxwell 具备可用的求解许可。[配置模板](codex_aedt_workflow.toml) 假设仓库位于 `D:\repos\xishi9334masterdegree`。请按实际位置修改 Python、服务脚本、工作目录及 AEDT 安装路径，将模板中的两个配置段合并到 Codex 配置中，然后重启客户端。

新建环境时，使用 Python 3.12–3.14。在本目录执行以下 PowerShell 命令，随后将配置中的 `command` 指向新环境的 `python.exe`。

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe aedt_workflow_mcp.py doctor
```

在装有 AEDT 的 Windows 主机上启动 gRPC。以下示例使用 `ANSYSEM_ROOT242`，如果安装位置由其他方式配置，可改用实际 `ansysedt.exe` 路径。配置中的 `[mcp_servers.aedt_workflow.env]` 显式设置此变量；单独运行测试时，也需在当前 PowerShell 进程中设置它。测试客户端会将安装目录和许可证服务器变量传入 MCP 子进程。

```powershell
$env:ANSYSEM_ROOT242 = 'D:\Program Files\AnsysEM\v242\Win64'
& "$env:ANSYSEM_ROOT242\ansysedt.exe" -grpcsrv 50051
```

MCP 连接前核对端口与 AEDT 进程对应关系。若启动的是 `-ng` 模式，应给 `connect_aedt` 传入 `non_graphical=true`。修改端口时，应使 AEDT 启动参数、MCP 配置和测试脚本一致。当前配置使用本机非加密 gRPC，操作目标固定为 `127.0.0.1`。

## 验证

以下命令中的 `<python>` 使用配置对应的 Python 可执行文件。`doctor` 分别检查环境变量指向的可执行文件、Windows 回环套接字以及端口连通性。`--protocol-only` 只检查 MCP 握手、工具发现和 `status`。

```text
<python> -B -m unittest -v test_aedt_workflow
<python> -B aedt_workflow_mcp.py doctor
<python> -B smoke_aedt.py --protocol-only
<python> -B smoke_aedt.py --model-only
<python> -B smoke_aedt.py
```

完整算例创建一个带随机名称的新工程，包含铜导体、空气域、两个方向相反的端面电流和自适应设置。求解后，工作目录中应出现 `.aedt` 工程和一个非空的 `*_B.fld` 场文件。算例用于验证接口连通性，未设置磁场数值验收公差。

工程在被 `new_project` 创建或由 `open_project` 显式打开后，方可通过本次 MCP 会话编辑。编辑现有工程前可将工程副本放入工作目录。`save_project` 会保存已选文件，导出工具要求新文件名。`disconnect_aedt` 会释放 Python 连接，并保留 AEDT 及其中打开的工程。

几何坐标可用 `"10mm"` 这类带单位的表达式，纯数值使用当前模型长度单位。Optimetrics 的起止值及步长使用变量的单位。工程、设计和设置名称应从查询结果中选取。

`export_static_field` 的 `sample_points_m` 固定以米输入。例如在毫米模型中采样 (3, 0, 10) mm，传入 `[[0.003, 0, 0.010]]`。工具会换算为模型长度单位写入临时采样文件。导出的 `.fld` 坐标仍以米表示，B 使用 T，H 使用 A/m。工具逐行检查点数、坐标和矢量分量，验证失败时不会发布文件。

参考项目为 [Ansys 官方 PyAEDT-MCP](https://github.com/ansys/pyaedt-mcp) 和 [LaplaceYoung 的 AEDT MCP](https://github.com/LaplaceYoung/ansys-aedt-mcp)。静磁算例的电流边界依据 [Ansys Maxwell 静磁场说明](https://ansyshelp.ansys.com/public/Views/Secured/Electronics/v242/en/Subsystems/Maxwell/Content/MagnetostaticFieldCalculation.htm)。

## Maxwell 3D 仿真实例

[双盘电涡流制动器 D 模型](AD3D/)包含恒流与 24 V 电压驱动两份教学工程。
