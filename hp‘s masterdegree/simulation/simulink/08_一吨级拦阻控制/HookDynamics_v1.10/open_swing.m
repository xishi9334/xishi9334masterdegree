function P=open_swing(policy,offset,yaw,mass,kind)
% open_swing('guard',.375,6,20,'full')  或 open_swing('on',1.5,6,1000,'old')
if nargin<5,kind='full';end
if nargin<4,mass=20;end
if nargin<3,yaw=6;end
if nargin<2,offset=.375;if mass==1000,offset=1.5;end;end
if nargin<1,policy='guard';end
P=case_setup(swing_params(policy,offset,yaw,mass),kind,policy,offset,yaw);
m='HookCable_v1_10';load_system(m);
assignin(get_param(m,'ModelWorkspace'),'P',P);open_system(m);
end
