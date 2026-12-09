function P = em_arresting_20kg_params()
%EM_ARRESTING_20KG_PARAMS 20 kg adaptation of the paper-style PI/PID plant.
% All small-rig values below are explicit DESIGN ASSUMPTIONS, not values
% reported in the paper or calibrated data from the user's hardware.
% This is a symmetric 1-D speed-loop study, not the stage-03 tension loop.

%% UAV and longitudinal stopping reference
P.Ma = 20;                         % kg
P.V0 = 20;                         % m/s
P.targetStopTime = 10;              % s: reference, not a forced simulation end
P.xFinal = P.V0*P.targetStopTime/2; % m: 100 m for constant reference deceleration
P.x0 = 0;                          % m: transverse cable engagement line
P.Lo = 5;                          % m: one-side fairlead half-span
P.gravity = 9.80665;                % m/s^2
P.rollingCoefficient = 0.012;       % placeholder: replace by coast-down test
P.FH = -P.rollingCoefficient*P.Ma*P.gravity;
% The inherited force-balance block applies this constant rolling force.
% Velocity is lower-clamped at zero; post-stop acceleration output is not a
% static contact-force model. Stop metrics use only the moving interval.

%% Effective cable and drum (same nominal scale as stage 03)
P.rDrum = 0.10;                    % m, assumed fixed winding radius
P.JDrum = 0.003;                   % kg*m^2, placeholder reflected inertia
P.BDrum = 0.002;                   % N*m*s/rad, placeholder viscous loss
P.tensionPreload = 2;              % N per side, assumed engagement preload
P.cableStiffness = 800;            % N/m, effective rope + series compliance
P.cableDamping = 5;                % N*s/m, effective damping
P.waveFrequencyHz = 40;            % Hz, assumed effective force-mode frequency
P.waveDamping = 0.70;              % assumed well-damped surrogate, NOT measured
% Sensitivity checks found that the inherited 13 Hz surrogate interacted
% strongly with this much smaller drum. This 40 Hz choice is an algorithm-
% study assumption, not identification of a real bending-wave frequency.

%% Speed PI and measurement-derivative PID
P.Kp = 0.100;                      % N*m/(rad/s)
P.Ki = 0.100;                      % N*m/rad
P.pidKp = 0.100;                   % N*m/(rad/s)
P.pidKi = 0.100;                   % N*m/rad
P.pidKd = 0.00100;                 % N*m*s/(rad/s)
P.pidDerivativeFilter = 40;        % rad/s
P.integratorLimit = 20;            % rad, inherited state-clamp anti-windup

%% Passive ideal torque bound, not an identified current-controlled brake
P.torqueMin = -3;                  % N*m per side: negative opposes payout
P.torqueMax = 0;                   % N*m: prohibit positive payout assistance
P.xRegularization = 0.75;          % m: avoid singular 1/x feedforward at x=0
P.releaseDistance = 5;             % m, retained interface; gate minimum = 1
P.releaseMinimum = 1;              % no distance-based braking reduction
P.stopReleaseSpeed = 0.05;         % m/s: taper torque only near zero speed

%% Simulation and metric conventions
P.stopTime = 12;                   % s: leave time to observe actual stopping
P.maxStep = 1e-3;                  % s: resolve the cable surrogate
P.stopThreshold = 0.10;            % m/s, used for both controllers
P.metricStart = 0.50;              % s, exclude engagement for settled ripple
P.metricEnd = 9.0;                 % s
P.referenceAccel = -(P.V0^2)/(2*P.xFinal);
P.waveOmega = 2*pi*P.waveFrequencyHz;
end
