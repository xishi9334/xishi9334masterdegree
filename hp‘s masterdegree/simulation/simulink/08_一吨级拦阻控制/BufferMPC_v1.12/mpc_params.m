function P=mpc_params(offset,yaw,mass)
% 默认工况。bounds 为实际尺度 [累计带载滑移 m，单段张力 N，纵向行程 m]
if nargin<3,mass=20;end
if nargin<2,yaw=6;end
if nargin<1,offset=.375;if mass==1000,offset=1.5;end;end
P=swing_params('on',offset,yaw,mass);
P.mode=9;P.bounds=[.10 50 20].*[P.lam/.25 P.mu/.005 P.lam/.25];
P.seed=99;P.yawWeight=.008;P.initialTrials=500;P.rollTrials=14;P.interval=.080;
end
