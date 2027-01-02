function P=arresting_model_data(model) % 为解释执行函数显式读取所属模型参数，避开其默认读取基础工作区的行为。
workspace=get_param(model,'ModelWorkspace'); % 根据表达式中固定的模型名取得该模型专用工作区，不依赖当前窗口或当前阶段。
P=workspace.getVariable('P'); % 每次取实际生效的P，因此SimulationInput在本次仿真中的覆盖也能传入索路与安全函数。
end % 返回参数结构，不缓存默认值，也不写入基础工作区。
