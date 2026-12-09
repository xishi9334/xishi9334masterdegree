%% Build a modular dual-brake UAV arresting model
% Every major physical or control step is isolated in a named subsystem.
% Run detailed_arresting_params.m to modify all tunable values.

modelName = "Detailed_Dual_Brake_Arresting";
rootFolder = fileparts(mfilename("fullpath"));
modelFile = fullfile(rootFolder,modelName + ".slx");
P = detailed_arresting_params();
assignin("base","P",P);

if bdIsLoaded(modelName)
    close_system(modelName,0);
end
if isfile(modelFile)
    delete(modelFile);
end

new_system(modelName);
open_system(modelName);
set_param(modelName, ...
    "Solver","ode23t", ...
    "SolverType","Variable-step", ...
    "StopTime","P.simulationStopTime_s", ...
    "MaxStep","P.maxStep_s", ...
    "SignalLogging","on", ...
    "ReturnWorkspaceOutputs","on", ...
    "InitFcn","if ~exist('P','var'), P=detailed_arresting_params(); end");

% Top-level functional components.
addSubsystem(modelName,"Step01_UAV_Planar_Dynamics",[1510 450 1720 690],"cyan");
addSubsystem(modelName,"Step02_Cable_Geometry",[70 500 270 740],"lightBlue");
addSubsystem(modelName,"Step03_Sensors",[310 520 490 760],"green");
addSubsystem(modelName,"Step04_Longitudinal_Reference",[540 70 750 190],"yellow");
addSubsystem(modelName,"Step05_Lateral_Guidance",[540 220 750 365],"yellow");
addSubsystem(modelName,"Step06_Tension_Allocator",[800 80 1020 330],"orange");
addSubsystem(modelName,"Step07_Left_Tension_PI",[1060 40 1245 150],"yellow");
addSubsystem(modelName,"Step08_Right_Tension_PI",[1060 190 1245 300],"yellow");
addSubsystem(modelName,"Step09_Mode_Selector",[1280 95 1440 245],"gray");
addSubsystem(modelName,"Step10_Safety_Limiter",[1280 285 1460 510],"red");
addSubsystem(modelName,"Step11_Left_Brake_Actuator",[1030 390 1240 575],"magenta");
addSubsystem(modelName,"Step12_Right_Brake_Actuator",[1030 625 1240 810],"magenta");
addSubsystem(modelName,"Step13_Left_Cable_Drum",[760 420 970 610],"lightBlue");
addSubsystem(modelName,"Step14_Right_Cable_Drum",[760 650 970 840],"lightBlue");
addSubsystem(modelName,"Step15_Force_Resolution",[1270 560 1460 790],"lightBlue");
addSubsystem(modelName,"Step16_Data_Logging",[1770 70 1970 730],"gray");

add_block("simulink/Sources/Constant",modelName + "/Control_Mode", ...
    "Value","P.controlMode","Position",[80 80 160 110]);

buildGeometry(modelName + "/Step02_Cable_Geometry");
buildSensors(modelName + "/Step03_Sensors");
buildReference(modelName + "/Step04_Longitudinal_Reference");
buildGuidance(modelName + "/Step05_Lateral_Guidance");
buildAllocator(modelName + "/Step06_Tension_Allocator");
buildTensionPI(modelName + "/Step07_Left_Tension_PI","Left");
buildTensionPI(modelName + "/Step08_Right_Tension_PI","Right");
buildModeSelector(modelName + "/Step09_Mode_Selector");
buildSafety(modelName + "/Step10_Safety_Limiter");
buildBrakeActuator(modelName + "/Step11_Left_Brake_Actuator","Left");
buildBrakeActuator(modelName + "/Step12_Right_Brake_Actuator","Right");
buildCableDrum(modelName + "/Step13_Left_Cable_Drum", ...
    "P.cableRestLeft_m","Left");
buildCableDrum(modelName + "/Step14_Right_Cable_Drum", ...
    "P.cableRestRight_m","Right");
buildForceResolution(modelName + "/Step15_Force_Resolution");
buildPlant(modelName + "/Step01_UAV_Planar_Dynamics");
buildLogging(modelName + "/Step16_Data_Logging");

% Short aliases improve readability below.
geo = "Step02_Cable_Geometry"; sens = "Step03_Sensors";
ref = "Step04_Longitudinal_Reference"; guide = "Step05_Lateral_Guidance";
alloc = "Step06_Tension_Allocator"; piL = "Step07_Left_Tension_PI";
piR = "Step08_Right_Tension_PI"; select = "Step09_Mode_Selector";
safe = "Step10_Safety_Limiter"; brakeL = "Step11_Left_Brake_Actuator";
brakeR = "Step12_Right_Brake_Actuator"; drumL = "Step13_Left_Cable_Drum";
drumR = "Step14_Right_Cable_Drum"; loads = "Step15_Force_Resolution";
plant = "Step01_UAV_Planar_Dynamics"; log = "Step16_Data_Logging";

% Plant states -> geometry and sensors.
for k = 1:6
    add_line(modelName,plant + "/" + k,geo + "/" + k,"autorouting","on");
end
add_line(modelName,drumL + "/1",sens + "/1","autorouting","on");
add_line(modelName,drumR + "/1",sens + "/2","autorouting","on");
for k = 1:6
    add_line(modelName,plant + "/" + k,sens + "/" + (k+2),"autorouting","on");
end

% Measured states -> high-level control.
add_line(modelName,sens + "/3",ref + "/1","autorouting","on");
add_line(modelName,sens + "/5",ref + "/2","autorouting","on");
add_line(modelName,sens + "/4",guide + "/1","autorouting","on");
add_line(modelName,sens + "/6",guide + "/2","autorouting","on");
add_line(modelName,sens + "/7",guide + "/3","autorouting","on");
add_line(modelName,sens + "/8",guide + "/4","autorouting","on");
add_line(modelName,"Control_Mode/1",guide + "/5","autorouting","on");

% Desired force -> geometry-aware tension allocation.
add_line(modelName,ref + "/2",alloc + "/1","autorouting","on");
add_line(modelName,guide + "/1",alloc + "/2","autorouting","on");
add_line(modelName,geo + "/5",alloc + "/3","autorouting","on");
add_line(modelName,geo + "/6",alloc + "/4","autorouting","on");
add_line(modelName,geo + "/7",alloc + "/5","autorouting","on");
add_line(modelName,geo + "/8",alloc + "/6","autorouting","on");
add_line(modelName,geo + "/9",alloc + "/7","autorouting","on");
add_line(modelName,"Control_Mode/1",alloc + "/8","autorouting","on");

% Independent left/right tension loops.
add_line(modelName,alloc + "/1",piL + "/1","autorouting","on");
add_line(modelName,sens + "/1",piL + "/2","autorouting","on");
add_line(modelName,alloc + "/2",piR + "/1","autorouting","on");
add_line(modelName,sens + "/2",piR + "/2","autorouting","on");
add_line(modelName,"Control_Mode/1",select + "/1","autorouting","on");
add_line(modelName,piL + "/1",select + "/2","autorouting","on");
add_line(modelName,piR + "/1",select + "/3","autorouting","on");

% Safety supervision and actuator commands.
add_line(modelName,select + "/1",safe + "/1","autorouting","on");
add_line(modelName,select + "/2",safe + "/2","autorouting","on");
add_line(modelName,drumL + "/1",safe + "/3","autorouting","on");
add_line(modelName,drumR + "/1",safe + "/4","autorouting","on");
add_line(modelName,drumL + "/2",safe + "/5","autorouting","on");
add_line(modelName,drumR + "/2",safe + "/6","autorouting","on");
add_line(modelName,brakeL + "/3",safe + "/7","autorouting","on");
add_line(modelName,brakeR + "/3",safe + "/8","autorouting","on");
add_line(modelName,safe + "/1",brakeL + "/1","autorouting","on");
add_line(modelName,drumL + "/2",brakeL + "/2","autorouting","on");
add_line(modelName,safe + "/2",brakeR + "/1","autorouting","on");
add_line(modelName,drumR + "/2",brakeR + "/2","autorouting","on");

% Nonlinear cable/drum mechanics.
add_line(modelName,geo + "/1",drumL + "/1","autorouting","on");
add_line(modelName,geo + "/3",drumL + "/2","autorouting","on");
add_line(modelName,brakeL + "/2",drumL + "/3","autorouting","on");
add_line(modelName,geo + "/2",drumR + "/1","autorouting","on");
add_line(modelName,geo + "/4",drumR + "/2","autorouting","on");
add_line(modelName,brakeR + "/2",drumR + "/3","autorouting","on");

% Cable branch forces -> rigid-body plant.
add_line(modelName,drumL + "/1",loads + "/1","autorouting","on");
add_line(modelName,drumR + "/1",loads + "/2","autorouting","on");
for k = 5:8
    add_line(modelName,geo + "/" + k,loads + "/" + (k-2),"autorouting","on");
end
add_line(modelName,plant + "/5",loads + "/7","autorouting","on");
add_line(modelName,loads + "/1",plant + "/1","autorouting","on");
add_line(modelName,loads + "/2",plant + "/2","autorouting","on");
add_line(modelName,loads + "/3",plant + "/3","autorouting","on");

% Data logging port order is documented inside Step16_Data_Logging.
logSources = [ ...
    ref+"/3", plant+"/3", ref+"/1", plant+"/7", ...
    plant+"/2", plant+"/4", plant+"/5", plant+"/6", ...
    drumL+"/1", drumR+"/1", alloc+"/1", alloc+"/2", ...
    brakeL+"/1", brakeR+"/1", drumL+"/2", drumR+"/2", ...
    brakeL+"/3", brakeR+"/3", loads+"/1", loads+"/2", ...
    guide+"/1", safe+"/3", alloc+"/3", alloc+"/4", ...
    brakeL+"/5", brakeR+"/5", drumL+"/3", drumR+"/3"];
for k = 1:numel(logSources)
    add_line(modelName,logSources(k),log + "/" + k,"autorouting","on");
end

note = sprintf([ ...
    'Detailed dual-brake arresting model\n' ...
    'Mode 0: constant current | Mode 1: longitudinal tension control | Mode 2: active differential correction\n' ...
    'Blue: physics  Yellow/orange: control  Magenta: electromagnetic brake  Red: safety\n' ...
    'Change parameters only in detailed_arresting_params.m before editing individual blocks.']);
ann = Simulink.Annotation(modelName,note);
ann.Position = [70 850 1040 940];

set_param(modelName,"SimulationCommand","update");
save_system(modelName,modelFile);
close_system(modelName,0);
fprintf("Built modular model: %s\n",modelFile);

%% Local builder functions
function addSubsystem(modelName,name,position,color)
path = modelName + "/" + name;
add_block("simulink/Ports & Subsystems/Subsystem",path, ...
    "Position",position,"BackgroundColor",color);
Simulink.SubSystem.deleteContents(path);
end

function addIn(scope,name,port,y)
add_block("simulink/Ports & Subsystems/In1",scope + "/" + name, ...
    "Port",num2str(port),"Position",[25 y 55 y+20]);
end

function addOut(scope,name,port,y)
add_block("simulink/Ports & Subsystems/Out1",scope + "/" + name, ...
    "Port",num2str(port),"Position",[655 y 685 y+20]);
end

function addNote(scope,textValue,position)
ann = Simulink.Annotation(scope,textValue);
ann.Position = position;
end

function addInterpreted(scope,name,expression,outDims,position)
add_block("simulink/User-Defined Functions/Interpreted MATLAB Function", ...
    scope + "/" + name,"MATLABFcn",expression, ...
    "OutputDimensions",outDims,"Position",position);
end

function buildGeometry(scope)
names = ["x_m","y_m","vx_mps","vy_mps","psi_rad","yawRate_radps"];
for k=1:6, addIn(scope,names(k),k,35+45*(k-1)); end
add_block("simulink/Signal Routing/Mux",scope + "/Pack_States", ...
    "Inputs","6","Position",[105 45 110 285]);
addInterpreted(scope,"Nonlinear_Hook_Geometry","arrest_geometry(u,P)", ...
    "10",[155 120 330 190]);
add_block("simulink/Signal Routing/Demux",scope + "/Unpack_Geometry", ...
    "Outputs","10","Position",[380 30 385 320]);
outs = ["lengthLeft_m","lengthRight_m","lengthRateLeft_mps", ...
    "lengthRateRight_mps","uLx","uLy","uRx","uRy","xHook_m","yHook_m"];
for k=1:10, addOut(scope,outs(k),k,20+32*(k-1)); end
for k=1:6, add_line(scope,names(k)+"/1","Pack_States/"+k); end
add_line(scope,"Pack_States/1","Nonlinear_Hook_Geometry/1");
add_line(scope,"Nonlinear_Hook_Geometry/1","Unpack_Geometry/1");
for k=1:10, add_line(scope,"Unpack_Geometry/"+k,outs(k)+"/1"); end
addNote(scope,"计算挂钩位置、左右索长、索长变化率和两条索的单位方向。非线性公式在 arrest_geometry.m。",[100 335 610 385]);
end

function buildSensors(scope)
names = ["tensionLeft_N","tensionRight_N","x_m","y_m", ...
    "vx_mps","vy_mps","psi_rad","yawRate_radps"];
for k=1:8, addIn(scope,names(k),k,30+42*(k-1)); end
for k=1:2
    add_block("simulink/Continuous/Transfer Fcn",scope + "/Tension_LPF_" + k, ...
        "Numerator","1","Denominator","[P.tensionSensorTimeConstant_s 1]", ...
        "Position",[170 20+70*k 315 50+70*k]);
end
for k=3:8
    add_block("simulink/Discrete/Zero-Order Hold",scope + "/Sample_State_" + k, ...
        "SampleTime","P.controllerSampleTime_s", ...
        "Position",[170 80+45*k 315 110+45*k]);
end
for k=1:8, addOut(scope,"measured_"+names(k),k,30+42*(k-1)); end
add_line(scope,names(1)+"/1","Tension_LPF_1/1");
add_line(scope,names(2)+"/1","Tension_LPF_2/1");
add_line(scope,"Tension_LPF_1/1","measured_"+names(1)+"/1");
add_line(scope,"Tension_LPF_2/1","measured_"+names(2)+"/1");
for k=3:8
    add_line(scope,names(k)+"/1","Sample_State_"+k+"/1");
    add_line(scope,"Sample_State_"+k+"/1","measured_"+names(k)+"/1");
end
addNote(scope,"张力先低通，位置/速度/姿态按控制周期采样。后续可在这里加入噪声、偏置、量化和延迟。",[95 405 620 455]);
end

function buildReference(scope)
addIn(scope,"xMeasured_m",1,70); addIn(scope,"vxMeasured_mps",2,130);
add_block("simulink/Signal Routing/Mux",scope + "/Pack", ...
    "Inputs","2","Position",[110 70 115 160]);
addInterpreted(scope,"Distance_Based_Profile", ...
    "arrest_reference_manager(u,P)","3",[175 90 365 140]);
add_block("simulink/Signal Routing/Demux",scope + "/Unpack", ...
    "Outputs","3","Position",[420 70 425 170]);
outs=["speedReference_mps","longitudinalForceReference_N","travel_m"];
for k=1:3, addOut(scope,outs(k),k,65+55*(k-1)); end
add_line(scope,"xMeasured_m/1","Pack/1"); add_line(scope,"vxMeasured_mps/1","Pack/2");
add_line(scope,"Pack/1","Distance_Based_Profile/1");
add_line(scope,"Distance_Based_Profile/1","Unpack/1");
for k=1:3, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end
addNote(scope,"按目标停车距离生成恒减速度速度包线，并用速度误差修正纵向制动力。",[120 215 600 255]);
end

function buildGuidance(scope)
names=["y_m","vy_mps","psi_rad","yawRate_radps","controlMode"];
for k=1:5, addIn(scope,names(k),k,35+55*(k-1)); end
gains=["-P.lateralPositionGain_Npm","-P.lateralVelocityGain_Nspm", ...
    "P.yawAngleGain_NpRad","P.yawRateGain_NspRad"];
gNames=["K_y","K_vy","K_psi","K_r"];
for k=1:4
    add_block("simulink/Math Operations/Gain",scope+"/"+gNames(k), ...
        "Gain",gains(k),"Position",[120 25+60*k 245 55+60*k]);
    add_line(scope,names(k)+"/1",gNames(k)+"/1");
end
add_block("simulink/Math Operations/Add",scope+"/Sum_State_Feedback", ...
    "Inputs","++++","Position",[300 115 330 215]);
for k=1:4, add_line(scope,gNames(k)+"/1","Sum_State_Feedback/"+k); end
add_block("simulink/Discontinuities/Saturation",scope+"/Limit_Lateral_Force", ...
    "UpperLimit","P.lateralForceMax_N","LowerLimit","-P.lateralForceMax_N", ...
    "Position",[370 145 490 185]);
add_block("simulink/Logic and Bit Operations/Compare To Constant", ...
    scope+"/Enable_Only_Mode2","const","2","relop",">=", ...
    "Position",[300 265 435 295]);
add_block("simulink/Math Operations/Product",scope+"/Apply_Enable", ...
    "Position",[535 150 565 200]);
addOut(scope,"lateralForceReference_N",1,160);
add_line(scope,"Sum_State_Feedback/1","Limit_Lateral_Force/1");
add_line(scope,"Limit_Lateral_Force/1","Apply_Enable/1");
add_line(scope,"controlMode/1","Enable_Only_Mode2/1");
add_line(scope,"Enable_Only_Mode2/1","Apply_Enable/2");
add_line(scope,"Apply_Enable/1","lateralForceReference_N/1");
addNote(scope,"差动纠偏：横向位移/速度提供回中力；挂钩位于质心后方，因此偏航反馈符号需结合实物重新辨识。",[90 335 620 390]);
end

function buildAllocator(scope)
names=["FxBrake_N","Fy_N","uLx","uLy","uRx","uRy","xHook_m","controlMode"];
for k=1:8, addIn(scope,names(k),k,25+42*(k-1)); end
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ...
    "Inputs","8","Position",[115 35 120 340]);
addInterpreted(scope,"Regularized_Force_Allocation", ...
    "arrest_tension_allocator(u,P)","4",[180 135 390 205]);
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ...
    "Outputs","4","Position",[450 85 455 260]);
outs=["tensionRefLeft_N","tensionRefRight_N","engagementBlend","allocationError_N"];
for k=1:4, addOut(scope,outs(k),k,70+65*(k-1)); end
for k=1:8, add_line(scope,names(k)+"/1","Pack/"+k); end
add_line(scope,"Pack/1","Regularized_Force_Allocation/1");
add_line(scope,"Regularized_Force_Allocation/1","Unpack/1");
for k=1:4, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end
addNote(scope,"求解 [uL uR]*[TL;TR]=[-Fx;Fy]，加入小距离渐入、正则化、张力非负和额定上限。",[90 380 620 430]);
end

function buildTensionPI(scope,sideName)
addIn(scope,"tensionReference_N",1,70); addIn(scope,"tensionMeasured_N",2,140);
add_block("simulink/Math Operations/Add",scope+"/Tension_Error", ...
    "Inputs","+-","Position",[105 85 135 125]);
add_block("simulink/Math Operations/Gain",scope+"/Proportional", ...
    "Gain","P.tensionKp_ApN","Position",[180 45 300 75]);
add_block("simulink/Math Operations/Gain",scope+"/Integral_Gain", ...
    "Gain","P.tensionKi_ApNs","Position",[180 105 300 135]);
add_block("simulink/Math Operations/Gain",scope+"/Torque_Feedforward", ...
    "Gain","P.drumRadius_m/(P.brakeTorqueConstant_NmPerA*P.transmissionEfficiency)", ...
    "Position",[180 165 330 195]);
add_block("simulink/Math Operations/Add",scope+"/Integrator_Input", ...
    "Inputs","++","Position",[355 100 385 145]);
add_block("simulink/Discrete/Discrete-Time Integrator",scope+"/Integrator", ...
    "gainval","1","SampleTime","P.controllerSampleTime_s", ...
    "LimitOutput","on","UpperSaturationLimit","P.tensionIntegratorMax_A", ...
    "LowerSaturationLimit","P.tensionIntegratorMin_A", ...
    "Position",[430 95 500 145]);
add_block("simulink/Math Operations/Add",scope+"/Unsaturated_Current", ...
    "Inputs","+++","Position",[535 55 565 155]);
add_block("simulink/Discontinuities/Saturation",scope+"/Current_Saturation", ...
    "UpperLimit","P.currentCommandMax_A","LowerLimit","P.currentCommandMin_A", ...
    "Position",[600 85 720 125]);
add_block("simulink/Math Operations/Add",scope+"/Saturation_Difference", ...
    "Inputs","+-","Position",[600 190 630 230]);
add_block("simulink/Math Operations/Gain",scope+"/Back_Calculation", ...
    "Gain","P.tensionAntiWindupGain_pS","Position",[675 190 795 230]);
add_block("simulink/Ports & Subsystems/Out1",scope+"/currentCommand_A", ...
    "Port","1","Position",[875 95 905 115]);
add_line(scope,"tensionReference_N/1","Tension_Error/1");
add_line(scope,"tensionMeasured_N/1","Tension_Error/2");
add_line(scope,"Tension_Error/1","Proportional/1");
add_line(scope,"Tension_Error/1","Integral_Gain/1");
add_line(scope,"tensionReference_N/1","Torque_Feedforward/1");
add_line(scope,"Integral_Gain/1","Integrator_Input/1");
add_line(scope,"Back_Calculation/1","Integrator_Input/2");
add_line(scope,"Integrator_Input/1","Integrator/1");
add_line(scope,"Proportional/1","Unsaturated_Current/1");
add_line(scope,"Integrator/1","Unsaturated_Current/2");
add_line(scope,"Torque_Feedforward/1","Unsaturated_Current/3");
add_line(scope,"Unsaturated_Current/1","Current_Saturation/1");
add_line(scope,"Current_Saturation/1","currentCommand_A/1");
add_line(scope,"Current_Saturation/1","Saturation_Difference/1");
add_line(scope,"Unsaturated_Current/1","Saturation_Difference/2");
add_line(scope,"Saturation_Difference/1","Back_Calculation/1");
addNote(scope,sideName+"：张力误差PI + 转矩前馈 + 电流饱和 + 反算抗积分饱和。每个参数都在总参数文件中。",[90 270 760 325]);
end

function buildModeSelector(scope)
names=["controlMode","currentLeftPI_A","currentRightPI_A"];
for k=1:3, addIn(scope,names(k),k,60+65*(k-1)); end
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ...
    "Inputs","3","Position",[120 65 125 235]);
addInterpreted(scope,"Select_Control_Mode","arrest_command_selector(u,P)", ...
    "2",[190 115 375 170]);
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ...
    "Outputs","2","Position",[430 95 435 190]);
addOut(scope,"selectedCurrentLeft_A",1,105); addOut(scope,"selectedCurrentRight_A",2,175);
for k=1:3, add_line(scope,names(k)+"/1","Pack/"+k); end
add_line(scope,"Pack/1","Select_Control_Mode/1"); add_line(scope,"Select_Control_Mode/1","Unpack/1");
add_line(scope,"Unpack/1","selectedCurrentLeft_A/1"); add_line(scope,"Unpack/2","selectedCurrentRight_A/1");
addNote(scope,"Mode 0 恒流基线；Mode 1 仅纵向张力闭环；Mode 2 在Mode 1上增加差动纠偏。",[100 285 600 330]);
end

function buildSafety(scope)
names=["currentLeft_A","currentRight_A","tensionLeft_N","tensionRight_N", ...
    "omegaLeft_radps","omegaRight_radps","tempLeft_degC","tempRight_degC"];
for k=1:8, addIn(scope,names(k),k,25+40*(k-1)); end
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ...
    "Inputs","8","Position",[120 35 125 330]);
addInterpreted(scope,"Limit_and_Fault_Logic","arrest_safety_limiter(u,P)", ...
    "3",[190 130 385 195]);
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ...
    "Outputs","3","Position",[445 100 450 245]);
outs=["safeCurrentLeft_A","safeCurrentRight_A","faultCode"];
for k=1:3, addOut(scope,outs(k),k,90+65*(k-1)); end
for k=1:8, add_line(scope,names(k)+"/1","Pack/"+k); end
add_line(scope,"Pack/1","Limit_and_Fault_Logic/1"); add_line(scope,"Limit_and_Fault_Logic/1","Unpack/1");
for k=1:3, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end
addNote(scope,"监视过张力、过速和过温。这里是MIL软件保护示例，不能替代实物独立硬件安全链。",[100 365 620 415]);
end

function buildBrakeActuator(scope,sideName)
addIn(scope,"currentCommand_A",1,75); addIn(scope,"drumSpeed_radps",2,165);
add_block("simulink/Discontinuities/Rate Limiter",scope+"/Command_Slew_Limit", ...
    "RisingSlewLimit","P.currentRiseRate_Aps","FallingSlewLimit","P.currentFallRate_Aps", ...
    "Position",[100 55 220 95]);
add_block("simulink/Continuous/Transfer Fcn",scope+"/Current_Dynamics", ...
    "Numerator","1","Denominator","[P.currentActuatorTimeConstant_s 1]", ...
    "Position",[260 55 390 95]);
add_block("simulink/Discontinuities/Saturation",scope+"/Actual_Current_Limit", ...
    "UpperLimit","P.controllerRatedCurrent_A","LowerLimit","0", ...
    "Position",[430 55 545 95]);
add_block("simulink/Math Operations/Abs",scope+"/Absolute_Speed", ...
    "Position",[105 150 150 180]);
add_block("simulink/Lookup Tables/2-D Lookup Table",scope+"/Torque_Map_2D", ...
    "BreakpointsForDimension1","P.currentBreakpoints_A", ...
    "BreakpointsForDimension2","P.speedBreakpoints_radps", ...
    "Table","P.brakeTorqueTable_Nm", ...
    "InterpMethod","Linear point-slope","ExtrapMethod","Clip", ...
    "Position",[270 125 420 205]);
addInterpreted(scope,"Temperature_Derating", ...
    "arrest_temperature_derate(u,P)","1",[270 270 435 310]);
add_block("simulink/Math Operations/Product",scope+"/Apply_Derating", ...
    "Position",[480 150 515 195]);
add_block("simulink/Math Operations/Product",scope+"/Mechanical_Power", ...
    "Position",[555 180 590 225]);
add_block("simulink/Sources/Constant",scope+"/Ambient_Temperature", ...
    "Value","P.ambientTemperature_degC","Position",[90 340 190 370]);
add_block("simulink/Math Operations/Add",scope+"/Temperature_Rise", ...
    "Inputs","+-","Position",[260 340 290 380]);
add_block("simulink/Math Operations/Gain",scope+"/Cooling_Conductance", ...
    "Gain","1/P.brakeThermalResistance_KpW","Position",[330 335 455 375]);
add_block("simulink/Math Operations/Add",scope+"/Net_Heat_Flow", ...
    "Inputs","+-","Position",[500 290 530 335]);
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Thermal_Capacity", ...
    "Gain","1/P.brakeThermalCapacity_JpK","Position",[565 290 700 330]);
add_block("simulink/Continuous/Integrator",scope+"/Brake_Temperature", ...
    "InitialCondition","P.brakeInitialTemperature_degC", ...
    "Position",[735 285 770 335]);
add_block("simulink/Math Operations/Gain",scope+"/Current_to_0_5V", ...
    "Gain","P.commandVoltageMax_V/P.controllerRatedCurrent_A", ...
    "Position",[260 15 405 45]);
outs=["actualCurrent_A","brakeTorque_Nm","temperature_degC","power_W","commandVoltage_V"];
for k=1:5, addOut(scope,outs(k),k,35+65*(k-1)); end
add_line(scope,"currentCommand_A/1","Command_Slew_Limit/1");
add_line(scope,"Command_Slew_Limit/1","Current_Dynamics/1");
add_line(scope,"Command_Slew_Limit/1","Current_to_0_5V/1");
add_line(scope,"Current_Dynamics/1","Actual_Current_Limit/1");
add_line(scope,"Actual_Current_Limit/1","Torque_Map_2D/1");
add_line(scope,"drumSpeed_radps/1","Absolute_Speed/1");
add_line(scope,"Absolute_Speed/1","Torque_Map_2D/2");
add_line(scope,"Torque_Map_2D/1","Apply_Derating/1");
add_line(scope,"Brake_Temperature/1","Temperature_Derating/1");
add_line(scope,"Temperature_Derating/1","Apply_Derating/2");
add_line(scope,"Apply_Derating/1","Mechanical_Power/1");
add_line(scope,"Absolute_Speed/1","Mechanical_Power/2");
add_line(scope,"Brake_Temperature/1","Temperature_Rise/1");
add_line(scope,"Ambient_Temperature/1","Temperature_Rise/2");
add_line(scope,"Temperature_Rise/1","Cooling_Conductance/1");
add_line(scope,"Mechanical_Power/1","Net_Heat_Flow/1");
add_line(scope,"Cooling_Conductance/1","Net_Heat_Flow/2");
add_line(scope,"Net_Heat_Flow/1","Inverse_Thermal_Capacity/1");
add_line(scope,"Inverse_Thermal_Capacity/1","Brake_Temperature/1");
add_line(scope,"Actual_Current_Limit/1","actualCurrent_A/1");
add_line(scope,"Apply_Derating/1","brakeTorque_Nm/1");
add_line(scope,"Brake_Temperature/1","temperature_degC/1");
add_line(scope,"Mechanical_Power/1","power_W/1");
add_line(scope,"Current_to_0_5V/1","commandVoltage_V/1");
addNote(scope,sideName+"：0–5 V给定等效为电流指令，经过斜率限制和一阶动态，再查二维转矩表并计算功率、温升和热降额。",[85 430 770 490]);
end

function buildCableDrum(scope,restLengthExpression,sideName)
addIn(scope,"geometricLength_m",1,65); addIn(scope,"lengthRate_mps",2,130); addIn(scope,"brakeTorque_Nm",3,195);
add_block("simulink/Sources/Constant",scope+"/Initial_Rest_Length", ...
    "Value",restLengthExpression,"Position",[100 245 220 275]);
add_block("simulink/Math Operations/Add",scope+"/Cable_Extension", ...
    "Inputs","+--","Position",[270 65 300 135]);
add_block("simulink/Math Operations/Gain",scope+"/Elastic_Force", ...
    "Gain","P.cableStiffness_Npm","Position",[340 55 455 85]);
add_block("simulink/Math Operations/Gain",scope+"/Drum_Surface_Speed", ...
    "Gain","P.drumRadius_m","Position",[190 155 310 185]);
add_block("simulink/Math Operations/Add",scope+"/Extension_Rate", ...
    "Inputs","+-","Position",[340 120 370 165]);
add_block("simulink/Math Operations/Gain",scope+"/Damping_Force", ...
    "Gain","P.cableDamping_Nspm","Position",[410 120 525 150]);
add_block("simulink/Math Operations/Add",scope+"/Raw_Tension", ...
    "Inputs","++","Position",[555 75 585 130]);
add_block("simulink/Discontinuities/Saturation",scope+"/Tension_Only_Cable", ...
    "UpperLimit","P.cableTensionNumericalMax_N","LowerLimit","0", ...
    "Position",[620 85 755 125]);
add_block("simulink/Math Operations/Gain",scope+"/Tension_to_Drum_Torque", ...
    "Gain","P.drumRadius_m","Position",[610 175 755 205]);
add_block("simulink/Math Operations/Gain",scope+"/Viscous_Drum_Torque", ...
    "Gain","P.drumViscous_NmspRad","Position",[340 205 480 235]);
add_block("simulink/Math Operations/Add",scope+"/Net_Drum_Torque", ...
    "Inputs","+--","Position",[790 175 820 240]);
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Drum_Inertia", ...
    "Gain","1/P.drumInertia_kgm2","Position",[855 185 985 215]);
add_block("simulink/Continuous/Integrator",scope+"/Drum_Speed", ...
    "InitialCondition","0","LimitOutput","on", ...
    "LowerSaturationLimit","0","UpperSaturationLimit","inf", ...
    "Position",[1025 180 1060 220]);
add_block("simulink/Math Operations/Gain",scope+"/Payout_Rate", ...
    "Gain","P.drumRadius_m","Position",[1095 245 1210 275]);
add_block("simulink/Continuous/Integrator",scope+"/Cable_Payout", ...
    "InitialCondition","0","LimitOutput","on", ...
    "LowerSaturationLimit","0","UpperSaturationLimit","inf", ...
    "Position",[1240 240 1275 280]);
% Local output blocks are moved farther right for this wide subsystem.
add_block("simulink/Ports & Subsystems/Out1",scope+"/tension_N", ...
    "Port","1","Position",[1330 75 1360 95]);
add_block("simulink/Ports & Subsystems/Out1",scope+"/drumSpeed_radps", ...
    "Port","2","Position",[1330 180 1360 200]);
add_block("simulink/Ports & Subsystems/Out1",scope+"/payout_m", ...
    "Port","3","Position",[1330 245 1360 265]);
add_block("simulink/Ports & Subsystems/Out1",scope+"/extension_m", ...
    "Port","4","Position",[1330 115 1360 135]);
add_line(scope,"geometricLength_m/1","Cable_Extension/1");
add_line(scope,"Initial_Rest_Length/1","Cable_Extension/2");
add_line(scope,"Cable_Payout/1","Cable_Extension/3");
add_line(scope,"Cable_Extension/1","Elastic_Force/1");
add_line(scope,"lengthRate_mps/1","Extension_Rate/1");
add_line(scope,"Drum_Speed/1","Drum_Surface_Speed/1");
add_line(scope,"Drum_Surface_Speed/1","Extension_Rate/2");
add_line(scope,"Extension_Rate/1","Damping_Force/1");
add_line(scope,"Elastic_Force/1","Raw_Tension/1");
add_line(scope,"Damping_Force/1","Raw_Tension/2");
add_line(scope,"Raw_Tension/1","Tension_Only_Cable/1");
add_line(scope,"Tension_Only_Cable/1","Tension_to_Drum_Torque/1");
add_line(scope,"Tension_Only_Cable/1","tension_N/1");
add_line(scope,"Tension_Only_Cable/1","extension_m/1");
add_line(scope,"Drum_Speed/1","Viscous_Drum_Torque/1");
add_line(scope,"Tension_to_Drum_Torque/1","Net_Drum_Torque/1");
add_line(scope,"brakeTorque_Nm/1","Net_Drum_Torque/2");
add_line(scope,"Viscous_Drum_Torque/1","Net_Drum_Torque/3");
add_line(scope,"Net_Drum_Torque/1","Inverse_Drum_Inertia/1");
add_line(scope,"Inverse_Drum_Inertia/1","Drum_Speed/1");
add_line(scope,"Drum_Speed/1","Payout_Rate/1");
add_line(scope,"Payout_Rate/1","Cable_Payout/1");
add_line(scope,"Drum_Speed/1","drumSpeed_radps/1");
add_line(scope,"Cable_Payout/1","payout_m/1");
addNote(scope,sideName+"：索只能受拉；张力由弹性伸长和相对速度产生。张力驱动卷筒放索，磁滞制动力矩反向阻碍放索。",[90 330 1100 390]);
end

function buildForceResolution(scope)
names=["tensionLeft_N","tensionRight_N","uLx","uLy","uRx","uRy","psi_rad"];
for k=1:7, addIn(scope,names(k),k,25+45*(k-1)); end
add_block("simulink/Signal Routing/Mux",scope+"/Pack", ...
    "Inputs","7","Position",[115 30 120 320]);
addInterpreted(scope,"Resolve_Forces_and_Hook_Moment", ...
    "arrest_force_resolution(u,P)","4",[180 120 410 190]);
add_block("simulink/Signal Routing/Demux",scope+"/Unpack", ...
    "Outputs","4","Position",[465 75 470 255]);
outs=["forceX_N","forceY_N","yawMoment_Nm","forceMagnitude_N"];
for k=1:4, addOut(scope,outs(k),k,65+60*(k-1)); end
for k=1:7, add_line(scope,names(k)+"/1","Pack/"+k); end
add_line(scope,"Pack/1","Resolve_Forces_and_Hook_Moment/1");
add_line(scope,"Resolve_Forces_and_Hook_Moment/1","Unpack/1");
for k=1:4, add_line(scope,"Unpack/"+k,outs(k)+"/1"); end
addNote(scope,"把左右索张力沿实时方向投影为Fx、Fy，并用挂钩相对质心的力臂计算偏航力矩。",[100 350 620 400]);
end

function buildPlant(scope)
addIn(scope,"cableForceX_N",1,70); addIn(scope,"cableForceY_N",2,170); addIn(scope,"yawMoment_Nm",3,270);
add_block("simulink/Sources/Constant",scope+"/Rolling_Force", ...
    "Value","-P.rollingResistanceCoeff*P.mass_kg*P.gravity_mps2", ...
    "Position",[110 25 235 55]);
add_block("simulink/Logic and Bit Operations/Compare To Constant",scope+"/Aircraft_Moving", ...
    "const","P.stopSpeedThreshold_mps","relop",">", ...
    "Position",[305 25 440 55]);
add_block("simulink/Math Operations/Product",scope+"/Apply_Rolling_Only_While_Moving", ...
    "Position",[480 30 515 70]);
add_block("simulink/Math Operations/Gain",scope+"/Longitudinal_Drag", ...
    "Gain","P.longitudinalViscous_Nspm","Position",[305 85 445 115]);
add_block("simulink/Math Operations/Add",scope+"/Sum_Longitudinal_Forces", ...
    "Inputs","++-","Position",[555 65 585 130]);
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Mass_X", ...
    "Gain","1/P.mass_kg","Position",[620 85 720 115]);
add_block("simulink/Continuous/Integrator",scope+"/vx", ...
    "InitialCondition","P.initialSpeed_mps","LimitOutput","on", ...
    "LowerSaturationLimit","0","UpperSaturationLimit","inf", ...
    "Position",[760 80 795 120]);
add_block("simulink/Continuous/Integrator",scope+"/x", ...
    "InitialCondition","P.initialCGX_m","Position",[835 80 870 120]);
add_block("simulink/Math Operations/Gain",scope+"/Lateral_Damping", ...
    "Gain","P.lateralDamping_Nspm","Position",[305 175 440 205]);
add_block("simulink/Math Operations/Add",scope+"/Sum_Lateral_Forces", ...
    "Inputs","+-","Position",[555 165 585 215]);
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Mass_Y", ...
    "Gain","1/P.mass_kg","Position",[620 175 720 205]);
add_block("simulink/Continuous/Integrator",scope+"/vy", ...
    "InitialCondition","P.initialLateralSpeed_mps","Position",[760 170 795 210]);
add_block("simulink/Continuous/Integrator",scope+"/y", ...
    "InitialCondition","P.initialLateralPosition_m","Position",[835 170 870 210]);
add_block("simulink/Math Operations/Gain",scope+"/Yaw_Damping", ...
    "Gain","P.yawDamping_NmspRad","Position",[305 265 440 295]);
add_block("simulink/Math Operations/Add",scope+"/Sum_Yaw_Moments", ...
    "Inputs","+-","Position",[555 260 585 310]);
add_block("simulink/Math Operations/Gain",scope+"/Inverse_Yaw_Inertia", ...
    "Gain","1/P.yawInertia_kgm2","Position",[620 270 720 300]);
add_block("simulink/Continuous/Integrator",scope+"/yawRate", ...
    "InitialCondition","P.initialYawRate_radps","Position",[760 260 795 300]);
add_block("simulink/Continuous/Integrator",scope+"/psi", ...
    "InitialCondition","P.initialYaw_rad","Position",[835 260 870 300]);
outs=["x_m","y_m","vx_mps","vy_mps","psi_rad","yawRate_radps","ax_mps2","ay_mps2","yawAccel_radps2"];
for k=1:9
    add_block("simulink/Ports & Subsystems/Out1",scope+"/"+outs(k), ...
        "Port",num2str(k),"Position",[990 25+42*(k-1) 1020 45+42*(k-1)]);
end
add_line(scope,"Rolling_Force/1","Apply_Rolling_Only_While_Moving/1");
add_line(scope,"vx/1","Aircraft_Moving/1");
add_line(scope,"Aircraft_Moving/1","Apply_Rolling_Only_While_Moving/2");
add_line(scope,"vx/1","Longitudinal_Drag/1");
add_line(scope,"cableForceX_N/1","Sum_Longitudinal_Forces/1");
add_line(scope,"Apply_Rolling_Only_While_Moving/1","Sum_Longitudinal_Forces/2");
add_line(scope,"Longitudinal_Drag/1","Sum_Longitudinal_Forces/3");
add_line(scope,"Sum_Longitudinal_Forces/1","Inverse_Mass_X/1");
add_line(scope,"Inverse_Mass_X/1","vx/1"); add_line(scope,"vx/1","x/1");
add_line(scope,"vy/1","Lateral_Damping/1");
add_line(scope,"cableForceY_N/1","Sum_Lateral_Forces/1");
add_line(scope,"Lateral_Damping/1","Sum_Lateral_Forces/2");
add_line(scope,"Sum_Lateral_Forces/1","Inverse_Mass_Y/1");
add_line(scope,"Inverse_Mass_Y/1","vy/1"); add_line(scope,"vy/1","y/1");
add_line(scope,"yawRate/1","Yaw_Damping/1");
add_line(scope,"yawMoment_Nm/1","Sum_Yaw_Moments/1");
add_line(scope,"Yaw_Damping/1","Sum_Yaw_Moments/2");
add_line(scope,"Sum_Yaw_Moments/1","Inverse_Yaw_Inertia/1");
add_line(scope,"Inverse_Yaw_Inertia/1","yawRate/1"); add_line(scope,"yawRate/1","psi/1");
stateBlocks=["x","y","vx","vy","psi","yawRate","Inverse_Mass_X","Inverse_Mass_Y","Inverse_Yaw_Inertia"];
for k=1:9, add_line(scope,stateBlocks(k)+"/1",outs(k)+"/1"); end
addNote(scope,"平面3自由度：纵向、横向、偏航。保留滚阻、侧向阻尼和偏航阻尼；气动当前置零，后续可在三个力/力矩求和点加入。",[95 430 900 485]);
end

function buildLogging(scope)
names=["travel_m","vx_mps","vRef_mps","ax_mps2","y_m","vy_mps", ...
    "psi_rad","yawRate_radps","tensionLeft_N","tensionRight_N", ...
    "tensionRefLeft_N","tensionRefRight_N","currentLeft_A","currentRight_A", ...
    "omegaLeft_radps","omegaRight_radps","tempLeft_degC","tempRight_degC", ...
    "forceX_N","forceY_N","forceYRef_N","faultCode","engagementBlend", ...
    "allocationError_N","voltageLeft_V","voltageRight_V","payoutLeft_m","payoutRight_m"];
for k=1:numel(names), addIn(scope,names(k),k,15+28*(k-1)); end
add_block("simulink/Signal Routing/Mux",scope+"/Pack_All_Channels", ...
    "Inputs",num2str(numel(names)),"Position",[150 20 155 800]);
add_block("simulink/Sinks/To Workspace",scope+"/sim_data", ...
    "VariableName","sim_data","SaveFormat","Structure With Time", ...
    "MaxDataPoints","inf","Position",[240 365 370 405]);
for k=1:numel(names), add_line(scope,names(k)+"/1","Pack_All_Channels/"+k); end
add_line(scope,"Pack_All_Channels/1","sim_data/1");
addNote(scope,"sim_data列顺序与左侧端口自上而下一致；run_detailed_arresting_comparison.m 已封装读取和绘图。",[210 445 620 505]);
end
