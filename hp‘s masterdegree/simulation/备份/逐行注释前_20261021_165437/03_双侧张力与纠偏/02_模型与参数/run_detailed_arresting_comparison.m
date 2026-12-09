%% Compare three control modes in the same detailed physical plant
modelName = "Detailed_Dual_Brake_Arresting";
rootFolder = fileparts(mfilename("fullpath"));
Pbase = detailed_arresting_params();
set(groot,"defaultAxesToolbarVisible","off");

if ~isfile(fullfile(rootFolder,modelName + ".slx"))
    run(fullfile(rootFolder,"build_detailed_dual_arresting_model.m"));
end

channelNames = ["travel_m","vx_mps","vRef_mps","ax_mps2","y_m", ...
    "vy_mps","psi_rad","yawRate_radps","tensionLeft_N","tensionRight_N", ...
    "tensionRefLeft_N","tensionRefRight_N","currentLeft_A","currentRight_A", ...
    "omegaLeft_radps","omegaRight_radps","tempLeft_degC","tempRight_degC", ...
    "forceX_N","forceY_N","forceYRef_N","faultCode","engagementBlend", ...
    "allocationError_N","voltageLeft_V","voltageRight_V", ...
    "payoutLeft_m","payoutRight_m"];
modeValues = [0 1 2];
modeLabels = ["恒流基线","纵向张力闭环","纵向张力闭环 + 差动纠偏"];
colors = [0.45 0.45 0.45; 0.00 0.45 0.74; 0.85 0.33 0.10];

results = repmat(struct(),numel(modeValues),1);
metrics = repmat(struct(),numel(modeValues),1);
for k = 1:numel(modeValues)
    P = Pbase;
    P.controlMode = modeValues(k);
    in = Simulink.SimulationInput(modelName);
    in = in.setVariable("P",P);
    in = in.setModelParameter("StopTime",num2str(P.simulationStopTime_s), ...
        "MaxStep",num2str(P.maxStep_s));
    out = sim(in);

    results(k).mode = modeValues(k);
    results(k).label = modeLabels(k);
    results(k).time_s = out.sim_data.time;
    values = out.sim_data.signals.values;
    for j = 1:numel(channelNames)
        results(k).(channelNames(j)) = values(:,j);
    end

    stopIndex = find(results(k).vx_mps <= P.stopDetectionSpeed_mps,1,"first");
    if isempty(stopIndex)
        stopIndex = numel(results(k).time_s);
        metrics(k).stoppedWithinSimulation = false;
    else
        metrics(k).stoppedWithinSimulation = true;
    end
    metrics(k).mode = modeValues(k);
    metrics(k).label = modeLabels(k);
    metrics(k).stopTime_s = results(k).time_s(stopIndex);
    metrics(k).stopDistance_m = results(k).travel_m(stopIndex);
    metrics(k).peakDeceleration_mps2 = -min(results(k).ax_mps2);
    metrics(k).peakDeceleration_g = metrics(k).peakDeceleration_mps2/P.gravity_mps2;
    metrics(k).peakTension_N = max([results(k).tensionLeft_N;results(k).tensionRight_N]);
    metrics(k).peakCurrent_A = max([results(k).currentLeft_A;results(k).currentRight_A]);
    metrics(k).maxAbsLateralPosition_m = max(abs(results(k).y_m));
    metrics(k).finalLateralPosition_m = results(k).y_m(stopIndex);
    metrics(k).maxAbsYaw_deg = max(abs(rad2deg(results(k).psi_rad)));
    metrics(k).finalYaw_deg = rad2deg(results(k).psi_rad(stopIndex));
    metrics(k).peakBrakeTemperature_degC = max([results(k).tempLeft_degC;results(k).tempRight_degC]);
    metrics(k).maxAllocationError_N = max(results(k).allocationError_N);
end

% Keep generated data one level below this learning folder.
outputFolder = fullfile(rootFolder,"..","03_结果与分析");
if ~isfolder(outputFolder), mkdir(outputFolder); end

comparisonFigure = figure("Color","w","Position",[60 40 1250 880]);
tiledlayout(3,2,"TileSpacing","compact","Padding","compact");
plotComparison(results,"vx_mps","Speed (m/s)","Longitudinal speed",colors);
hold on; plot(results(3).time_s,results(3).vRef_mps,"k--","LineWidth",1.0);
plotComparison(results,"travel_m","Travel (m)","Arresting distance",colors);
plotComparison(results,"y_m","Lateral position (m)","Lateral correction",colors);
plotComparison(results,"psi_rad","Yaw angle (rad)","Yaw response",colors);
nexttile;
plot(results(3).time_s,results(3).tensionLeft_N,"b-","LineWidth",1.3); hold on;
plot(results(3).time_s,results(3).tensionRight_N,"r-","LineWidth",1.3);
plot(results(3).time_s,results(3).tensionRefLeft_N,"b--","LineWidth",0.9);
plot(results(3).time_s,results(3).tensionRefRight_N,"r--","LineWidth",0.9);
grid on; xlabel("Time (s)"); ylabel("Tension (N)"); title("Mode 2 tension tracking");
legend("T_L","T_R","T_{L,ref}","T_{R,ref}","Location","best");
nexttile;
plot(results(3).time_s,results(3).currentLeft_A,"b-","LineWidth",1.3); hold on;
plot(results(3).time_s,results(3).currentRight_A,"r-","LineWidth",1.3);
grid on; xlabel("Time (s)"); ylabel("Current (A)"); title("Mode 2 brake currents");
legend("Left","Right","Location","best");
exportgraphics(comparisonFigure,fullfile(outputFolder,"three_mode_comparison.png"),"Resolution",220);

detailFigure = figure("Color","w","Position",[100 70 1250 780]);
tiledlayout(2,2,"TileSpacing","compact","Padding","compact");
nexttile;
stopPlotIndex = find(results(3).vx_mps <= Pbase.stopDetectionSpeed_mps,1,"first");
if isempty(stopPlotIndex), stopPlotIndex = numel(results(3).time_s); end
plot(results(3).travel_m(1:stopPlotIndex),results(3).y_m(1:stopPlotIndex), ...
    "LineWidth",1.5); grid on;
xlabel("Longitudinal travel (m)"); ylabel("Lateral position (m)"); title("Ground-plane correction path");
nexttile;
plot(results(3).time_s,results(3).forceYRef_N,"k--","LineWidth",1.1); hold on;
plot(results(3).time_s,results(3).forceY_N,"m-","LineWidth",1.4); grid on;
xlabel("Time (s)"); ylabel("Lateral force (N)"); title("Requested and achieved lateral force");
legend("Reference","Actual","Location","best");
nexttile;
plot(results(3).time_s,results(3).omegaLeft_radps*60/(2*pi),"b-","LineWidth",1.3); hold on;
plot(results(3).time_s,results(3).omegaRight_radps*60/(2*pi),"r-","LineWidth",1.3); grid on;
xlabel("Time (s)"); ylabel("Drum speed (r/min)"); title("Drum speeds"); legend("Left","Right");
nexttile;
plot(results(3).time_s,results(3).tempLeft_degC,"b-","LineWidth",1.3); hold on;
plot(results(3).time_s,results(3).tempRight_degC,"r-","LineWidth",1.3); grid on;
xlabel("Time (s)"); ylabel("Estimated temperature (degC)"); title("Placeholder thermal model"); legend("Left","Right");
exportgraphics(detailFigure,fullfile(outputFolder,"active_correction_detail.png"),"Resolution",220);

save(fullfile(outputFolder,"detailed_comparison_results.mat"), ...
    "Pbase","channelNames","results","metrics");

fprintf("\nDetailed dual-brake arresting comparison\n");
fprintf("Mode | stop time(s) | distance(m) | peak T(N) | peak I(A) | final y(m) | final yaw(deg)\n");
for k=1:numel(metrics)
    fprintf(" %d   | %10.3f | %11.3f | %9.3f | %9.3f | %10.3f | %14.3f\n", ...
        metrics(k).mode,metrics(k).stopTime_s,metrics(k).stopDistance_m, ...
        metrics(k).peakTension_N,metrics(k).peakCurrent_A, ...
        metrics(k).finalLateralPosition_m,metrics(k).finalYaw_deg);
end

function plotComparison(results,fieldName,yLabelText,titleText,colors)
nexttile; hold on;
for idx=1:numel(results)
    plot(results(idx).time_s,results(idx).(fieldName), ...
        "Color",colors(idx,:),"LineWidth",1.4);
end
grid on; xlabel("Time (s)"); ylabel(yLabelText); title(titleText);
lg = legend(string({results.label}),"Location","best");
lg.AutoUpdate = "off";
end
