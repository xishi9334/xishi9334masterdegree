%% Run the preliminary electromagnetic arresting model
modelName = "EM_Arresting_Prelim";
P = em_arresting_params();

in = Simulink.SimulationInput(modelName);
in = in.setVariable("P", P);
in = in.setModelParameter( ...
    "StopTime", num2str(P.stopTime), ...
    "MaxStep", num2str(P.maxStep));
out = sim(in);

x = out.yout.get("aircraft_position").Values;
v = out.yout.get("aircraft_speed").Values;
vRef = out.yout.get("reference_speed").Values;
tension = out.yout.get("cable_tension").Values;
accel = out.yout.get("aircraft_accel").Values;
torque = out.yout.get("motor_torque").Values;
omega = out.yout.get("drum_speed").Values;
omegaRef = out.yout.get("reference_drum_speed").Values;
extension = out.yout.get("cable_extension").Values;

stopIndex = find(v.Data < 1, 1, "first");
if isempty(stopIndex)
    stopIndex = numel(v.Time);
end
activeMask = v.Data > 5;
comparisonMask = tension.Time >= 0.15 & tension.Time <= 2.70;

metrics.stopTime_s = v.Time(stopIndex);
metrics.stopDistance_m = x.Data(stopIndex);
metrics.peakTension_N = max(tension.Data);
metrics.activeMeanTension_N = mean(tension.Data(activeMask));
metrics.activePeakToMean = metrics.peakTension_N / metrics.activeMeanTension_N;
metrics.comparisonMeanTension_N = mean(tension.Data(comparisonMask));
metrics.comparisonPeakToMean = metrics.peakTension_N / metrics.comparisonMeanTension_N;
metrics.speedRMSE_mps = sqrt(mean((v.Data - vRef.Data).^2));
metrics.peakDeceleration_g = -min(accel.Data) / 9.80665;

outputFolder = fullfile(fileparts(mfilename("fullpath")), "..","03_结果与分析");
if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

paperFigure = figure("Color", "w", "Position", [100 100 900 680]);
tiledlayout(2, 1, "TileSpacing", "compact", "Padding", "compact");
nexttile;
plot(v.Time, vRef.Data, "k--", "LineWidth", 1.5);
hold on;
plot(v.Time, v.Data, "b-", "LineWidth", 1.3);
grid on;
xlim([0 P.stopTime]);
ylim([0 85]);
ylabel("Speed (m/s)");
legend("Reference", "Simulation", "Location", "southwest");
title("Aircraft speed tracking");

nexttile;
plot(tension.Time, tension.Data / 1e5, "k-", "LineWidth", 1.1);
grid on;
xlim([0 P.stopTime]);
ylim([0 5]);
xlabel("Time (s)");
ylabel("Cable tension (10^5 N)");
title("One-side arresting-cable tension");
exportgraphics(paperFigure, fullfile(outputFolder, ...
    "paper_comparison_curves.png"), "Resolution", 220);

diagnosticFigure = figure("Color", "w", "Position", [140 140 980 760]);
tiledlayout(3, 1, "TileSpacing", "compact", "Padding", "compact");
nexttile;
plot(accel.Time, accel.Data / 9.80665, "LineWidth", 1.1);
grid on;
ylabel("Acceleration (g)");
title("Aircraft longitudinal acceleration");

nexttile;
plot(torque.Time, torque.Data / 1e3, "LineWidth", 1.1);
grid on;
ylabel("Torque (kN m)");
title("Motor/drum command torque");

nexttile;
plot(omega.Time, omegaRef.Data, "k--", "LineWidth", 1.3);
hold on;
plot(omega.Time, omega.Data, "b-", "LineWidth", 1.1);
grid on;
xlabel("Time (s)");
ylabel("Speed (rad/s)");
legend("Reference", "Simulation", "Location", "best");
title("Drum-speed tracking");
exportgraphics(diagnosticFigure, fullfile(outputFolder, ...
    "model_diagnostics.png"), "Resolution", 220);

results.time_s = v.Time;
results.position_m = x.Data;
results.speed_mps = v.Data;
results.referenceSpeed_mps = vRef.Data;
results.tension_N = tension.Data;
results.acceleration_mps2 = accel.Data;
results.torque_Nm = torque.Data;
results.drumSpeed_radps = omega.Data;
results.referenceDrumSpeed_radps = omegaRef.Data;
results.cableExtension_m = extension.Data;
save(fullfile(outputFolder, "em_arresting_results.mat"), ...
    "P", "metrics", "results");

fprintf("Stop time: %.3f s\n", metrics.stopTime_s);
fprintf("Stop distance: %.2f m\n", metrics.stopDistance_m);
fprintf("Peak one-side tension: %.3e N\n", metrics.peakTension_N);
fprintf("Peak/mean tension (V > 5 m/s): %.3f\n", metrics.activePeakToMean);
fprintf("Peak/mean tension (0.15-2.70 s): %.3f\n", ...
    metrics.comparisonPeakToMean);
fprintf("Speed RMSE: %.3f m/s\n", metrics.speedRMSE_mps);
fprintf("Peak deceleration: %.3f g\n", metrics.peakDeceleration_g);
