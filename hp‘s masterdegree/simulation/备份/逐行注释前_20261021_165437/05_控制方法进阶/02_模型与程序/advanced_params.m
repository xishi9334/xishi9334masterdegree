function P=advanced_params()
% Same nominal physical parameters as stage03; edited in one place.
P=detailed_arresting_params();
P.controlMode=2;
P.externalLateralForce_N=0; % Test-only constant force at CG, not a cable force.
end
