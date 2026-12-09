function y = arrest_geometry(u,P)
%ARREST_GEOMETRY Cable lengths, rates and force directions.
% u = [x y vx vy psi yawRate].  The hook is behind the CG.
x = u(1); lat = u(2); vx = u(3); vy = u(4);
psi = u(5); yawRate = u(6);

rx = -P.hookBehindCG_m*cos(psi);
ry = -P.hookBehindCG_m*sin(psi);
xHook = x + rx;
yHook = lat + ry;
vxHook = vx - yawRate*ry;
vyHook = vy + yawRate*rx;

[lL,lDotL,uLx,uLy] = branch(P.anchorX_m,P.leftAnchorY_m, ...
    xHook,yHook,vxHook,vyHook,P.geometryEpsilon_m);
[lR,lDotR,uRx,uRy] = branch(P.anchorX_m,P.rightAnchorY_m, ...
    xHook,yHook,vxHook,vyHook,P.geometryEpsilon_m);

y = [lL lR lDotL lDotR uLx uLy uRx uRy xHook yHook];
end

function [len,lenRate,ux,uy] = branch(ax,ay,xh,yh,vxh,vyh,epsLen)
% Unit vector points from hook toward the fixed fairlead.
dx = ax-xh;
dy = ay-yh;
len = max(hypot(dx,dy),epsLen);
ux = dx/len;
uy = dy/len;
% d|hook-anchor|/dt; anchors are stationary.
lenRate = ((xh-ax)*vxh + (yh-ay)*vyh)/len;
end
