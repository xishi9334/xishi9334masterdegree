function [command,diagnostic]=advanced_mpc(t,u,previous,P,C) % 构造带张力参考幅值、斜率与预测软边界的QP，并返回当前双侧参考和求解诊断。
% Successive geometry scheduling, affine prediction, 2 tension references.
% QP hard constraints: reference amplitude and per-upper-tick rate.
% Shared dimensionless slack softens predicted tension, y and yaw bounds.
N=C.horizon; h=C.mpcTs; nx=8; nu=2; % 定义预测步数N、上层周期h（s）、8维预测状态和每步2维左右张力参考，确定全部预测矩阵尺寸。
x=[u(3)-P.initialCGX_m;u(5);u(4);u(6);u(7);u(8);u(1);u(2)]; % 组成8×1初始预测状态[行程,vx,y,vy,psi,r,TL,TR]；行程减去初始质心x以统一停车距离零点。
F=eye(nx); G=zeros(nx,nu*N); affine=zeros(nx,1); % 从初始状态的单位传播、零控制响应和零仿射响应开始递推，F为8×8，G为8×2N。
Phi=zeros(nx*N,nx); Gamma=zeros(nx*N,nu*N); offset=zeros(nx*N,1); target=zeros(nx*N,1); % 预分配N步堆叠预测矩阵和目标：Phi为8N×8、Gamma为8N×2N，偏置和目标均为8N×1。
Q=zeros(nx*N); % 预分配8N×8N状态代价矩阵，稍后按每一步的预测几何写入相应8×8对角块。
for j=1:N % 令j遍历“1:N”，按预测时域逐步建立状态传播、控制传播和目标代价。
    future=j*h; % 当前预测步距现在的时间为j×h，单位s；用于外推位置与参考停车轨迹。
    xn=x(1)+max(x(2)*future-0.5*P.nominalDeceleration_mps2*future^2,0); % 按当前速度及名义减速度外推纵向行程，并使预计增加的行程不为负；用于更新未来索夹角。
    g=arrest_geometry([P.initialCGX_m+xn x(3) max(x(2)-P.nominalDeceleration_mps2*future,0) x(4:6)'],P); % 用预测纵向位置、当前横向姿态及非负预测速度重算索路；这是按预计几何调度的近似，不是完整非线性滚动优化。
    A=zeros(nx); B=zeros(nx,2); c=zeros(nx,1); % 为当前预测步建立连续模型ẋ=A×x+B×张力参考+c，分别预分配8×8、8×2和8×1矩阵。
    A(1,2)=1; A(2,2)=-P.longitudinalViscous_Nspm/P.mass_kg; % 行程导数等于vx；纵向速度导数包含−纵向阻尼/m×vx，对应A的第1、2行。
    A(2,7:8)=g([5 7])/P.mass_kg; % 将左右真实张力通过各索纵向方向投影并除以质量，得到它们对纵向加速度的作用。
    c(2)=-P.rollingResistanceCoeff*P.gravity_mps2; % 以负方向恒定项加入滚阻加速度−μg；预测中的此项是近似，不是停车后的接触静力学模型。
    A(3,4)=1; A(4,4)=-P.lateralDamping_Nspm/P.mass_kg; % 横向位置导数等于vy，横向速度受到−横向阻尼/m的衰减作用。
    A(4,7:8)=g([6 8])/P.mass_kg; % 将左右索张力的横向分量除以质量，写入横向加速度对张力的线性关系。
    A(5,6)=1; A(6,6)=-P.yawDamping_NmspRad/P.yawInertia_kgm2; % 偏航角导数等于r，偏航角速度受到−偏航阻尼/J的衰减作用。
    rx=-P.hookBehindCG_m*cos(x(5)); ry=-P.hookBehindCG_m*sin(x(5)); % 根据当前预测偏航角求尾钩相对质心的二维力臂，单位m；负号表示尾钩位于机体后方。
    A(6,7:8)=(rx*g([6 8])-ry*g([5 7]))/P.yawInertia_kgm2; % 用二维叉积rx×Fy−ry×Fx除以偏航惯量，得到左右张力分别引起的偏航角加速度。
    Fx=g([5 7])*x(7:8); Fy=g([6 8])*x(7:8); % 按当前张力工作点计算纵横向索合力N，供偏航方程对姿态的局部线性化使用。
    A(6,5)=P.hookBehindCG_m*(sin(x(5))*Fy+cos(x(5))*Fx)/P.yawInertia_kgm2; % 计算尾钩力矩对偏航角的局部导数并除以惯量，将纵向制动对偏航的恢复作用纳入预测模型。
    c(6)=-A(6,5)*x(5); % 补偿新增姿态线性项在当前工作点造成的常数偏移，使近似模型在此点保持一致而不重复计入力矩。
    A(7:8,7:8)=-eye(2)/C.tensionLag_s; B(7:8,:)=eye(2)/C.tensionLag_s; % 用Ṫ=(Tref−T)/τ近似两侧张力内环；τ来自预测配置，不是实物已辨识值。
    Z=expm([A B c;zeros(3,11)]*h); % 对11×11增广矩阵取指数，按零阶保持一次求出8状态、2输入和1常数项的离散传播。
    Ad=Z(1:nx,1:nx); Bd=Z(1:nx,nx+(1:nu)); cd=Z(1:nx,end); % 从增广指数矩阵取离散模型Ad（8×8）、Bd（8×2）和cd（8×1）。
    F=Ad*F; G=Ad*G; G(:,2*j-1:2*j)=G(:,2*j-1:2*j)+Bd; affine=Ad*affine+cd; % 递推自由状态、已布置的控制序列和仿射项传播，并把当前第j步控制输入Bd放到对应两列。
    rows=(j-1)*nx+(1:nx); Phi(rows,:)=F; Gamma(rows,:)=G; offset(rows)=affine; % 将第j步的8行传播关系写入堆叠矩阵，后续统一表达未来全部状态=Phi×当前状态+Gamma×控制序列+offset。
    % Penalize departure from the verified lateral force guidance as well as
    % raw state error; this prevents a short horizon from over-correcting y.
    guide=[0 0 P.lateralPositionGain_Npm P.lateralVelocityGain_Nspm ... % 开始组成横向力引导残差的线性系数，前两项不作用于纵向状态，接着加入横偏及横向速度反馈项。
        -P.yawAngleGain_NpRad -P.yawRateGain_NspRad g(6) g(8)]; % 加上偏航反馈的相反号及左右张力横向投影，使guide×预测状态表示实际横向索力减去原引导需求。
    Q(rows,rows)=C.mpcQ+C.mpcGuidanceWeight*(guide'*guide); % 当前预测步的代价由八状态权重与横向力引导误差平方两部分组成；guideᵀguide为8×8半正定矩阵。
    tr=min(t+future,P.targetStopTime_s); % 取未来绝对时间并限制在名义停车时刻以内，避免参考轨迹停车后又反向运动。
    target(rows)=[P.initialSpeed_mps*tr-0.5*P.nominalDeceleration_mps2*tr^2; ... % 设置预测目标的纵向行程为v0×时间−名义减速度×时间²/2，单位m；目标其余分量在下一行补齐。
        max(P.initialSpeed_mps-P.nominalDeceleration_mps2*tr,0);0;0;0;0;0;0]; % 目标速度为非负的v0−a×时间，侧向和偏航状态目标为0；末两项0与小张力权重共同抑制过大张力，并非强制张力必须为零。
end % 结束当前索引循环的语句块；返回上一层流程，不额外产生控制信号或数值状态。
Q(end-nx+1:end,end-nx+1:end)=C.mpcTerminalFactor*Q(end-nx+1:end,end-nx+1:end); % 放大最后一个预测步的8×8代价块，提高对预测末端误差的重视，但没有添加硬停车终端约束。
D=kron(eye(N)-diag(ones(N-1,1),-1),eye(2)); % 构造2N×2N双侧一阶差分矩阵；D乘参考序列得到首步参考及后续相邻步的参考差。
prev=zeros(2*N,1); prev(1:2)=previous; % 只在前两项存上次实际参考，使D×未来参考−prev的首步也表示相对旧参考的真实增量。
H=2*(Gamma'*Q*Gamma+C.mpcInputWeight*eye(2*N)+C.mpcRateWeight*(D'*D)); % 展开状态误差、输入幅值和输入增量的二次代价，乘2以符合quadprog的0.5×UᵀHU记号。
f=2*(Gamma'*Q*(Phi*x+offset-target)-C.mpcRateWeight*D'*prev); % 展开目标函数对参考序列的一次项，包含自由响应误差及首步相对旧参考的变化率代价。
H=blkdiag((H+H')/2+1e-8*eye(2*N),2*C.mpcSlackWeight); f=[f;0]; % 对称化并轻微正则化H，再扩展一个共同松弛变量；松弛采用二次惩罚，其线性系数为0。
rate=C.mpcTensionRate_Nps*h; % 把每秒参考变化率N/s换为每个50 ms上层周期允许变化的张力N。
Aineq=[D zeros(2*N,1);-D zeros(2*N,1)]; bineq=[rate+prev;rate-prev]; % 用正反两组不等式表达−rate≤D×参考−prev≤rate；松弛列为0，因此参考变化率是硬约束。
% Normalize soft constraints so one common slack has a defined scale.
S=zeros(4,nx); S(1,7)=1/C.mpcPredictedTensionMax_N; S(2,8)=1/C.mpcPredictedTensionMax_N; % 开始构造4×8软边界选择矩阵，前两行分别按50 N参考尺度归一化左右预测张力。
S(3,3)=1/C.mpcLateralSoftBound_m; S(4,5)=1/C.mpcYawSoftBound_rad; % 后两行分别按允许横偏m和偏航rad归一化相应预测状态，使共同松弛具有统一无量纲意义。
select=kron(eye(N),S); SG=select*Gamma; sb=select*(Phi*x+offset); % 将4个归一化软边界复制到所有预测步，得到控制序列映射SG及自由响应sb。
Aineq=[Aineq;SG -ones(4*N,1);-SG -ones(4*N,1)]; % 为正反方向预测软边界追加不等式，松弛以负系数进入两组限制，因此增大松弛可以放宽边界。
bineq=[bineq;ones(4*N,1)-sb;ones(4*N,1)+sb]; % 把预测软边界右端统一设为归一化幅值1，并扣除或加上当前自由响应。
lower=[zeros(2*N,1);0]; upper=[P.tensionReferenceMax_N*ones(2*N,1);inf]; % 参考张力均在0～参考上限内，共同松弛非负且无有限上界；这约束的是决策变量，不是所有真实物理状态。
clock=tic; % 在quadprog调用前开始计时；此前构建模型和矩阵所用时间不包含在该耗时指标中。
if C.forceMpcFailure % 此开关只用于强制QP失败验证，开启后应明确记录−99并使用回退；判定条件为“C.forceMpcFailure”。
    solution=[]; flag=-99; % 人为测试时不调用优化器，明确设置空解及−99退出标记，随后验证回退逻辑。
else % 当紧邻if条件不成立时进入此备用分支；与上一个分支互斥执行。
    [solution,~,flag]=quadprog(H,f,Aineq,bineq,[],[],lower,upper,[],C.qpOptions); % 求解带线性不等式和变量边界的凸QP；此处没有等式约束，也未传入初始解，第三个输出为退出标记。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
elapsed=1000*toc(clock); violation=0; slack=0; % 将优化器耗时换为ms，并初始化约束残差与松弛记录；失败情况不会假装具有有效优化解。
if flag>0 && ~isempty(solution) % 只有优化器报告成功且返回非空解时，才继续校验约束残差；判定条件为“flag>0 && ~isempty(solution)”。
    violation=max([Aineq*solution-bineq;lower-solution;solution-upper;0]); % 检查解对全部不等式和变量上下界的最大违反量，额外0保证指标不会为负。
    if violation<=1e-5 % 约束最大残差不超过1e−5才接受优化解，否则即使退出标记为正也转入回退；判定条件为“violation<=1e-5”。
        command=solution(1:2)'; slack=solution(end); % 只施加最优控制序列的第一步左右参考，并记录最后一项共同松弛；其余未来控制步将在下次重新规划。
        diagnostic=[flag elapsed slack violation]; return % 打包退出标记、QP耗时、松弛和残差，并在可行解通过检查后立即返回，跳过回退分支。
    end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
    flag=-98; % 即使优化器标记成功，只要残差不合格也改记为−98，并转入明确的失败回退。
end % 结束当前条件分支的语句块；返回上一层流程，不额外产生控制信号或数值状态。
% Explicit non-optimizing fallback; retains amplitude and slew constraints.
r=arrest_reference_manager([u(3) u(5)],P); g=arrest_geometry(u(3:8),P); % 计算距离速度包线、纵向制动力参考和相对行程；结果保存为距离包线参考[vRef,纵向制动力N,行程m]；计算左右索长、变化率与方向，以及尾钩位置，供受力投影或未来几何调度使用；结果保存为10维索路几何结果：[lL,lR,lDotL,lDotR,uLx,uLy,uRx,uRy,xHook,yHook]。
fy=-P.lateralPositionGain_Npm*u(4)-P.lateralVelocityGain_Nspm*u(6) ... % 计算或保存期望横向索合力，单位N；正向左；表达式在下一行继续。
    +P.yawAngleGain_NpRad*u(7)+P.yawRateGain_NspRad*u(8); % 为QP失败回退的横向引导补齐偏航角和偏航角速度反馈，符号与后置尾钩的力矩约定一致。
a=arrest_tension_allocator([r(2) min(max(fy,-P.lateralForceMax_N),P.lateralForceMax_N) g(5:9) 2],P); % 按索方向正则化求解左右张力参考，并记录几何不可实现的合力残差；结果保存为读取出的纵向加速度时间序列对象，单位m/s²。
command=previous(:)'+min(max(a(1:2)-previous(:)',-rate),rate); % 求解失败后，以原几何张力分配为目标，但仍限制每个上层步相对旧参考的增量，避免回退命令跳变。
command=min(max(command,0),P.tensionReferenceMax_N); % 再次将回退参考限制在非负和张力参考上界内，维持输入幅值约束。
diagnostic=[flag elapsed slack violation]; % 返回失败状态及对应诊断；回退控制能运行并不表示QP已求解成功。
end % 结束当前构造带张力参考幅值、斜率与预测软边界的QP，并返回当前双侧参考和求解诊断的语句块；返回上一层流程，不额外产生控制信号或数值状态。
