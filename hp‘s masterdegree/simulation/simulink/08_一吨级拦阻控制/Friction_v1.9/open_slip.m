function P=open_slip(muHook,policy,offset,yaw,mass)
% open_slip(.2,'guard',.375,6,20) 或 open_slip(.2,'on',1.5,6,1000)
% policy 'off' 等转矩，'on' 原差动，'guard' 按包角限差动
if nargin<5,mass=20;end
if nargin<4,yaw=6;end
if nargin<3,offset=.375;if mass==1000,offset=1.5;end;end
if nargin<2,policy='on';end
if nargin<1,muHook=.2;end
assert(ismember(string(policy),["off","on","guard"]));
assert(muHook>=0 || ~strcmp(policy,'guard'));
P=hook_params(muHook,~strcmp(policy,'off'),offset,yaw,mass);
if strcmp(policy,'guard'),P.mode=8;end
m='HookSlip_v1_9';load_system(m);
assignin(get_param(m,'ModelWorkspace'),'P',P);open_system(m);
end
