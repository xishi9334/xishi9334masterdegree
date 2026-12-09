function [data,metrics] = simulate_pi_pid_20kg(P,controller)
%SIMULATE_PI_PID_20KG Run one controller without changing either SLX file.
arguments
    P (1,1) struct
    controller (1,1) string {mustBeMember(controller,["PI","PID"])}
end
folder = fileparts(mfilename('fullpath'));
if controller == "PI"
    model = "EM_Arresting_PI_20kg";
else
    model = "EM_Arresting_PID_20kg";
end
if bdIsLoaded(model)
    assert(strcmpi(get_param(model,'FileName'),fullfile(folder,model+'.slx')), ...
        'A same-named model is already open from another directory.');
end
addpath(folder,'-begin');
in = Simulink.SimulationInput(model);
in = in.setVariable('P',P);
in = in.setModelParameter('StopTime',num2str(P.stopTime,16), ...
    'MaxStep',num2str(P.maxStep,16),'RelTol','1e-6','AbsTol','1e-8');
out = sim(in);
data.time_s = out.yout.get('aircraft_speed').Values.Time;
names = ["aircraft_position","aircraft_speed","reference_speed", ...
    "cable_tension","aircraft_accel","motor_torque", ...
    "drum_speed","reference_drum_speed","cable_extension", ...
    "cable_payout","feedforward_torque","feedback_torque"];
fields = ["position_m","speed_mps","referenceSpeed_mps", ...
    "tension_N","acceleration_mps2","torque_Nm", ...
    "drumSpeed_radps","referenceDrumSpeed_radps","extension_m", ...
    "payout_m","feedforwardTorque_Nm","feedbackTorque_Nm"];
for k=1:numel(names)
    data.(fields(k)) = out.yout.get(names(k)).Values.Data(:);
    assert(numel(data.(fields(k)))==numel(data.time_s),'Signal lengths differ.');
    assert(all(isfinite(data.(fields(k)))),'Non-finite signal: %s',fields(k));
end
stopIndex = find(data.speed_mps<=P.stopThreshold,1,'first');
metrics.Stopped = ~isempty(stopIndex);
if metrics.Stopped
    metrics.StopTime_s = data.time_s(stopIndex);
    metrics.StopDistance_m = data.position_m(stopIndex)-P.x0;
    metricStopIndex = stopIndex;
else
    metrics.StopTime_s = NaN;
    metrics.StopDistance_m = NaN;
    metricStopIndex = numel(data.time_s);
end
metrics.FinalSpeed_mps = data.speed_mps(end);
metrics.PeakTension_N = max(data.tension_N);
metrics.PeakDeceleration_mps2 = max(-data.acceleration_mps2(1:metricStopIndex));
metrics.PeakAbsTorque_Nm = max(abs(data.torque_Nm));
mask = data.time_s<=data.time_s(metricStopIndex);
duration = data.time_s(metricStopIndex)-data.time_s(1);
metrics.SpeedRMSE_mps = sqrt(trapz(data.time_s(mask), ...
    (data.speed_mps(mask)-data.referenceSpeed_mps(mask)).^2)/duration);
settled = data.time_s>=P.metricStart & data.time_s<=P.metricEnd;
metrics.SettledMeanTension_N = trapz(data.time_s(settled), ...
    data.tension_N(settled))/(data.time_s(find(settled,1,'last'))- ...
    data.time_s(find(settled,1,'first')));
metrics.SettledPeakMeanRatio = max(data.tension_N(settled))/metrics.SettledMeanTension_N;
metrics.BrakeSaturation_percent = 100*trapz(data.time_s(mask), ...
    double(data.torque_Nm(mask)<=P.torqueMin+1e-5))/duration;
metrics.PassiveTorqueOK = all(data.torque_Nm<=1e-8) && ...
    all(data.torque_Nm>=P.torqueMin-1e-8);
metrics.NonnegativeTensionOK = all(data.tension_N>=-1e-8);
metrics.MonotoneSpeedOK = all(diff(data.speed_mps)<=1e-7);
end
