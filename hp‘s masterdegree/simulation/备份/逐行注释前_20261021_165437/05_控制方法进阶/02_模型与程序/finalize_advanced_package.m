function finalize_advanced_package()
folder=fileparts(mfilename('fullpath'));addpath(folder);
addpath(genpath('C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools'));
gate=library.settingsLookup();assert(~gate.found||gate.gatePass);
P=advanced_params();C=advanced_control_config(P);C.method=2;
assignin('base','P',P);assignin('base','C',C);
m='Arresting_Advanced_Control';file=fullfile(folder,[m '.slx']);open_system(file);
disp(model_read(m,'root','0'));
b=find_system(m,'SearchDepth',1,'Name','Step04_Advanced_Controller');
op=struct('op','configure','target',['blk_' get_param(b{1},'SID')], ...
 'params',struct('BackgroundColor','yellow'));
disp(model_edit(m,'root',['[' jsonencode(op) ']'],'incremental'));
annotations=find_system(m,'FindAll','on','SearchDepth',1,'Type','annotation');
if ~isempty(annotations)
 set_param(annotations(1),'Text',sprintf(['Advanced dual-brake arresting control comparison\n' ...
 'C.method: 0 Fixed PI | 1 Smooth PI | 2 Scheduled PI | 3 LQR | 4 LQI | 5 Constrained MPC\n' ...
 'Inner control 5 ms; MPC 50 ms; nonlinear physical plant inherited from stage03\n' ...
 'Use START_05 or start_advanced_control. Parameters: advanced_params / advanced_control_config.']));
end
check=model_check(m,'root','["unconnected_ports","unconnected_lines"]');disp(check);
assert(~contains(string(check),'has_errors'));
out=fullfile(folder,'..','04_验证与限制');
f=fopen(fullfile(out,'最终模型连通性检查.txt'),'w','n','UTF-8');fprintf(f,'%s',string(check));fclose(f);
files=dir(fullfile(folder,'*.m'));count=0;
for k=1:numel(files)
 diagnostics=checkcode(fullfile(folder,files(k).name),'-id');
 assert(~any(strcmp({diagnostics.id},'PARSE')),'Parse error');count=count+1;
end
save_system(m,file);
print(['-s' m],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png'));
plot_advanced_validation();write_advanced_report();
close_system(m,0);
fprintf('FINAL_PACKAGE_CHECK_OK: %d MATLAB files; connectivity healthy; reports regenerated\n',count);
end
