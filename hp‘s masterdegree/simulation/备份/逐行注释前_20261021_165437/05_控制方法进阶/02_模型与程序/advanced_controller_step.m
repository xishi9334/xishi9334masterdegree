function [out,z]=advanced_controller_step(t,u,z,P,C)
% Input: [TL TR x y vx vy psi r omegaL omegaR tempL tempR].
% State: [I_L I_R refL refR intY mpcRefL mpcRefR flag ms slack viol tick ...].
% Output: [iL iR refL refR vref Fy engage allocErr qpFlag qpMs slack qpViol kpL kpR intY method].
dt=C.Ts; method=C.method;
g=arrest_geometry([u(3:8)],P);
r=arrest_reference_manager([u(3) u(5)],P);
state=[u(4);u(6);u(7);u(8)];
fy=-P.lateralPositionGain_Npm*state(1)-P.lateralVelocityGain_Nspm*state(2) ...
   +P.yawAngleGain_NpRad*state(3)+P.yawRateGain_NspRad*state(4);
integralNew=z(5);
if method==3 || method==4
    force=max(min(r(2),C.forceGrid_N(end)),C.forceGrid_N(1));
    if method==3
        K=interp1(C.forceGrid_N,C.Klqr,force,'linear');
        fy=-K*state;
    else
        K=interp1(C.forceGrid_N,C.Klqi,force,'linear');
        % lqi uses integral(reference-output), hence the negative y update.
        integralNew=min(max(z(5)+dt*(-state(1)-C.lateralIntegralLeak_pS*z(5)), ...
            -C.lateralIntegralMax_ms),C.lateralIntegralMax_ms);
        fy=-K*[state;integralNew];
    end
end
fyUnsat=fy; fy=min(max(fy,-P.lateralForceMax_N),P.lateralForceMax_N);
a=arrest_tension_allocator([r(2) fy g(5:9) 2],P);
desired=a(1:2);
if method==4
    achievable=g(6)*a(1)+g(8)*a(2);
    % Freeze integral when a growing integral asks for unavailable force.
    if abs(fyUnsat-fy)>1e-6 || abs(achievable-fy)>0.5
        integralNew=z(5)*exp(-C.lateralIntegralLeak_pS*dt);
    end
end
if method==5
    stride=round(C.mpcTs/dt);
    if mod(round(z(12)),stride)==0
        [desired,diag]=advanced_mpc(t,u,z(3:4),P,C);
        z(6:11)=[desired(:);diag(:)];
    else
        desired=z(6:7)';
    end
    fy=g(6)*desired(1)+g(8)*desired(2);
end
if method>=1
    ref=z(3:4)'+min(max(desired-z(3:4)',-C.referenceRate_Nps*dt),C.referenceRate_Nps*dt);
else
    ref=desired;
end
ref=min(max(ref,P.tensionReferenceMin_N),P.tensionReferenceMax_N);
if u(5)<=P.stopSpeedThreshold_mps, ref=[0 0]; integralNew=0; end
kp=P.tensionKp_ApN*[1 1]; ki=P.tensionKi_ApNs*[1 1];
if method>=2 && C.scheduledInner
    speed=min(max(abs(u(9:10)),C.gainSpeedBreakpoints(1)),C.gainSpeedBreakpoints(end));
    angle=min(max(mean(abs(g([5 7]))),0),1);
    angleScale=interp1(C.gainAngleBreakpoints,C.angleScale,angle,'linear');
    kp=kp.*interp1(C.gainSpeedBreakpoints,C.kpScale,speed,'linear')*angleScale;
    ki=ki.*interp1(C.gainSpeedBreakpoints,C.kiScale,speed,'linear')*angleScale;
end
err=ref-u(1:2);
ff=ref*P.drumRadius_m/(P.brakeTorqueConstant_NmPerA*P.transmissionEfficiency);
raw=ff+kp.*err+z(1:2)';
cmd=min(max(raw,P.currentCommandMin_A),P.currentCommandMax_A);
z(1:2)=min(max(z(1:2)+dt*(ki.*err+P.tensionAntiWindupGain_pS*(cmd-raw))', ...
    P.tensionIntegratorMin_A),P.tensionIntegratorMax_A);
if u(5)<=P.stopSpeedThreshold_mps, cmd=[0 0]; z(1:2)=0; end
z(3:4)=ref(:); z(5)=integralNew; z(12)=z(12)+1;
out=[cmd ref r(1) fy a(3) norm(a(3)*[-r(2);fy]-[g(5) g(7);g(6) g(8)]*ref(:)) ...
    z(8:11)' kp integralNew method]';
assert(numel(out)==16 && all(isfinite(out)),'Invalid controller output');
end
