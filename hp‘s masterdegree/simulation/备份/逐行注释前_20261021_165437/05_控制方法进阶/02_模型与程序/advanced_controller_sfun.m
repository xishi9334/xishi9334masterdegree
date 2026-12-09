function advanced_controller_sfun(block)
% Level-2 discrete controller: explicit per-instance states, no persistents.
block.NumDialogPrms=2;
% During block insertion FunctionName is assigned before Parameters. Only
% that editor-only initialization can temporarily have no dialog values.
sample=0.005;
try
    P=block.DialogPrm(1).Data;
    if isstruct(P),sample=P.controllerSampleTime_s;end
catch
    % Actual compilation requires both dialog parameters and validates them.
end
block.NumInputPorts=1; block.NumOutputPorts=1;
block.SetPreCompInpPortInfoToDynamic; block.SetPreCompOutPortInfoToDynamic;
block.InputPort(1).Dimensions=12; block.InputPort(1).DirectFeedthrough=false;
block.OutputPort(1).Dimensions=16;
block.SampleTimes=[sample 0];
block.SimStateCompliance='DefaultSimState';
block.RegBlockMethod('PostPropagationSetup',@post);
block.RegBlockMethod('InitializeConditions',@init);
block.RegBlockMethod('Outputs',@outputs);
block.RegBlockMethod('Update',@update);
end
function post(b)
b.NumDworks=2;
b.Dwork(1).Name='ControllerMemory'; b.Dwork(1).Dimensions=12;
b.Dwork(2).Name='HeldOutputs'; b.Dwork(2).Dimensions=16;
for k=1:2, b.Dwork(k).DatatypeID=0; b.Dwork(k).Complexity='Real'; b.Dwork(k).UsedAsDiscState=true; end
end
function init(b)
b.Dwork(1).Data=zeros(12,1); b.Dwork(2).Data=zeros(16,1);
end
function outputs(b), b.OutputPort(1).Data=b.Dwork(2).Data; end
function update(b)
[out,z]=advanced_controller_step(b.CurrentTime,b.InputPort(1).Data(:)',b.Dwork(1).Data, ...
    b.DialogPrm(1).Data,b.DialogPrm(2).Data);
b.Dwork(1).Data=z; b.Dwork(2).Data=out;
end
