%% Compare the original PI controller with the filtered PID controller
P = em_arresting_params();
modelPI = "EM_Arresting_Prelim";
modelPID = "EM_Arresting_PID";

inPI = Simulink.SimulationInput(modelPI);
inPI = inPI.setVariable("P", P);
inPI = inPI.setModelParameter( ...
    "StopTime", num2str(P.stopTime), ...
    "MaxStep", num2str(P.maxStep));
outPI = sim(inPI);

inPID = Simulink.SimulationInput(modelPID);
inPID = inPID.setVariable("P", P);
inPID = inPID.setModelParameter( ...
    "StopTime", num2str(P.stopTime), ...
    "MaxStep", num2str(P.maxStep));
outPID = sim(inPID);

piData = extractSignals(outPI);
pidData = extractSignals(outPID);
piMetrics = calculateMetrics(piData);
pidMetrics = calculateMetrics(pidData);

metricNames = [ ...
    "StopTime_s"; ...
    "StopDistance_m"; ...
    "PeakTension_N"; ...
    "PeakMeanRatio_0p15_2p70s"; ...
    "SpeedRMSE_mps"; ...
    "PeakDeceleration_g"; ...
    "PeakAbsTorque_Nm"];
piValues = [ ...
    piMetrics.StopTime_s; ...
    piMetrics.StopDistance_m; ...
    piMetrics.PeakTension_N; ...
    piMetrics.PeakMeanRatio_0p15_2p70s; ...
    piMetrics.SpeedRMSE_mps; ...
    piMetrics.PeakDeceleration_g; ...
    piMetrics.PeakAbsTorque_Nm];
pidValues = [ ...
    pidMetrics.StopTime_s; ...
    pidMetrics.StopDistance_m; ...
    pidMetrics.PeakTension_N; ...
    pidMetrics.PeakMeanRatio_0p15_2p70s; ...
    pidMetrics.SpeedRMSE_mps; ...
    pidMetrics.PeakDeceleration_g; ...
    pidMetrics.PeakAbsTorque_Nm];
changePercent = 100 * (pidValues - piValues) ./ piValues;
comparisonTable = table(metricNames, piValues, pidValues, changePercent, ...
    VariableNames=["Metric", "PI", "PID", "PID_vs_PI_percent"]);
disp(comparisonTable);

outputFolder = fullfile(fileparts(mfilename("fullpath")), "..","03_结果与分析");
if ~isfolder(outputFolder)
    mkdir(outputFolder);
end
writetable(comparisonTable, fullfile(outputFolder, "pi_pid_metrics.csv"));

comparisonFigure = figure("Color", "w", "Position", [100 80 1040 900]);
tiledlayout(4, 1, "TileSpacing", "compact", "Padding", "compact");

nexttile;
plot(piData.speed.Time, piData.referenceSpeed.Data, "k--", ...
    "LineWidth", 1.4);
hold on;
plot(piData.speed.Time, piData.speed.Data, "b-", "LineWidth", 1.2);
plot(pidData.speed.Time, pidData.speed.Data, "r-", "LineWidth", 1.2);
grid on;
xlim([0 P.stopTime]);
ylabel("Speed (m/s)");
legend("Reference", "PI", "PID", "Location", "southwest");
title("Aircraft speed");

nexttile;
plot(piData.tension.Time, piData.tension.Data / 1e5, ...
    "b-", "LineWidth", 1.1);
hold on;
plot(pidData.tension.Time, pidData.tension.Data / 1e5, ...
    "r-", "LineWidth", 1.1);
grid on;
xlim([0 P.stopTime]);
ylabel("Tension (10^5 N)");
legend("PI", "PID", "Location", "northeast");
title("One-side cable tension");

nexttile;
plot(piData.accel.Time, piData.accel.Data / 9.80665, ...
    "b-", "LineWidth", 1.1);
hold on;
plot(pidData.accel.Time, pidData.accel.Data / 9.80665, ...
    "r-", "LineWidth", 1.1);
grid on;
xlim([0 P.stopTime]);
ylabel("Acceleration (g)");
legend("PI", "PID", "Location", "southeast");
title("Aircraft longitudinal acceleration");

nexttile;
plot(piData.torque.Time, piData.torque.Data / 1e3, ...
    "b-", "LineWidth", 1.1);
hold on;
plot(pidData.torque.Time, pidData.torque.Data / 1e3, ...
    "r-", "LineWidth", 1.1);
grid on;
xlim([0 P.stopTime]);
xlabel("Time (s)");
ylabel("Torque (kN m)");
legend("PI", "PID", "Location", "best");
title("Motor/drum command torque");

exportgraphics(comparisonFigure, ...
    fullfile(outputFolder, "pi_pid_comparison.png"), "Resolution", 220);
save(fullfile(outputFolder, "pi_pid_comparison.mat"), ...
    "P", "piData", "pidData", "piMetrics", "pidMetrics", ...
    "comparisonTable");

fprintf("PI stop time: %.3f s; PID stop time: %.3f s\n", ...
    piMetrics.StopTime_s, pidMetrics.StopTime_s);
fprintf("Peak tension change: %.2f %%\n", ...
    changePercent(metricNames == "PeakTension_N"));
fprintf("Speed RMSE change: %.2f %%\n", ...
    changePercent(metricNames == "SpeedRMSE_mps"));
fprintf("Peak deceleration change: %.2f %%\n", ...
    changePercent(metricNames == "PeakDeceleration_g"));

function data = extractSignals(out)
data.position = out.yout.get("aircraft_position").Values;
data.speed = out.yout.get("aircraft_speed").Values;
data.referenceSpeed = out.yout.get("reference_speed").Values;
data.tension = out.yout.get("cable_tension").Values;
data.accel = out.yout.get("aircraft_accel").Values;
data.torque = out.yout.get("motor_torque").Values;
data.drumSpeed = out.yout.get("drum_speed").Values;
data.referenceDrumSpeed = out.yout.get("reference_drum_speed").Values;
end

function metrics = calculateMetrics(data)
stopIndex = find(data.speed.Data < 1, 1, "first");
if isempty(stopIndex)
    stopIndex = numel(data.speed.Time);
end
comparisonMask = data.tension.Time >= 0.15 & ...
    data.tension.Time <= 2.70;
peakTension = max(data.tension.Data);

metrics.StopTime_s = data.speed.Time(stopIndex);
metrics.StopDistance_m = data.position.Data(stopIndex);
metrics.PeakTension_N = peakTension;
metrics.PeakMeanRatio_0p15_2p70s = peakTension / ...
    mean(data.tension.Data(comparisonMask));
metrics.SpeedRMSE_mps = sqrt(mean( ...
    (data.speed.Data - data.referenceSpeed.Data).^2));
metrics.PeakDeceleration_g = -min(data.accel.Data) / 9.80665;
metrics.PeakAbsTorque_Nm = max(abs(data.torque.Data));
end
