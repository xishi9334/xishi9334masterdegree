function P=swing_params(policy,offset,yaw,mass)
% 20 kg 样机预估值；按等时间缩比映射到 1 t 参考模型。
if nargin<4,mass=20;end
if nargin<3,yaw=6;end
if nargin<2,offset=.375;if mass==1000,offset=1.5;end;end
if nargin<1,policy='guard';end
assert(ismember(string(policy),["off","on","guard"]));
P=hook_params(.15,~strcmp(policy,'off'),offset,yaw,mass);
if strcmp(policy,'guard'),P.mode=8;end
L=P.lam/.25;M=P.m/20;
P.muStatic=.18;P.muHook=.15;P.vS=.5*L;
P.arm=.18*L;P.Ihook=.004*M*L^2;P.Khook=10*M*L^2;P.Chook=.28*M*L^2;
P.swing=1;P.sections=4;P.rhoLine=.04*M/L;
P.step=.000125;P.kLaw=0; % 0 保持原等效刚度；1 同EA按两段初始长度修正
end
