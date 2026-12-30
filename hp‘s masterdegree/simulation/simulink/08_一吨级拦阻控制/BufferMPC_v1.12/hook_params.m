function B=hook_params(muHook,active,offset,yaw,mass)
% 例 B=hook_params(.2,1,.375,6,20) 或 B=hook_params(.2,1,1.5,6,1000)
if nargin<5,mass=20;end
if nargin<4,yaw=6;end
if nargin<3,offset=.375; if mass==1000,offset=1.5;end;end
if nargin<2,active=1;end
if nargin<1,muHook=.2;end
assert((muHook>=0 || muHook==-1)&&ismember(mass,[20 1000])&&ismember(active,[0 1]));
P=planar_params;B=P;
if mass==20
 L=.25;M=.02;F=L*M;B.lam=L;B.mu=F;
 B.m=P.m*M;B.v0=P.v0*L;B.b=P.b*L;B.h=P.h*L;B.Iz=P.Iz*M*L^2;
 B.Cr=P.Cr*M*L^2;B.Cy=P.Cy*M;B.Fmax=P.Fmax*F;
 B.k=P.k*M;B.d=P.d*M;B.J=P.J*M;B.B=P.B*M;
 B.limit=P.limit*F;B.fixed=P.fixed*F;B.diffLimit=P.diffLimit*F;
end
B.muHook=muHook;B.muHat=max(0,muHook);B.e=offset;B.psi=deg2rad(yaw);B.frac=active;

end
