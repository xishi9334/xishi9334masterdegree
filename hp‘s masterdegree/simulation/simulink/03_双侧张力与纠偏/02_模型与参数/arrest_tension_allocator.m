function y = arrest_tension_allocator(u,P) % 把纵向制动幅值和横向力需求按当前索方向分配为左右非负张力参考。
%ARREST_TENSION_ALLOCATOR Convert desired planar force to branch tensions.
% u = [FxBrakeMagnitude Fy uLx uLy uRx uRy xHook controlMode].
fxMag = max(u(1),0); % 读取纵向制动力需求的正幅值N并限制非负；真正的负x制动方向在后续目标合力中赋予。
fy = u(2); % 计算或保存期望横向索合力，单位N；正向左。
uL = [u(3);u(4)]; % 计算或保存左索朝向固定导向点的二维单位方向列向量。
uR = [u(5);u(6)]; % 计算或保存右索朝向固定导向点的二维单位方向列向量。
xHook = max(u(7),0); % 读取尾钩纵向位置m并限制非负，用于生成接索渐入系数；此处不是重新计算尾钩几何。
mode = round(u(8)); % 把模式或离散步计数转换为整数，避免浮点表示影响周期判定；结果保存为原精细模型的整数控制模式0、1或2。

if mode < 1 % 恒流模式不需要上层张力分配，直接返回零参考与诊断；判定条件为“mode < 1”。
    y = [0 0 0 0]; % 恒流模式不使用上层分配，按4维接口返回零张力参考、零渐入系数与零分配残差。
    return % 立即结束当前函数；跳过后续步骤，保留本分支已准备好的返回值。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if mode == 1 % 仅纵向控制模式把横向力需求清零，不执行差动纠偏；判定条件为“mode == 1”。
    fy = 0; % 仅纵向闭环模式明确取消横向力需求，不让侧向引导参与左右张力差动分配。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。

% Avoid asking the transverse cable for longitudinal force before a useful
% pull-out angle has formed.
engage = min(max(xHook/P.allocatorEngageDistance_m,0),1); % 按尾钩前进距离线性生成0～1渐入系数，避免刚接索时就要求几何上尚不可实现的完整纵向制动力。
desired = engage*[-fxMag;fy]; % 将制动纵向力写成负x方向、横向力保留方向，再乘接索渐入系数，形成2×1目标合力N。
A = [uL uR]; % 将左右索二维单位方向作为两列组成2×2方向矩阵，满足合力=A×[TL;TR]。
lambda = P.allocatorRegularization; % 计算或保存张力分配矩阵的正则化系数。
t = A'/(A*A'+lambda^2*eye(2))*desired; % 用带lambda²I的正则化最小范数分配求左右张力N，缓解初始两索接近横向时矩阵病态；/在这里是矩阵右除。
t = min(max(t,P.tensionReferenceMin_N),P.tensionReferenceMax_N); % 把求得的左右张力逐侧裁剪到非负和参考上限，物理上索不能承受压力；裁剪后目标合力可能无法精确实现。
achieved = A*t; % 用裁剪后的左右张力重新计算实际可实现的二维参考合力N，而不是继续使用裁剪前的理想解。
allocationError = norm(desired-achieved); % 记录目标合力与可实现合力之间的欧氏距离N，用它辨别几何不足与内环跟踪误差。
y = [t(1) t(2) engage allocationError]; % 按[左参考N,右参考N,渐入系数,合力分配误差N]输出，后续日志按此固定顺序读取。
end % 结束当前把纵向制动幅值和横向力需求按当前索方向分配为左右非负张力参考的语句块；返回上一层流程，不额外产生控制信号或数值状态。
