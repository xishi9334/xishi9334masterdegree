function [a,V]=demo_buffer(policy,e,psi,speed)
% 从当前目录启动，运行示例 demo_buffer('buffer',1.5,6,50)
if nargin<1,policy='buffer';end
if nargin<2,e=1.5;end
if nargin<3,psi=6;end
if nargin<4,speed=50;end
cd(fileparts(mfilename('fullpath')));
P=buffer_config(policy,e,psi,1000);P.v0=speed;
m='BufferNMPC_1t_v1_13';
in=Simulink.SimulationInput(m);
in=in.setVariable('P',P,'Workspace',m);
out=sim(in);
[a,V]=planar_measure(out,P);k=round(.010/P.step);T=[V.TL_N,V.TR_N];
R=max((T(1+k:end,:)-T(1:end-k,:))/.01,[],2);
t=V.t_s(1+k:end);a.R10=max(R(t<=.1));a.R2=max(R(t>.1 & t<=.5));
disp(a(:,{'hit100_N','R10','R2','maxInternal_N','slipPath_m','x_m','y_m','yaw_deg'}))
if nargout==0
 figure('Name','v1.13   挂索缓冲与纠偏');
 tiledlayout(2,2);nexttile;plot(V.t_s*1000,T);grid on;xlim([0 500]);ylabel('钩侧张力 N');xlabel('时间 ms');legend('左','右')
 nexttile;plot(t*1000,R);grid on;xlim([0 500]);ylabel('较大侧 10 ms 上升率 N/s');xlabel('时间 ms')
 nexttile;plot(V.t_s,V.y_m);grid on;ylabel('横向偏差 m');xlabel('时间 s')
 nexttile;plot(V.t_s,V.psi_deg);grid on;ylabel('偏航角 °');xlabel('时间 s')
end
end
