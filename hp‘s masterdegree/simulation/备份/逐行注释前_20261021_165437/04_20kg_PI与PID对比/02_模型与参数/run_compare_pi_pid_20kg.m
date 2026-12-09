%% Compare PI and filtered PID for 20 kg, 20 m/s, nominal 10 s stopping.
% Run this script or start_arresting_demo(4,"run"). No SLX is rebuilt/saved.
stageFolder = fileparts(mfilename('fullpath'));
addpath(stageFolder,'-begin');
P = em_arresting_20kg_params();
[piData,piMetrics] = simulate_pi_pid_20kg(P,"PI");
[pidData,pidMetrics] = simulate_pi_pid_20kg(P,"PID");
checks=validate_pi_pid_20kg(P,piData,pidData,piMetrics,pidMetrics);

metricNames=["StopTime_s";"StopDistance_m";"PeakTension_N"; ...
    "PeakDeceleration_mps2";"SpeedRMSE_mps";"PeakAbsTorque_Nm"; ...
    "SettledPeakMeanRatio";"BrakeSaturation_percent"];
piValues=zeros(numel(metricNames),1); pidValues=piValues;
for k=1:numel(metricNames)
    piValues(k)=piMetrics.(metricNames(k));
    pidValues(k)=pidMetrics.(metricNames(k));
end
changePercent=100*(pidValues-piValues)./piValues;
comparisonTable=table(metricNames,piValues,pidValues,changePercent, ...
    VariableNames=["Metric","PI","PID","PID_vs_PI_percent"]);
disp(comparisonTable);
outputFolder=fullfile(stageFolder,'..','03_结果与分析');
if ~isfolder(outputFolder), mkdir(outputFolder); end
writetable(comparisonTable,fullfile(outputFolder,'pi_pid_20kg_metrics.csv'));
writetable(checks,fullfile(outputFolder,'validation_checks.csv'));

comparisonFigure=figure('Color','w','Position',[80 40 1120 960]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
nexttile; plot(piData.time_s,piData.referenceSpeed_mps,'k--','LineWidth',1.4);
hold on; plot(piData.time_s,piData.speed_mps,'b-','LineWidth',1.1);
plot(pidData.time_s,pidData.speed_mps,'r-','LineWidth',1.1);
grid on; xlim([0 P.stopTime]); ylabel('Speed (m/s)');
legend('Reference','PI','PID','Location','northeast');
title('20 kg UAV, 20 m/s: PI and PID on the same assumed plant');
nexttile; plot(piData.time_s,piData.tension_N,'b-','LineWidth',1.1);
hold on; plot(pidData.time_s,pidData.tension_N,'r-','LineWidth',1.1);
grid on; xlim([0 P.stopTime]); ylabel('One-side tension (N)');
title('Cable force: initial impact remains despite speed-loop control');
nexttile; plotMovingDeceleration(piData,piMetrics,'b'); hold on;
plotMovingDeceleration(pidData,pidMetrics,'r');
grid on; xlim([0 P.stopTime]); ylabel('Deceleration (m/s^2)');
title('Moving interval only; post-stop integrator clamp is not a contact model');
nexttile; plot(piData.time_s,piData.torque_Nm,'b-','LineWidth',1.1);
hold on; plot(pidData.time_s,pidData.torque_Nm,'r-','LineWidth',1.1);
yline(P.torqueMin,'k:'); grid on; xlim([0 P.stopTime]);
xlabel('Time (s)'); ylabel('Torque (N m)');
title('Ideal opposing torque, -3 to 0 N m per side; no current dynamics');
exportgraphics(comparisonFigure,fullfile(outputFolder,'pi_pid_20kg_comparison.png'), ...
    'Resolution',200);

detailFigure=figure('Color','w','Position',[110 50 1120 900]);
tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
nexttile; plot(piData.time_s,piData.tension_N,'b-'); hold on;
plot(pidData.time_s,pidData.tension_N,'r-'); grid on;
xlim([0 .6]); xlabel('Time (s)'); ylabel('One-side tension (N)');
title('Engagement zoom'); legend('PI','PID','Location','best');
nexttile; plot(piData.time_s,piData.speed_mps-piData.referenceSpeed_mps,'b-');
hold on; plot(pidData.time_s,pidData.speed_mps-pidData.referenceSpeed_mps,'r-');
grid on; xlim([0 P.stopTime]); ylabel('Speed error (m/s)'); title('Tracking error');
nexttile; plot(piData.time_s,piData.position_m,'b-'); hold on;
plot(pidData.time_s,pidData.position_m,'r-'); yline(P.xFinal,'k:');
grid on; xlim([0 P.stopTime]); ylabel('Position (m)'); title('Stopping distance');
nexttile; plot(piData.time_s,piData.referenceDrumSpeed_radps,'k--');
hold on; plot(piData.time_s,piData.drumSpeed_radps,'b-');
plot(pidData.time_s,pidData.drumSpeed_radps,'r-'); grid on;
xlim([0 P.stopTime]); ylabel('Drum speed (rad/s)'); title('Drum speed loop');
nexttile; plot(piData.time_s,piData.extension_m,'b-'); hold on;
plot(pidData.time_s,pidData.extension_m,'r-'); grid on;
xlim([0 P.stopTime]); xlabel('Time (s)'); ylabel('Extension (m)');
title('Effective geometric length minus payout');
nexttile; plot(piData.time_s,piData.tension_N,'b-'); hold on;
plot(pidData.time_s,pidData.tension_N,'r-'); grid on;
xlim([.5 9]); xlabel('Time (s)'); ylabel('One-side tension (N)');
title('Post-engagement force (0.5 to 9 s)');
exportgraphics(detailFigure,fullfile(outputFolder,'pi_pid_20kg_details.png'), ...
    'Resolution',200);

parameter=string(fieldnames(P));
value=arrayfun(@(k)string(P.(parameter(k))), (1:numel(parameter))');
parameterTable=table(parameter,value);
writetable(parameterTable,fullfile(outputFolder,'parameters_20kg.csv'));
save(fullfile(outputFolder,'pi_pid_20kg_results.mat'), ...
    'P','piData','pidData','piMetrics','pidMetrics','comparisonTable','checks');
fprintf('NUMERICAL_CHECKS_OK: %d/%d\n',sum(checks.Passed),height(checks));
fprintf('Actual stop: PI %.5f s / %.3f m; PID %.5f s / %.3f m\n', ...
    piMetrics.StopTime_s,piMetrics.StopDistance_m,pidMetrics.StopTime_s,pidMetrics.StopDistance_m);
fprintf('Results: %s\n',outputFolder);

function plotMovingDeceleration(data,metrics,color)
mask=data.time_s<=metrics.StopTime_s;
plot(data.time_s(mask),-data.acceleration_mps2(mask), ...
    'Color',color,'LineWidth',1.1);
end
