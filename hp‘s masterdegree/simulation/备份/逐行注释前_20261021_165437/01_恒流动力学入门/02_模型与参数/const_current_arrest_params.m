function P = const_current_arrest_params()
%CONST_CURRENT_ARREST_PARAMS Parameters for the 20 kg constant-current model.
%
% The brake reference is the publicly available Magtrol AHB-3 data:
% rated torque 3 N*m, rated current 0.75 A, maximum speed 20000 rpm.
% The torque-current relation is intentionally linear in this first model.

P.mass_kg = 20;
P.initialSpeed_mps = 20;
P.targetStopTime_s = 10;
P.gravity_mps2 = 9.80665;

% Rolling resistance of pneumatic wheels on concrete/asphalt. A value near
% 0.012 is a commonly reported engineering estimate for a smooth hard road.
P.rollingResistanceCoeff = 0.012;
P.rollingForce_N = P.rollingResistanceCoeff * P.mass_kg * P.gravity_mps2;

% Preliminary ideal drum and brake data. The geometry and transmission are
% intentionally collapsed into a fixed effective drum radius in version 1.
P.drumRadius_m = 0.10;
P.transmissionRatio = 1.0;
P.transmissionEfficiency = 1.0;
P.numberOfBrakes = 2;

P.brakeModel = "Magtrol AHB-3 reference";
P.brakeRatedTorque_Nm = 3.0;
P.brakeRatedCurrent_A = 0.750;
P.brakeMaxSpeed_rpm = 20000;
P.brakeTorqueConstant_NmPerA = ...
    P.brakeRatedTorque_Nm / P.brakeRatedCurrent_A;

% Choose the constant current from the requested stopping time. The model
% uses two equal cable tensions and an ideal longitudinal force projection.
P.requiredTotalForce_N = ...
    P.mass_kg * P.initialSpeed_mps / P.targetStopTime_s;
P.requiredBrakeForce_N = max(0, ...
    P.requiredTotalForce_N - P.rollingForce_N);
P.tensionPerSide_N = P.requiredBrakeForce_N / P.numberOfBrakes;
P.torquePerBrake_Nm = ...
    P.tensionPerSide_N * P.drumRadius_m / ...
    (P.transmissionRatio * P.transmissionEfficiency);
P.constantCurrent_A = ...
    P.torquePerBrake_Nm / P.brakeTorqueConstant_NmPerA;

% This voltage is only a provisional mapping for a controller in which
% 0--5 V corresponds linearly to 0--rated current.
P.provisionalCommand_V = ...
    5 * P.constantCurrent_A / P.brakeRatedCurrent_A;

P.initialDrumSpeed_radps = P.initialSpeed_mps / P.drumRadius_m;
P.initialDrumSpeed_rpm = P.initialDrumSpeed_radps * 60 / (2*pi);
P.initialKineticEnergy_J = ...
    0.5 * P.mass_kg * P.initialSpeed_mps^2;

P.simulationStopTime_s = 12;
P.maxStep_s = 1e-3;
P.stopThreshold_mps = 0.01;
end
