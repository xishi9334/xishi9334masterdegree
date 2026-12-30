function P=buffer_config(v,M,T,D,e,psi)
% 单位依次为 m/s、每侧 N·m、单段 kN、m、m、度。保持机体、卷筒与钩索不变。
if nargin<1,v=50;end
if nargin<2,M=800;end
if nargin<3,T=10;end
if nargin<4,D=80;end
if nargin<5,e=1.5;end
if nargin<6,psi=6;end
P=mpc_params(e,psi,1000);
P.v0=v;P.limit=M;P.bounds=[.40 T*1000 D];
end
