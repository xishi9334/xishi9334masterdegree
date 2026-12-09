function P = em_arresting_params()
%EM_ARRESTING_PARAMS Parameters for the preliminary arresting model.
%
% Values explicitly reported by Zhang Xiaoxu et al. (2016):
%   aircraft mass Ma = 24000 kg, initial speed V0 = 80 m/s.
%
% All remaining values are preliminary identification parameters. They are
% kept here, rather than hidden inside the model, because the paper does not
% report the data needed for an exact numerical reproduction.

P.Ma = 24000;          % kg, reported in the paper
P.V0 = 80;             % m/s, reported in the paper

P.xFinal = 120;        % m, inferred from about 3 s stopping time
P.Lo = 15;             % m, one-side half span; preliminary benchmark value
P.x0 = 0;              % m, engagement starts at the runway centreline
P.FH = 0;              % N, thrust/aerodynamic resultant neglected in v1

P.rDrum = 0.75;        % m, effective fixed drum radius (to be identified)
P.JDrum = 1450;        % kg*m^2, curve-matched reflected inertia
P.BDrum = 180;         % N*m*s/rad, viscous loss (numerical/physical damping)

P.tensionPreload = 0.80e5; % N per side, estimated from Fig. 7 initial level
P.cableStiffness = 5.25e4; % N/m, fitted system-level effective stiffness
P.cableDamping = 3.0e3;    % N*s/m, fitted effective axial damping

% One-mode surrogate for the bending/kink-wave ripple. This is not a full
% lumped-mass cable; it is an explicitly labelled preliminary approximation.
P.waveFrequencyHz = 13.0;  % Hz, visually matched to Fig. 7 ripple spacing
P.waveDamping = 0.030;     % -, fitted modal damping ratio

P.Kp = 1.2e4;          % N*m/(rad/s), fitted speed feedback gain
P.Ki = 6.5e3;          % N*m/rad, fitted integral gain

% Retuned PID parameters used only by EM_Arresting_PID.slx. The derivative
% acts on measured drum speed and is first-order filtered to avoid a
% derivative kick from the changing reference trajectory.
P.pidKp = 1.4e4;       % N*m/(rad/s)
P.pidKi = 7.0e3;       % N*m/rad
P.pidKd = 25;          % N*m*s/rad
P.pidDerivativeFilter = 20; % rad/s

P.integratorLimit = 40;% rad, simple v1 anti-windup clamp
P.torqueMin = -6.5e5;  % N*m, braking torque limit
P.torqueMax = 1.5e5;   % N*m, payout-assist torque limit
P.xRegularization = 12;% m, regularizes the paper's 1/x feedforward term
P.releaseDistance = 8; % m, blends motor torque to zero near full stop
P.releaseMinimum = 0.95; % -, keeps enough braking during the final approach
P.stopReleaseSpeed = 12; % m/s, blends torque down during the final approach

P.stopTime = 3.2;      % s
P.maxStep = 1.0e-3;    % s, resolves the retained cable mode
P.referenceAccel = -(P.V0^2)/(2*P.xFinal);
P.waveOmega = 2*pi*P.waveFrequencyHz;
end
