%% Simulate and plot the 20 kg constant-current arresting model
modelName = "ConstCurrent_Arrest_20kg";
P = const_current_arrest_params();

in = Simulink.SimulationInput(modelName);
in = in.setVariable("P", P);
in = in.setModelParameter( ...
    "StopTime", num2str(P.simulationStopTime_s), ...
    "MaxStep", num2str(P.maxStep_s));
out = sim(in);

v = out.speed_mps;
x = out.position_m;
a = out.accel_mps2;
tensionLeft = out.tension_left_N;
tensionRight = out.tension_right_N;
brakeForce = out.brake_force_N;
currentLeft = out.current_left_A;
currentRight = out.current_right_A;
drumSpeed = out.drum_speed_radps;

stopIndex = find(v.Data <= P.stopThreshold_mps, 1, "first");
if isempty(stopIndex)
    stopIndex = numel(v.Time);
end

metrics.stopTime_s = v.Time(stopIndex);
metrics.stopDistance_m = x.Data(stopIndex);
metrics.peakDeceleration_mps2 = -min(a.Data);
metrics.peakDeceleration_g = metrics.peakDeceleration_mps2 / P.gravity_mps2;
metrics.tensionPerSide_N = max(tensionLeft.Data);
metrics.totalBrakeForce_N = max(brakeForce.Data);
metrics.constantCurrentPerSide_A = currentLeft.Data(1);
metrics.provisionalCommand_V = P.provisionalCommand_V;
metrics.initialDrumSpeed_rpm = drumSpeed.Data(1) * 60 / (2*pi);

active = v.Data > P.stopThreshold_mps;
brakePower_W = brakeForce.Data .* v.Data;
rollingPower_W = P.rollingForce_N .* v.Data;
metrics.brakeEnergy_J = trapz(v.Time(active), brakePower_W(active));
metrics.rollingEnergy_J = trapz(v.Time(active), rollingPower_W(active));
metrics.energyBalance_J = metrics.brakeEnergy_J + metrics.rollingEnergy_J;
metrics.initialKineticEnergy_J = P.initialKineticEnergy_J;

% Keep generated data one level below this learning folder.
outputFolder = fullfile(fileparts(mfilename("fullpath")), "..","03_结果与分析");
if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

mainFigure = figure("Color", "w", "Position", [80 80 1050 760]);
tiledlayout(2, 2, "TileSpacing", "compact", "Padding", "compact");

nexttile;
plot(v.Time, v.Data, "b-", "LineWidth", 1.6);
hold on;
xline(P.targetStopTime_s, "k--", "Target 10 s");
grid on;
xlabel("Time (s)");
ylabel("Speed (m/s)");
title("Aircraft speed");
xlim([0 P.simulationStopTime_s]);
ylim([0 21]);

nexttile;
plot(x.Time, x.Data, "Color", [0.85 0.33 0.10], "LineWidth", 1.6);
grid on;
xlabel("Time (s)");
ylabel("Distance (m)");
title("Arresting distance");
xlim([0 P.simulationStopTime_s]);

nexttile;
plot([0 P.simulationStopTime_s], ...
    [P.tensionPerSide_N P.tensionPerSide_N], "b-", "LineWidth", 1.5);
hold on;
plot([0 P.simulationStopTime_s], ...
    [P.tensionPerSide_N P.tensionPerSide_N], "r--", "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("Tension (N)");
title("Ideal cable tension per side");
legend("Left", "Right", "Location", "best");
xlim([0 P.simulationStopTime_s]);

nexttile;
yyaxis left;
plot([0 P.simulationStopTime_s], ...
    [P.constantCurrent_A P.constantCurrent_A], "b-", "LineWidth", 1.5);
hold on;
plot([0 P.simulationStopTime_s], ...
    [P.constantCurrent_A P.constantCurrent_A], "r--", "LineWidth", 1.5);
ylabel("Current (A)");
ylim([0 max(0.8, 1.2*P.constantCurrent_A)]);
yyaxis right;
plot(a.Time, a.Data/P.gravity_mps2, "k-", "LineWidth", 1.3);
ylabel("Acceleration (g)");
grid on;
xlabel("Time (s)");
title("Constant current and deceleration");
xlim([0 P.simulationStopTime_s]);

exportgraphics(mainFigure, fullfile(outputFolder, ...
    "constant_current_arrest_results.png"), "Resolution", 220);

energyFigure = figure("Color", "w", "Position", [130 130 900 500]);
kineticEnergy_J = 0.5 * P.mass_kg .* v.Data.^2;
plot(v.Time, kineticEnergy_J, "k-", "LineWidth", 1.7);
hold on;
plot(v.Time, cumtrapz(v.Time, brakePower_W), "b-", "LineWidth", 1.5);
plot(v.Time, cumtrapz(v.Time, rollingPower_W), "Color", ...
    [0.85 0.33 0.10], "LineWidth", 1.5);
grid on;
xlabel("Time (s)");
ylabel("Energy (J)");
title("Energy balance");
legend("Remaining kinetic energy", "Brake dissipation", ...
    "Rolling-resistance dissipation", "Location", "best");
xlim([0 P.simulationStopTime_s]);
exportgraphics(energyFigure, fullfile(outputFolder, ...
    "constant_current_energy_balance.png"), "Resolution", 220);

results.time_s = v.Time;
results.speed_mps = v.Data;
results.position_m = x.Data;
results.acceleration_mps2 = a.Data;
results.tensionLeft_N = tensionLeft.Data;
results.tensionRight_N = tensionRight.Data;
results.brakeForce_N = brakeForce.Data;
results.currentLeft_A = currentLeft.Data;
results.currentRight_A = currentRight.Data;
results.drumSpeed_radps = drumSpeed.Data;
save(fullfile(outputFolder, "constant_current_arrest_results.mat"), ...
    "P", "metrics", "results");

fprintf("Stop time (v <= %.3f m/s): %.4f s\n", ...
    P.stopThreshold_mps, metrics.stopTime_s);
fprintf("Stop distance: %.3f m\n", metrics.stopDistance_m);
fprintf("Constant current per brake: %.6f A\n", ...
    metrics.constantCurrentPerSide_A);
fprintf("Provisional 0-5 V command: %.3f V\n", ...
    metrics.provisionalCommand_V);
fprintf("Cable tension per side: %.3f N\n", metrics.tensionPerSide_N);
fprintf("Peak deceleration: %.4f m/s^2 (%.4f g)\n", ...
    metrics.peakDeceleration_mps2, metrics.peakDeceleration_g);
fprintf("Energy: initial %.2f J, brake %.2f J, rolling %.2f J, sum %.2f J\n", ...
    metrics.initialKineticEnergy_J, metrics.brakeEnergy_J, ...
    metrics.rollingEnergy_J, metrics.energyBalance_J);
