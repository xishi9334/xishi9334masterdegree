function P=hao_parameters
% 修改本文件后执行 run_hao。全部为 SI 单位，额定值、控制增益为试算假设。
P.m=1000; P.v0=40; P.g=9.81; P.b=5; % 质量、挂索速度、重力加速度、半跨
P.r=.10; P.J=.15; P.B=.10; P.eta=.95; % 直接传动，效率为卷筒到制动器
P.k=40000; P.d=250; % 单侧等效索刚度和黏性阻尼，非实测
P.tau=.030; P.limit=800; % 制动转矩一阶时间常数和饱和上限
P.fixed=550; % 两侧恒转矩指令，实际转矩从零起升
P.Ts=.002; P.step=.0005; P.endTime=6;
P.lead=.045; % 仅提前读取事先定义的前馈表，反馈只用当前与过去的测量值
P.Kp=.002; P.Ki=.25; P.Kd=.00035; P.Tf=.02;
P.mode=2; % 0 恒定，1 前馈，2 前馈+PID
P.gainL=1; P.gainR=1; % 执行器实际增益，偏差试验时改变
% v1.3 给出标称时间表。变更物理参数后仍对照同一基准，不隐式重算目标。
A=readtable(fullfile(fileparts(mfilename('fullpath')),'benchmark.csv'));
P.ref=[A.time_s A.tension_N A.oldJB_required_brake_Nm];
end

