function y = arrest_reference_manager(u,P)
%ARREST_REFERENCE_MANAGER Distance-based speed and braking-force reference.
% u = [xCG vx].  A constant-deceleration speed envelope is used.
xTravel = max(u(1)-P.initialCGX_m,0);
vx = max(u(2),0);
remainingRatio = max(1-xTravel/P.targetStopDistance_m,0);
vRef = P.initialSpeed_mps*sqrt(remainingRatio);

rollingForce = P.rollingResistanceCoeff*P.mass_kg*P.gravity_mps2;
feedforwardForce = P.mass_kg*P.nominalDeceleration_mps2-rollingForce;
feedbackForce = P.speedFeedbackGain_Nspm*(vx-vRef);
forceRef = min(max(feedforwardForce+feedbackForce,0), ...
    P.longitudinalForceMax_N);
if vx <= P.stopSpeedThreshold_mps
    forceRef = 0;
end
y = [vRef forceRef xTravel];
end
