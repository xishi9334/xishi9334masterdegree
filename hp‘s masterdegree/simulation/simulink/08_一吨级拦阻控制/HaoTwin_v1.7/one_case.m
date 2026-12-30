function [M,Z]=one_case(offset_m,yaw_deg,mode)
% 例如 [M,Z]=one_case(1.5,6,5);  正向为左。0 恒转矩、2 张力、3 原纠偏、4 GA、5 NMPC、6 软启动 NMPC。
here=fileparts(mfilename('fullpath')); original=pwd; cleanup=onCleanup(@()cd(original));cd(here);
P=planar_params;
if nargin>=1,P.e=offset_m;end
if nargin>=2,P.psi=deg2rad(yaw_deg);end
if nargin>=3,P.mode=mode;end
assert(ismember(P.mode,[0 2 3 4 5 6]) && abs(P.e-P.h*sin(P.psi))<P.b,'Check mode and hook location');
m='HaoPlanar_1t_v1_7';
if ~isfile([m '.slx']),build_planar(P);end
in=Simulink.SimulationInput(m);in=in.setVariable('P',P,'Workspace',m);
out=sim(in);[M,Z]=planar_measure(out,P);
disp(M)
end
