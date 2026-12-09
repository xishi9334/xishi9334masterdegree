function y = arrest_force_resolution(u,P)
%ARREST_FORCE_RESOLUTION Resolve cable tensions at the hook into CG loads.
% u = [TL TR uLx uLy uRx uRy psi].
forceX = u(1)*u(3)+u(2)*u(5);
forceY = u(1)*u(4)+u(2)*u(6);
rx = -P.hookBehindCG_m*cos(u(7));
ry = -P.hookBehindCG_m*sin(u(7));
momentZ = rx*forceY-ry*forceX;
y = [forceX forceY momentZ hypot(forceX,forceY)];
end
