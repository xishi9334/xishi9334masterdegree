function open_20kg(id)
% 例 open_20kg(4) 用表中第 4 行参数打开模型，运行后不自动保存。
if nargin==0,id=4;end
root=fileparts(mfilename('fullpath'));cd(root);
load('window.mat','B','S');
assert(isscalar(id)&&id==floor(id)&&id>=1&&id<=height(S)&&S.mass(id)==20,'Select a 20 kg row');
P=B;P.e=S.offset_m(id);P.psi=deg2rad(S.yaw0_deg(id));P.mode=S.mode(id);
P.on=S.on(id);P.off=S.off(id);P.frac=S.frac(id);P.tau=S.tau(id);P.J=B.J*S.Jfactor(id);
m='HaoPlanar_1t_v1_8';load_system(m);W=get_param(m,'ModelWorkspace');assignin(W,'P',P);
open_system(m);disp(S(id,:))
end
