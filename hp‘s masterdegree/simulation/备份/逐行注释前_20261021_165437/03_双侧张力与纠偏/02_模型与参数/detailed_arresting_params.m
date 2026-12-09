function P = detailed_arresting_params()
%DETAILED_ARRESTING_PARAMS Central parameter file for the detailed model.
% Edit this file first when measured data become available.  Parameters
% marked PLACEHOLDER must be identified on the real test rig.

%% Simulation and coordinate convention
P.simulationStopTime_s = 12;
P.maxStep_s = 1e-3;
P.controllerSampleTime_s = 5e-3;
P.gravity_mps2 = 9.80665;
% x: forward along the runway; y: lateral left; psi: positive nose-left.

%% UAV planar rigid-body model
P.mass_kg = 20;
P.initialSpeed_mps = 20;
P.initialLateralPosition_m = 0.50;
P.initialLateralSpeed_mps = 0;
P.initialYaw_rad = deg2rad(3);
P.initialYawRate_radps = 0;
P.yawInertia_kgm2 = 1.8;             % PLACEHOLDER: CAD/pendulum test
P.hookBehindCG_m = 0.60;             % PLACEHOLDER: measure on aircraft
P.initialCGX_m = P.hookBehindCG_m*cos(P.initialYaw_rad);
P.rollingResistanceCoeff = 0.012;     % PLACEHOLDER: coast-down test
P.longitudinalViscous_Nspm = 0.02;
P.lateralDamping_Nspm = 0.8;          % PLACEHOLDER: tire lateral effects
P.yawDamping_NmspRad = 0.25;          % PLACEHOLDER

%% Arresting geometry
P.anchorX_m = 0;
P.anchorHalfSpan_m = 5.0;             % 10 m between left/right fairleads
P.leftAnchorY_m = P.anchorHalfSpan_m;
P.rightAnchorY_m = -P.anchorHalfSpan_m;
P.geometryEpsilon_m = 1e-4;
hookX0 = P.initialCGX_m - P.hookBehindCG_m*cos(P.initialYaw_rad);
hookY0 = P.initialLateralPosition_m - ...
    P.hookBehindCG_m*sin(P.initialYaw_rad);
P.cableRestLeft_m = hypot(hookX0-P.anchorX_m, ...
    hookY0-P.leftAnchorY_m);
P.cableRestRight_m = hypot(hookX0-P.anchorX_m, ...
    hookY0-P.rightAnchorY_m);

%% Cable and drum dynamics
P.cableStiffness_Npm = 800;           % PLACEHOLDER: rope + series buffer test
P.cableDamping_Nspm = 5;              % PLACEHOLDER: transient fit
P.cableTensionNumericalMax_N = 200;   % numerical protection, not rating
P.drumRadius_m = 0.10;                % PLACEHOLDER: measured effective radius
P.drumInertia_kgm2 = 0.003;           % PLACEHOLDER: spin-down/CAD
P.drumViscous_NmspRad = 0.002;        % PLACEHOLDER
P.transmissionEfficiency = 0.95;      % PLACEHOLDER

%% AHB-3M hysteresis brake and CS-500-05P interface
% Public same-family manual: rated 3 N*m at 0.4 A, 60 ohm, 12000 rpm.
P.brakeRatedTorque_Nm = 3.0;
P.brakeRatedCurrent_A = 0.400;
P.controllerRatedCurrent_A = 0.500;
P.brakeMaxSpeed_rpm = 12000;
P.brakeMaxSpeed_radps = P.brakeMaxSpeed_rpm*2*pi/60;
P.brakeTorqueConstant_NmPerA = ...
    P.brakeRatedTorque_Nm/P.brakeRatedCurrent_A;
P.currentBreakpoints_A = [0 0.05 0.10 0.20 0.30 0.40 0.50];
P.speedBreakpoints_radps = [0 100 250 500 800 P.brakeMaxSpeed_radps];
% Placeholder surface: speed-independent nominal hysteresis torque.
% Replace each row/column with measured torque data; no invented speed
% correction is applied here.
nominalTorque = min(P.currentBreakpoints_A*P.brakeTorqueConstant_NmPerA, ...
    P.brakeRatedTorque_Nm);
P.brakeTorqueTable_Nm = repmat(nominalTorque(:), ...
    1, numel(P.speedBreakpoints_radps));
P.currentActuatorTimeConstant_s = 0.030; % PLACEHOLDER: current step test
P.currentRiseRate_Aps = 3.0;             % PLACEHOLDER
P.currentFallRate_Aps = -4.0;            % Simulink falling slew is negative
P.commandVoltageMax_V = 5.0;

%% First-order brake thermal model (all PLACEHOLDER until thermal testing)
P.ambientTemperature_degC = 25;
P.brakeInitialTemperature_degC = 25;
P.brakeThermalCapacity_JpK = 850;
P.brakeThermalResistance_KpW = 0.20;
P.brakeDerateStart_degC = 70;
P.brakeTripTemperature_degC = 90;

%% Sensors and signal conditioning
P.tensionSensorTimeConstant_s = 0.006;  % about 26.5 Hz first-order corner
P.stateSensorTimeConstant_s = 0.010;
P.tensionSensorRange_N = 100;

%% Longitudinal reference manager
P.targetStopTime_s = 10;
P.targetStopDistance_m = 100;
P.nominalDeceleration_mps2 = ...
    P.initialSpeed_mps^2/(2*P.targetStopDistance_m);
P.speedFeedbackGain_Nspm = 5.0;
P.longitudinalForceMax_N = 75;
P.stopSpeedThreshold_mps = 0.05;

%% Differential correction controller
% Fy = -Ky*y - Kvy*vy + Kpsi*psi + Kr*r.
% Positive yaw terms account for a hook located behind the CG; re-tune
% after the hook geometry and yaw inertia have been measured.
P.lateralPositionGain_Npm = 8.0;
P.lateralVelocityGain_Nspm = 10.0;
P.yawAngleGain_NpRad = 4.0;
P.yawRateGain_NspRad = 3.0;
P.lateralForceMax_N = 12;

%% Geometry-based tension allocation
P.allocatorRegularization = 0.05;
P.allocatorEngageDistance_m = 0.75;
P.tensionReferenceMin_N = 0;
P.tensionReferenceMax_N = 30;

%% Independent left/right tension PI controllers
P.tensionKp_ApN = 0.0025;
P.tensionKi_ApNs = 0.012;
P.tensionAntiWindupGain_pS = 20;
P.tensionIntegratorMin_A = -0.20;
P.tensionIntegratorMax_A = 0.40;
P.currentCommandMin_A = 0;
P.currentCommandMax_A = P.brakeRatedCurrent_A;

%% Operating modes used by the comparison script
% 0 = symmetric constant current; 1 = common-mode tension control;
% 2 = common-mode + active differential correction.
P.controlMode = 2;
P.constantCurrent_A = 0.251;

%% Safety thresholds
P.tensionTrip_N = 55;
P.currentTrip_A = 0.42;
P.overspeedTrip_radps = P.brakeMaxSpeed_radps;
P.safeFallbackCurrent_A = 0.18;

%% Plot and metric settings
P.stopDetectionSpeed_mps = 0.10;
end
