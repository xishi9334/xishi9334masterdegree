function [data,metrics]=simulate_advanced_control(P,C)
model='Arresting_Advanced_Control'; folder=fileparts(mfilename('fullpath')); addpath(folder);
expected=fullfile(folder,[model '.slx']);
if bdIsLoaded(model)
 assert(strcmpi(get_param(model,'FileName'),expected),'Close the same-named model opened elsewhere first.');
else
 open_system(expected);
end
in=Simulink.SimulationInput(model);
in=in.setVariable('P',P); in=in.setVariable('C',C);
in=in.setModelParameter('StopTime',num2str(P.simulationStopTime_s),'MaxStep',num2str(P.maxStep_s));
out=sim(in);
data.time=out.sim_data.time; data.values=out.sim_data.signals.values;
data.controllerTime=out.controller_data.time;
data.controller=out.controller_data.signals.values;
assert(all(round(data.controller(data.controllerTime>2*C.Ts,16))==C.method), ...
    'SimulationInput method override was not applied');
metrics=advanced_metrics(data,P,C);
end
