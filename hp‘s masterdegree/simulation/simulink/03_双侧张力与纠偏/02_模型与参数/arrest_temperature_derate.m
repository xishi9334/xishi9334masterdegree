function factor = arrest_temperature_derate(temperature,P) % 根据制动器温度计算0～1的转矩降额系数。
%ARREST_TEMPERATURE_DERATE Linear placeholder between derate and trip.
if temperature <= P.brakeDerateStart_degC % 判断“temperature <= P.brakeDerateStart_degC”；只有条件成立才执行随后的这一分支，用于根据制动器温度计算0～1的转矩降额系数。
    factor = 1; % 温度未达到降额起点，保留100%模型制动力矩能力。
elseif temperature >= P.brakeTripTemperature_degC % 仅在前面分支未满足时继续判断“temperature >= P.brakeTripTemperature_degC”，选择对应工况或绘图处理。
    factor = 0; % 温度达到跳闸边界，把模型转矩降额系数置0；这只是当前热保护建模规则。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    factor = (P.brakeTripTemperature_degC-temperature)/ ... % 用跳闸温度减当前温度作为线性降额分子；温度越高，该系数越小，分母在下一行补齐。
        (P.brakeTripTemperature_degC-P.brakeDerateStart_degC); % 用跳闸点与降额起点之间的温差归一化，令中间温区降额系数从1线性降到0。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前根据制动器温度计算0～1的转矩降额系数的语句块；返回上一层流程，不额外产生控制信号或数值状态。
