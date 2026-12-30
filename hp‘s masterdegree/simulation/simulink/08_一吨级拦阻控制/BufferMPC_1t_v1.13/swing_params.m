function P=swing_params(policy,offset,yaw,mass)
% 全尺寸假设值，尚无实测标定。
if nargin<4,mass=1000;end
if nargin<3,yaw=6;end
if nargin<2,offset=1.5;end
if nargin<1,policy='guard';end
assert(ismember(string(policy),["off","on","guard"]));
P=hook_params(.15,~strcmp(policy,'off'),offset,yaw,mass);
if strcmp(policy,'guard'),P.mode=8;end
P.muStatic=.18;P.muHook=.15;P.vS=2;
P.arm=.72;P.Ihook=3.2;P.Khook=8000;P.Chook=224;
P.swing=1;P.sections=4;P.rhoLine=.5;
P.step=.000125;P.kLaw=0; % 0 保持原等效刚度；1 同EA按两段初始长度修正
end
