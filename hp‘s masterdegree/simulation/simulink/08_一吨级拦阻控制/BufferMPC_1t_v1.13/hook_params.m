function B=hook_params(muHook,active,offset,yaw,mass)
if nargin<5,mass=1000;end
if nargin<4,yaw=6;end
if nargin<3,offset=1.5;end
if nargin<2,active=1;end
if nargin<1,muHook=.15;end
assert(mass==1000);
B=planar_params;
B.muHook=muHook;B.muHat=max(0,muHook);B.e=offset;B.psi=deg2rad(yaw);B.frac=active;

end
