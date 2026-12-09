function add_advanced_disturbance()
% Add a transparent CG side-force input for steady-disturbance validation.
folder=fileparts(mfilename('fullpath')); addpath(folder);
addpath(genpath('C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools'));
gate=library.settingsLookup();assert(~gate.found||gate.gatePass);
m='Arresting_Advanced_Control';open_system(fullfile(folder,[m '.slx']));
disp(model_read(m,'root','0'));
if ~isempty(find_system(m,'SearchDepth',1,'Name','Test_Lateral_Disturbance')),return;end
plant=find_system(m,'SearchDepth',1,'Name','Step01_UAV_Planar_Dynamics');
loads=find_system(m,'SearchDepth',1,'Name','Step15_Force_Resolution');
p=['blk_' get_param(plant{1},'SID')]; f=['blk_' get_param(loads{1},'SID')];
ops={struct('op','add_block','type','Constant','name','Test_Lateral_Disturbance','ref','dist', ...
 'params',struct('Value','P.externalLateralForce_N')), ...
 struct('op','add_block','type','Sum','name','Cable_And_Test_Force','ref','sum','params',struct('Inputs','++')), ...
 struct('op','connect','target',[f '.y2 -> #sum.u1']), ...
 struct('op','connect','target','#dist.y1 -> #sum.u2'), ...
 struct('op','connect','target',['#sum.y1 -> ' p '.u2'])};
result=model_edit(m,'root',jsonencode(ops),'incremental');disp(result);
if contains(string(result),'status: partial')
 disp(model_read(m,'root','0'));disp(model_check(m,'root','["all"]'));
 error('Disturbance edit partial');
end
check=model_check(m,'root','["unconnected_ports","unconnected_lines"]');disp(check);
assert(~contains(string(check),'has_errors'));
save_system(m,fullfile(folder,[m '.slx']));
print(['-s' m],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png'));
close_system(m,0);
end
