function [P,D,S] = hao1t_v1_3()
% 1 t 对称挂索运动学反算。无气动、推力、滚阻、滑移、弹性和反弹。
% 参数独立于旧模型。D 是参考时间序列，不是求解器输出或控制指令。
P.mass_kg=1000; P.v0_mps=40; P.g=9.81;
P.halfSpan_m=5; P.radius_m=0.10; P.speedRatio=1; % 制动轴角速度/卷筒角速度
P.eta=0.95; % 放索方向从卷筒至制动器的机械效率
P.dt_s=0.0005; P.end_s=3.52; P.runout_m=70.20;
P.tNodes=[0 .32 1 3 P.end_s]; % 1 s和3 s为假设的插值节点
P.aNodes=[0 13.17 0 0 10]; % 正值代表减速，停稳前末值约10
t=P.tNodes; h=diff(t); A=zeros(2,5);
A(1,1:4)=h/2; A(1,2:5)=A(1,2:5)+h/2;
A(2,1:4)=h.*(2*t(1:4)+t(2:5))/6;
A(2,2:5)=A(2,2:5)+h.*(t(1:4)+2*t(2:5))/6;
P.aNodes(3:4)=(A(:,3:4)\([P.v0_mps;P.runout_m]-A*P.aNodes'))';
assert(all(P.aNodes>=0) && max(P.aNodes)<=13.17001)
t_s=(0:P.dt_s:P.end_s)';
a=interp1(t,P.aNodes,t_s);
v=P.v0_mps-cumtrapz(t_s,a); x=cumtrapz(t_s,v);
assert(abs(v(end))<1e-7 && abs(x(end)-P.runout_m)<1e-5)
v(end)=0; b=P.halfSpan_m; r=P.radius_m; i=P.speedRatio;
L=hypot(x,b); c=x./L; u=c.*v; F=P.mass_kg*a;
T=F./(2*max(c,eps)); T(1)=P.mass_kg*b*P.aNodes(2)/(2*t(2)*P.v0_mps); % t→0+极限
M=T*r; rpm=u*60/(2*pi*r); W=T.*u; E=cumtrapz(t_s,W);
G=P.eta/i; % 仅准静态
% 旧卷筒惯量和黏性系数的敏感性检查，负值代表假设轨迹要求助推。
P.Jold=0.15; P.Bold=0.10; alpha=(b^2*v.^2./L.^3-c.*a)/r;
Mcheck=G*(M-P.Jold*alpha-P.Bold*u/r);
D=table(t_s,x,v,a,a/P.g,F,L-b,u,T,M,rpm,W/1000,E/1000,M*G,rpm*i,W*P.eta/1000,E*P.eta/1000,Mcheck,...
'VariableNames',{'time_s','x_m','v_mps','decel_mps2','decel_g','net_N','payout_m','line_mps','tension_N','drum_Nm','drum_rpm','drum_kW','drum_kJ','brake_Nm','brake_rpm','brake_kW','brake_kJ','oldJB_required_brake_Nm'});
assert(abs(2*E(end)-0.5*P.mass_kg*P.v0_mps^2)<1);
assert(max(abs(F.*v-2*W))<1e-6);
% 仅按加速度历程相同、阻力同比缩放投影，非1t装置的预测结果。
level=(1:5)';stop_s=[4.66;3.52;2.61;2.08;1.74];runout_m=[98.86;70.20;53.56;43.71;37.26];
peak_mps2=[9.90;13.17;17.63;22.07;26.49];
S=table(level,stop_s,runout_m,peak_mps2,peak_mps2/P.g,800./runout_m,400./stop_s,...
'VariableNames',{'Hao_table5_order','stop_s','runout_m','peak_mps2','peak_g','net_mean_kN_1t','mean_drum_kW_each_1t'});
root=fileparts(mfilename('fullpath'));
writetable(D,fullfile(root,'reference.csv'));writetable(S,fullfile(root,'cases.csv'));
save(fullfile(root,'reference.mat'),'P','D','S')
disp(P.aNodes);disp([max(T),max(M),max(rpm),max(W)/1000,E(end)/1000,min(Mcheck)])
end
