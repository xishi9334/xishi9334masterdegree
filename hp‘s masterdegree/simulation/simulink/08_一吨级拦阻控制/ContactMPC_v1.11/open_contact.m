function [m,P]=open_contact(offset,yaw,mass,seed)
% 在 MATLAB 中切换到本文件夹，执行 open_contact 或 open_contact(.375,6,20,295)
if nargin<1,offset=.375;end
if nargin<2,yaw=6;end
if nargin<3,mass=20;end
if nargin<4,seed=99;end
cd(fileparts(mfilename('fullpath')));
m='ContactNMPC_v1_11';
if ~isfile([m '.slx']),build_planar;end
if ~isfile('contact_mpc.mexw64'),mex('-R2018a','-O','contact_mpc.c');end
P=mpc_params(offset,yaw,mass);
settings=[99 .008 500 14;295 0 750 18;1133 .002 800 18;831 .04 500 12;1741 0 1400 22;5017 .001 1200 18];
r=settings(settings(:,1)==seed,:);assert(~isempty(r),'Unknown preset');
P.seed=seed;P.yawWeight=r(2);P.initialTrials=r(3);P.rollTrials=r(4);
open_system(m);assignin(get_param(m,'ModelWorkspace'),'P',P);
end
