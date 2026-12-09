function [out,z]=advanced_controller_step(t,u,z,P,C) % 根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态。
% Input: [TL TR x y vx vy psi r omegaL omegaR tempL tempR].
% State: [I_L I_R refL refR intY mpcRefL mpcRefR flag ms slack viol tick ...].
% Output: [iL iR refL refR vref Fy engage allocErr qpFlag qpMs slack qpViol kpL kpR intY method].
dt=C.Ts; method=C.method; % 取内环周期dt（s）及本次算法编号method；以下在相同采样周期上选择固定PI、调度或预测控制。
g=arrest_geometry([u(3:8)],P); % 将输入中的[x,y,vx,vy,psi,r]交给几何函数，得到两侧索长、变化率、单位方向及尾钩位置。
r=arrest_reference_manager([u(3) u(5)],P); % 用测量质心x和纵向速度vx生成[vRef,纵向制动力正幅值,行程]，后续上层分配使用该参考。
state=[u(4);u(6);u(7);u(8)]; % 组成4×1侧向状态[y,vy,psi,r]，分别为m、m/s、rad、rad/s，供LQR/LQI反馈。
fy=-P.lateralPositionGain_Npm*state(1)-P.lateralVelocityGain_Nspm*state(2) ... % 先由横偏与横向速度产生回中及阻尼力（N）；两项负号使其反抗现有偏移与横向运动，下一行继续叠加偏航反馈。
   +P.yawAngleGain_NpRad*state(3)+P.yawRateGain_NspRad*state(4); % 加入偏航角和偏航角速度反馈形成完整Fy；正号来自尾钩位于质心后方的耦合关系，不能照搬普通平移负反馈符号。
integralNew=z(5); % 先保留上一步横向积分状态z(5)，只有LQI分支才按照误差或泄漏更新它。
if method==3 || method==4 % 只有LQR或LQI方案才用工作点最优状态反馈替换原侧向引导；判定条件为“method==3 || method==4”。
    force=max(min(r(2),C.forceGrid_N(end)),C.forceGrid_N(1)); % 将纵向制动力限制在已设计增益表的首末工作点之间，避免interp1越界后返回NaN。
    if method==3 % LQR分支使用4维侧向状态，不加入横向积分；判定条件为“method==3”。
        K=interp1(C.forceGrid_N,C.Klqr,force,'linear'); % 按当前纵向制动力线性插值四个LQR状态增益，得到1×4反馈矩阵K。
        fy=-K*state; % 采用LQR负状态反馈Fy=−K[y,vy,psi,r]ᵀ，输出期望横向索力，单位N。
    else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
        K=interp1(C.forceGrid_N,C.Klqi,force,'linear'); % 按相同制动力工作点插值五个LQI增广状态增益，最后一项用于横向误差积分。
        % lqi uses integral(reference-output), hence the negative y update.
        integralNew=min(max(z(5)+dt*(-state(1)-C.lateralIntegralLeak_pS*z(5)), ... % 用前向欧拉积累参考0减实测y，同时按泄漏系数衰减旧积分；下一行把结果裁剪到积分上下界。
            -C.lateralIntegralMax_ms),C.lateralIntegralMax_ms); % 对横向积分施加对称幅值边界，单位m·s；这能限制积分状态，但并不单独保证非线性闭环稳定。
        fy=-K*[state;integralNew]; % 将4个侧向状态与1个积分状态组成5×1增广向量，通过LQI负反馈得到横向力N。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
fyUnsat=fy; fy=min(max(fy,-P.lateralForceMax_N),P.lateralForceMax_N); % 保存未限幅横向力，随后将Fy裁剪到±横向力上限；两者差异用于判断LQI是否因饱和而暂停积分。
a=arrest_tension_allocator([r(2) fy g(5:9) 2],P); % 把纵向制动力、Fy、四个索方向分量、尾钩x及模式2传入分配器，返回左右张力参考、渐入系数和分配误差。
desired=a(1:2); % 只取分配器前两项作为左右目标张力，单位N；此时尚未经过本控制步的参考斜率限制。
if method==4 % LQI分支需要检查横向积分在饱和或几何不可实现时是否应暂停增长；判定条件为“method==4”。
    achievable=g(6)*a(1)+g(8)*a(2); % 将左右张力参考分别乘其横向单位方向，计算当前几何下能够提供的横向合力N。
    % Freeze integral when a growing integral asks for unavailable force.
    if abs(fyUnsat-fy)>1e-6 || abs(achievable-fy)>0.5 % 判断“abs(fyUnsat-fy)>1e-6 || abs(achievable-fy)>0.5”；只有条件成立才执行随后的这一分支，用于根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态。
        integralNew=z(5)*exp(-C.lateralIntegralLeak_pS*dt); % 暂停加入新横偏误差，仅让已有积分按指数规律泄漏，缓解饱和后的积分滞留。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if method==5 % MPC方案需要按独立上层采样时钟求解并保持参考；判定条件为“method==5”。
    stride=round(C.mpcTs/dt); % 将MPC的50 ms周期除以内环5 ms周期，得到每10个内环步执行一次上层QP的调度倍数。
    if mod(round(z(12)),stride)==0 % 利用离散步计数器取余判断是否到达MPC更新时刻；其余内环时刻只保持上次参考。
        [desired,diag]=advanced_mpc(t,u,z(3:4),P,C); % 以当前时间、测量及上次已施加参考求解约束MPC；同时取得退出标记、耗时、松弛与约束残差。
        z(6:11)=[desired(:);diag(:)]; % 将2项上层参考和4项诊断存入6个离散记忆位置，使两次MPC求解之间仍能输出最近结果。
    else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
        desired=z(6:7)'; % 非MPC采样时刻读取保持的两侧参考，并转成行向量供内环计算；此处不重新求解QP。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
    fy=g(6)*desired(1)+g(8)*desired(2); % 将MPC给出的左右参考投影为当前横向力，用于统一日志与分配误差显示。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
if method>=1 % 方法1～5采用参考平滑，固定PI基准不经过此处理；判定条件为“method>=1”。
    ref=z(3:4)'+min(max(desired-z(3:4)',-C.referenceRate_Nps*dt),C.referenceRate_Nps*dt); % 把本步目标与上次参考之差限制在±变化率×dt内，再加回旧参考；逐步逼近目标而不产生任意参考跳变。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    ref=desired; % 固定PI基准直接使用分配器目标，不引入参考平滑，作为与后续方案的公平比较起点。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
ref=min(max(ref,P.tensionReferenceMin_N),P.tensionReferenceMax_N); % 对左右张力参考再次执行非负及上限裁剪；限制的是命令参考，而非已经发生的真实机械冲击。
if u(5)<=P.stopSpeedThreshold_mps, ref=[0 0]; integralNew=0; end % 纵向速度降至制动释放阈值时把两侧参考和横向积分清零，进入停车终止处理；该清零不计入运动期间斜率指标。
kp=P.tensionKp_ApN*[1 1]; ki=P.tensionKi_ApNs*[1 1]; % 以同一名义张力PI参数初始化左右通道：Kp单位A/N，Ki单位A/(N·s)，后续可按各侧转速分别调度。
if method>=2 && C.scheduledInner % 只有调度方案且内环调度开关开启时才按卷筒速度和索路几何调整PI增益；判定条件为“method>=2 && C.scheduledInner”。
    speed=min(max(abs(u(9:10)),C.gainSpeedBreakpoints(1)),C.gainSpeedBreakpoints(end)); % 取左右卷筒角速度绝对值，并限制到调度断点范围，防止增益插值越界。
    angle=min(max(mean(abs(g([5 7]))),0),1); % 求两条索纵向单位方向绝对值的平均值，作为0～1的索路几何调度量；不是以rad表示的夹角。
    angleScale=interp1(C.gainAngleBreakpoints,C.angleScale,angle,'linear'); % 按索的纵向投影查得几何增益倍率，接索初期纵向力能力较弱时通常降低增益。
    kp=kp.*interp1(C.gainSpeedBreakpoints,C.kpScale,speed,'linear')*angleScale; % 分别用左右转速倍率与公共几何倍率修正比例增益；.*是逐通道相乘，不是矩阵乘法。
    ki=ki.*interp1(C.gainSpeedBreakpoints,C.kiScale,speed,'linear')*angleScale; % 同样修正左右积分增益，保留原积分状态而不因调度跳变而将积分清零。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
err=ref-u(1:2); % 计算左右张力参考减滤波实测张力的误差，单位N；正误差要求增加制动电流。
ff=ref*P.drumRadius_m/(P.brakeTorqueConstant_NmPerA*P.transmissionEfficiency); % 将张力参考经τ=T×r及电流转矩常数换成前馈电流A，并用效率补偿传动损失。
raw=ff+kp.*err+z(1:2)'; % 前馈电流、比例电流与积分电流相加，得到还未限幅的左右电流命令A。
cmd=min(max(raw,P.currentCommandMin_A),P.currentCommandMax_A); % 将两侧电流命令裁剪到允许上下界；独立安全层与执行器动态仍会在其后继续作用。
z(1:2)=min(max(z(1:2)+dt*(ki.*err+P.tensionAntiWindupGain_pS*(cmd-raw))', ... % 离散更新两侧积分电流：Ki×张力误差加上饱和差反算项；cmd−raw让积分朝消除饱和的方向回退，下一行施加状态限幅。
    P.tensionIntegratorMin_A),P.tensionIntegratorMax_A); % 把更新后的左右积分电流限制在独立积分状态上下界，单位A，避免长期饱和产生过大积分记忆。
if u(5)<=P.stopSpeedThreshold_mps, cmd=[0 0]; z(1:2)=0; end % 到达制动释放速度后同时清零电流输出和左右积分状态，避免停车后残留制动命令。
z(3:4)=ref(:); z(5)=integralNew; z(12)=z(12)+1; % 保存本步左右参考和横向积分，并把离散步计数加1，供下一步平滑及MPC周期调度使用。
out=[cmd ref r(1) fy a(3) norm(a(3)*[-r(2);fy]-[g(5) g(7);g(6) g(8)]*ref(:)) ... % 开始按统一顺序打包电流、张力参考、速度参考、横向力、渐入系数和二维分配残差；norm给出合力误差N。
    z(8:11)' kp integralNew method]'; % 继续追加4项MPC诊断、左右Kp、横向积分和方法编号，最后转成16×1列向量供Simulink输出。
assert(numel(out)==16 && all(isfinite(out)),'Invalid controller output'); % 同时验证输出维度为16且所有分量均有限；尺寸不符或NaN/Inf时立即报错，避免无效控制继续运行。
end % 结束当前根据12维测量与内部离散状态完成一个5 ms控制步，返回16维命令诊断及更新后的状态的语句块；返回上一层流程，不额外产生控制信号或数值状态。
