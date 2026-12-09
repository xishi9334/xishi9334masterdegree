function y = arrest_tension_allocator(u,P)
%ARREST_TENSION_ALLOCATOR Convert desired planar force to branch tensions.
% u = [FxBrakeMagnitude Fy uLx uLy uRx uRy xHook controlMode].
fxMag = max(u(1),0);
fy = u(2);
uL = [u(3);u(4)];
uR = [u(5);u(6)];
xHook = max(u(7),0);
mode = round(u(8));

if mode < 1
    y = [0 0 0 0];
    return
end
if mode == 1
    fy = 0;
end

% Avoid asking the transverse cable for longitudinal force before a useful
% pull-out angle has formed.
engage = min(max(xHook/P.allocatorEngageDistance_m,0),1);
desired = engage*[-fxMag;fy];
A = [uL uR];
lambda = P.allocatorRegularization;
t = A'/(A*A'+lambda^2*eye(2))*desired;
t = min(max(t,P.tensionReferenceMin_N),P.tensionReferenceMax_N);
achieved = A*t;
allocationError = norm(desired-achieved);
y = [t(1) t(2) engage allocationError];
end
