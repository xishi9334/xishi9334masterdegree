function build_advanced_control()
% All structural edits go through the installed model_edit tool.
folder=fileparts(mfilename('fullpath')); addpath(folder);
recordFolder=fullfile(folder,'..','04_验证与限制','模型构建记录');if ~isfolder(recordFolder),mkdir(recordFolder);end
toolkit='C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools';
assert(isfolder(toolkit),'Install Simulink Agentic Toolkit to rebuild; existing SLX runs without it.');
addpath(genpath(toolkit));
gate=library.settingsLookup(); assert(~gate.found || gate.gatePass);
P=advanced_params(); C=advanced_control_config(P);
assignin('base','P',P); assignin('base','C',C);
model='Arresting_Advanced_Control'; target=fullfile(folder,[model '.slx']);
assert(~isfile(target),'SLX already exists. Back it up and remove it explicitly before rebuilding.');
source=fullfile(folder,'构建来源','Detailed_Dual_Brake_Arresting.slx');
open_system(source); save_system('Detailed_Dual_Brake_Arresting',target);
open_system(model);
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','model_read_before.txt'),model_read(model,'root','0'));
blocks=find_system(model,'SearchDepth',1,'Type','Block'); ids=containers.Map;
for k=1:numel(blocks)
    if strcmp(blocks{k},model),continue;end
    ids(get_param(blocks{k},'Name'))=['blk_' get_param(blocks{k},'SID')];
end
remove={'Step04_Longitudinal_Reference','Step05_Lateral_Guidance','Step06_Tension_Allocator', ...
 'Step07_Left_Tension_PI','Step08_Right_Tension_PI','Step09_Mode_Selector','Control_Mode'};
ops={};
for k=1:numel(remove), ops{end+1}=struct('op','delete','target',ids(remove{k})); end
ops{end+1}=struct('op','add_block','type','Mux','name','Measured_State','ref','measure', ...
 'params',struct('Inputs','12'));
ops{end+1}=struct('op','create_subsystem','name','Step04_Advanced_Controller','ref','control', ...
 'interface',struct('inputs',{{'measuredState'}},'outputs',{{'commandsAndReferences'}}));
ops{end+1}=struct('op','add_block','type','Demux','name','Commands_And_References','ref','demux', ...
 'params',struct('Outputs','[1 1 1 1 1 1 1 1 8]'));
ops{end+1}=struct('op','add_block','type','ToWorkspace','name','Controller_Diagnostics','ref','diag', ...
 'params',struct('VariableName','controller_data','SaveFormat','Structure With Time','MaxDataPoints','inf'));
ops{end+1}=struct('op','add_block','type','Bias','name','Travel_From_CG','ref','travel', ...
 'params',struct('Bias','-P.initialCGX_m'));
ops{end+1}=struct('op','add_block','type','Terminator','name','Diagnostics_Observed','ref','term');
sens=ids('Step03_Sensors'); l=ids('Step13_Left_Cable_Drum'); r=ids('Step14_Right_Cable_Drum');
bl=ids('Step11_Left_Brake_Actuator'); br=ids('Step12_Right_Brake_Actuator');
safe=ids('Step10_Safety_Limiter'); log=ids('Step16_Data_Logging'); plant=ids('Step01_UAV_Planar_Dynamics');
for k=1:8, ops{end+1}=connect([sens '.y' num2str(k) ' -> #measure.u' num2str(k)]); end
sources={[l '.y2'],[r '.y2'],[bl '.y3'],[br '.y3']};
for k=1:4, ops{end+1}=connect([sources{k} ' -> #measure.u' num2str(k+8)]); end
ops=[ops,{connect('#measure.y1 -> #control.u1'),connect('#control.y1 -> #demux.u1'), ...
 connect('#control.y1 -> #diag.u1'),connect('#demux.y9 -> #term.u1'), ...
 connect(['#demux.y1 -> ' safe '.u1']),connect(['#demux.y2 -> ' safe '.u2']), ...
 connect([plant '.y1 -> #travel.u1']),connect(['#travel.y1 -> ' log '.u1'])}];
outIndex=[3 4 5 6 7 8]; logIndex=[11 12 3 21 23 24];
for k=1:numel(outIndex)
 ops{end+1}=connect(['#demux.y' num2str(outIndex(k)) ' -> ' log '.u' num2str(logIndex(k))]);
end
callback='[P,C]=advanced_initialize();';
ops{end+1}=struct('op','configure','target',['config:' model], ...
 'params',struct('InitFcn',callback,'StopTime','P.simulationStopTime_s','MaxStep','P.maxStep_s'));
result=model_edit(model,'root',jsonencode(ops),'incremental'); disp(result);
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','model_edit_log.txt'),result);
assert(~contains(string(result),'status: partial')&&~contains(string(result),'status: error'),'Root edit failed');
% Discover the new controller scope, then populate it in a separate edit.
b=find_system(model,'SearchDepth',1,'Name','Step04_Advanced_Controller');
scope=['blk_' get_param(b{1},'SID')]; disp(model_read(model,scope,'0'));
children=find_system(b{1},'SearchDepth',1,'Type','Block'); input=''; output='';
for k=1:numel(children)
 type=get_param(children{k},'BlockType');
 if strcmp(type,'Inport'),input=['blk_' get_param(children{k},'SID')];end
 if strcmp(type,'Outport'),output=['blk_' get_param(children{k},'SID')];end
end
inner={struct('op','add_block','type','simulink/User-Defined Functions/Level-2 MATLAB S-Function','name','Discrete_Algorithms','ref','alg', ...
 'params',struct('FunctionName','advanced_controller_sfun','Parameters','P,C')), ...
 connect([input '.y1 -> #alg.u1']),connect(['#alg.y1 -> ' output '.u1'])};
result=model_edit(model,scope,jsonencode(inner),'incremental'); disp(result);
if contains(string(result),'status: partial')
 disp(model_read(model,scope,'1'));disp(model_check(model,scope,'["all"]'));
end
assert(~contains(string(result),'status: partial')&&~contains(string(result),'status: error'),'Controller edit failed');
disp(model_read(model,scope,'1'));
% Terminate pre-existing unused physical outputs, preserving their values.
allBlocks=find_system(model,'Type','Block');
rootOps={};
for k=1:numel(allBlocks)
 if ~strcmp(get_param(allBlocks{k},'Parent'),model),continue;end
 ports=get_param(allBlocks{k},'PortHandles');
 for j=1:numel(ports.Outport)
  if get_param(ports.Outport(j),'Line')==-1
   ref=['unused_' num2str(k) '_' num2str(j)];
   rootOps{end+1}=struct('op','add_block','type','Terminator','name',ref,'ref',ref);
   rootOps{end+1}=connect(['blk_' get_param(allBlocks{k},'SID') '.y' num2str(j) ' -> #' ref '.u1']);
  end
 end
end
if ~isempty(rootOps),disp(model_edit(model,'root',jsonencode(rootOps),'incremental'));end
check=model_check(model,'root','["unconnected_ports","unconnected_lines"]'); disp(check);
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','connectivity_checks.txt'),check);
assert(~contains(string(check),'status: has_errors'),'Connectivity check failed');
writeText(fullfile(folder,'..','04_验证与限制','模型构建记录','model_read_after.txt'),model_read(model,'root','1'));
save_system(model,target);
add_advanced_disturbance();
organize_advanced_wiring();
open_system(target);
print(['-s' model],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png'));
fprintf('ADVANCED_MODEL_BUILT %s\n',target);
end
function op=connect(target),op=struct('op','connect','target',target);end
function writeText(file,t)
f=fopen(file,'w','n','UTF-8'); assert(f>0); cleanup=onCleanup(@()fclose(f)); %#ok<NASGU>
fprintf(f,'%s',string(t));
end
