function y = arrest_command_selector(u,P) % 按旧模型模式在恒流基准与左右闭环电流之间选择输出。
%ARREST_COMMAND_SELECTOR Select baseline or closed-loop current commands.
% u = [mode iLeftPI iRightPI].
mode = round(u(1)); % 把模式或离散步计数转换为整数，避免浮点表示影响周期判定；结果保存为原精细模型的整数控制模式0、1或2。
if mode == 0 % 判断“mode == 0”；只有条件成立才执行随后的这一分支，用于按旧模型模式在恒流基准与左右闭环电流之间选择输出。
    iLeft = P.constantCurrent_A; % 恒流模式直接为左制动器给定参数中的固定电流A，不使用张力PI输出。
    iRight = P.constantCurrent_A; % 同样为右制动器给定固定电流A，形成对称恒流基准。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    iLeft = u(2); % 闭环模式取输入向量第2项作为左侧PI电流命令A，保留两侧独立控制。
    iRight = u(3); % 闭环模式取输入向量第3项作为右侧PI电流命令A。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
y = [iLeft iRight]; % 按[左电流,右电流]顺序输出模式选择后的两个命令，单位A。
end % 结束当前按旧模型模式在恒流基准与左右闭环电流之间选择输出的语句块；返回上一层流程，不额外产生控制信号或数值状态。
