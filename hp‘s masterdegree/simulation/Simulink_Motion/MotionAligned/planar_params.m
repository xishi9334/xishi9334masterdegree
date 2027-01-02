function P=planar_params
% 修改本文件后执行 run_buffer。全部为 SI 单位，额定值、控制增益为试算假设。
P.m=1000; P.v0=50; P.g=9.81; P.b=5; % 质量、挂索速度、重力加速度、半跨
P.r=.10; P.J=.15; P.B=.10; P.eta=.95; % 直接传动，效率为卷筒到制动器
P.k=40000; P.d=250; % 单侧等效索刚度和黏性阻尼，非实测
P.tau=.030; P.limit=800; % 制动转矩一阶时间常数和饱和上限
P.fixed=550; % 两侧恒转矩指令，实际转矩从零起升
P.Ts=.002; P.step=.0005; P.endTime=6;
P.lead=.045; % 仅提前读取事先定义的前馈表，反馈只用当前与过去的测量值
P.Kp=.002; P.Ki=.25; P.Kd=.00035; P.Tf=.02;
% MPC 的终端代价权重 y、psi、r、vy、x、vx；横向过载罚项和起罚值；
% 张力罚项、转矩平滑、距离目标、过程横移权重及首次/滚动迭代上限
P.nmpc=[215 23000 600 22 2.4 16 180 4.40 .00019 2.5 70.2 .12 300 15];
P.on=0;P.off=6;P.frac=1;P.lam=1;P.mu=1;
P.mode=6; % 0 恒流等效，2 同目标张力 PID，3 原差动，4 GA 整定，5 NMPC
P.e=1; P.psi=deg2rad(4); % 重心横移 m、机头偏航 rad，向左为正
P.h=1.8; P.Iz=2500; % 钩后置 m，偏航转动惯量 kg m²
P.Cy=1400; P.Cr=3500; P.Fmax=4400; % 机体系轮胎侧向阻尼、偏航阻尼及侧力上限
P.diffLimit=3000; % 单侧张力目标允许的增减量 N
P.Q=diag([1 .1 80 1]);P.Qend=diag([30 5 800 10]);P.R=.035;
P.gainL=1; P.gainR=1; % 执行器实际增益，偏差试验时改变
% v1.3 给出标称时间表。变更物理参数后仍对照同一基准，不隐式重算目标。
A=readtable(fullfile(fileparts(mfilename('fullpath')),'benchmark.csv'));
P.ref=[A.time_s A.tension_N A.oldJB_required_brake_Nm];
P.K=planar_gains(P,A);
tt=(0:P.Ts:A.time_s(end))';
P.K=[P.K interp1(A.time_s,[A.x_m A.v_mps],tt)];
here=fileparts(mfilename('fullpath'));
P.ga=[sscanf(fileread(fullfile(here,'normal.txt')),'%f')' sscanf(fileread(fullfile(here,'middle.txt')),'%f')' sscanf(fileread(fullfile(here,'severe.txt')),'%f')'];
P.ga=[P.ga sscanf(fileread(fullfile(here,'opposite.txt')),'%f')'];
assert(numel(P.ga)==112);
end
