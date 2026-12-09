function y = arrest_safety_limiter(u,P)
%ARREST_SAFETY_LIMITER Software protection layer for MIL simulation.
% u=[iL iR TL TR omegaL omegaR tempL tempR].
iL = min(max(u(1),0),P.currentCommandMax_A);
iR = min(max(u(2),0),P.currentCommandMax_A);
fault = 0;
if max(u(3),u(4)) > P.tensionTrip_N
    fault = bitor(fault,1);
end
if max(u(5),u(6)) > P.overspeedTrip_radps
    fault = bitor(fault,2);
end
if max(u(7),u(8)) > P.brakeTripTemperature_degC
    fault = bitor(fault,4);
end
if fault ~= 0
    % Symmetric bounded braking is a simulation fallback.  The physical
    % fail-safe policy requires a separate hazard analysis.
    iL = min(iL,P.safeFallbackCurrent_A);
    iR = min(iR,P.safeFallbackCurrent_A);
end
y = [iL iR double(fault)];
end
