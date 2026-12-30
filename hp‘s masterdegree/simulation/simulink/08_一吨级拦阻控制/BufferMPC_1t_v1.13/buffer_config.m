function P=buffer_config(name,e,psi,mass)
% 单位 m，度，kg。默认只换控制算法，物理参数与 v1.11 相同
if nargin<1,name='buffer';end
if nargin<2,e=1.5;end
if nargin<3,psi=6;end
if nargin<4,mass=1000;end
P=mpc_params(e,psi,mass);
switch name
 case 'buffer' % v1.12 首峰与上升率优先，保留差动
 case 'balanced'
   P.seed=295;P.yawWeight=.032;P.initialTrials=750;P.rollTrials=18;
 case 'unlocked'
   P.seed=-101;
 case 'gate'
   P.seed=-102;
 case 'mean'
   P.seed=-99;
 case 'old'
   P.seed=1000099;
 case 'oldpos'
   P.seed=1000295;P.yawWeight=0;P.initialTrials=750;P.rollTrials=18;
   if e==1 && psi==4,P.seed=1001741;P.initialTrials=1400;P.rollTrials=22;end
 case 'guard'
   P.mode=8;
 case 'free'
   P.mode=7;P.K=zeros(10,2);P.endTime=.10;
 otherwise,error('Unknown policy')
end
end
