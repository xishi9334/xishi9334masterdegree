function P=advanced_params() % 在03精细对象参数基础上设置05工况及默认零值的横向测试力。
% Same nominal physical parameters as stage03; edited in one place.
P=detailed_arresting_params(); % 读取03或05精细对象的集中参数，原始占位值不会在此自动变成实测值；结果保存为当前模型物理、控制和统计参数结构P。
P.controlMode=2; % 设置或记录旧双侧模型控制模式：0恒流、1纵向闭环、2纵向闭环加差动纠偏。
P.externalLateralForce_N=0; % Test-only constant force at CG, not a cable force.；逐行说明：设置或记录施加在质心处的额外横向测试力，单位N；默认0，不直接施加尾钩偏航力矩。
end % 结束当前在03精细对象参数基础上设置05工况及默认零值的横向测试力的语句块；返回上一层流程，不额外产生控制信号或数值状态。
