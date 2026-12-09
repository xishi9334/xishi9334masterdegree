function organize_advanced_wiring()
% Same-step Goto/From routing only: no algorithm, state or sample-time change.
folder=fileparts(mfilename('fullpath'));addpath(folder);
addpath(genpath('C:\Users\Aaa\.matlab\agentic-toolkits\simulink\tools'));
gate=library.settingsLookup();assert(~gate.found||gate.gatePass);
m='Arresting_Advanced_Control';file=fullfile(folder,[m '.slx']);open_system(file);
disp(model_read(m,'root','0'));
if ~isempty(find_system(m,'SearchDepth',1,'Name','Route_Source_1')),return;end
names={'Measured_State','Step04_Advanced_Controller','Commands_And_References', ...
 'Step10_Safety_Limiter','Step11_Left_Brake_Actuator','Step12_Right_Brake_Actuator', ...
 'Step13_Left_Cable_Drum','Step14_Right_Cable_Drum','Step15_Force_Resolution', ...
 'Step01_UAV_Planar_Dynamics','Step02_Cable_Geometry','Step03_Sensors','Step16_Data_Logging', ...
 'Test_Lateral_Disturbance','Cable_And_Test_Force','Travel_From_CG','Controller_Diagnostics'};
positions={[80 80 85 560],[250 180 550 350],[720 80 725 560], ...
 [1000 70 1230 450],[1550 80 1780 360],[1550 650 1780 930], ...
 [2100 80 2330 360],[2100 650 2330 930],[2650 250 2900 650], ...
 [3250 250 3500 650],[3800 220 4050 690],[4350 200 4600 700],[5000 70 5260 1350], ...
 [3000 790 3160 820],[3160 420 3190 475],[4500 1050 4620 1090],[650 1110 850 1160]};
handles=zeros(numel(names),1);
for k=1:numel(names)
 b=find_system(m,'SearchDepth',1,'Name',names{k});handles(k)=get_param(b{1},'Handle');
 set_param(handles(k),'Position',positions{k});
end
blocks=find_system(m,'SearchDepth',1,'Type','Block');
ops={};routes=struct('source',{},'sourcePort',{},'destination',{},'destinationPort',{},'tag',{},'fromName',{});
tags=containers.Map;count=0;
for k=1:numel(blocks)
 if strcmp(blocks{k},m),continue;end
 b=blocks{k};type=get_param(b,'BlockType');if ismember(type,{'Goto','From','Terminator'}),continue;end
 ph=get_param(b,'PortHandles');bp=get_param(b,'Position');dstName=get_param(b,'Name');
 for j=1:numel(ph.Inport)
  line=get_param(ph.Inport(j),'Line');if line==-1,continue;end
  sh=get_param(line,'SrcPortHandle');src=get_param(sh,'Parent');sp=get_param(src,'Position');
  if ~ismember(dstName,{'Measured_State','Step16_Data_Logging'}) && bp(1)>sp(3),continue;end
  sourcePort=get_param(sh,'PortNumber');sid=get_param(src,'SID');key=[sid '_' num2str(sourcePort)];
  count=count+1;
  tag=['S' key];
  if ~isKey(tags,key)
   tag=semanticTag(src,sourcePort,sid);tags(key)=tag;
   ref=['source' num2str(count)];
   ops{end+1}=struct('op','add_block','type','Goto','name',['Route_Source_' num2str(count)],'ref',ref, ...
    'params',struct('GotoTag',tag,'TagVisibility','local'));
   ops{end+1}=struct('op','connect','target',['blk_' sid '.y' num2str(sourcePort) ' -> #' ref '.u1']);
  else,tag=tags(key);end
  fromName=['Route_' regexprep(dstName,'[^a-zA-Z0-9_]','_') '_' num2str(j)];ref=['sink' num2str(count)];
  ops{end+1}=struct('op','add_block','type','From','name',fromName,'ref',ref,'params',struct('GotoTag',tag));
  ops{end+1}=struct('op','connect','target',['#' ref '.y1 -> blk_' get_param(b,'SID') '.u' num2str(j)]);
  routes(end+1)=struct('source',src,'sourcePort',sourcePort,'destination',b,'destinationPort',j,'tag',tag,'fromName',fromName); %#ok<AGROW>
 end
end
result=model_edit(m,'root',jsonencode(ops),'incremental');disp(result);
if contains(string(result),'status: partial')
 disp(model_read(m,'root','0'));disp(model_check(m,'root','["all"]'));error('Routing partial');
end
assert(~contains(string(result),'status: error'));
% User requested readable positioning: align the main physical chain and
% keep each tag beside its original source/destination port.
for k=1:numel(handles),set_param(handles(k),'Position',positions{k});end
gotoBlocks=find_system(m,'SearchDepth',1,'BlockType','Goto');
for k=1:numel(gotoBlocks)
 tag=get_param(gotoBlocks{k},'GotoTag');r=routes(find(strcmp({routes.tag},tag),1));
 ph=get_param(r.source,'PortHandles');xy=get_param(ph.Outport(r.sourcePort),'Position');
 set_param(gotoBlocks{k},'Position',[xy(1)+25 xy(2)-9 xy(1)+165 xy(2)+9]);
end
for k=1:numel(routes)
 r=routes(k);b=find_system(m,'SearchDepth',1,'Name',r.fromName);
 ph=get_param(r.destination,'PortHandles');xy=get_param(ph.Inport(r.destinationPort),'Position');
 set_param(b{1},'Position',[xy(1)-170 xy(2)-9 xy(1)-25 xy(2)+9]);
end
% Place observed-unused outputs immediately beside their source.
terms=find_system(m,'SearchDepth',1,'BlockType','Terminator');
for k=1:numel(terms)
 ph=get_param(terms{k},'PortHandles');line=get_param(ph.Inport,'Line');
 src=get_param(line,'SrcPortHandle');xy=get_param(src,'Position');
 set_param(terms{k},'Position',[xy(1)+25 xy(2)-5 xy(1)+45 xy(2)+5]);
end
lines=find_system(m,'FindAll','on','SearchDepth',1,'Type','line');
roots=lines(arrayfun(@(h)get_param(h,'LineParent')==-1,lines));
for h=roots(:)',Simulink.BlockDiagram.routeLine(h);end
Simulink.BlockDiagram.arrangeSystem(m,'FullLayout','true');
check=model_check(m,'root','["unconnected_ports","unconnected_lines"]');disp(check);
assert(~contains(string(check),'has_errors'));
out=fullfile(folder,'..','04_验证与限制');
f=fopen(fullfile(out,'最终模型连通性检查.txt'),'w','n','UTF-8');fprintf(f,'%s',string(check));fclose(f);
routeRows=cell(numel(routes),5);
for k=1:numel(routes)
 r=routes(k);routeRows(k,:)={get_param(r.source,'Name'),r.sourcePort,get_param(r.destination,'Name'),r.destinationPort,r.tag};
end
writetable(cell2table(routeRows,'VariableNames',{'Source','SourcePort','Destination','DestinationPort','Tag'}),fullfile(out,'长连线标签对照.csv'));
save_system(m,file);
print(['-s' m],'-dpng','-r100',fullfile(folder,'..','03_对比结果','模型结构总览.png'));
close_system(m,0);fprintf('NAMED_SIGNAL_ROUTING_OK: %d long connections replaced without delays\n',numel(routes));
end
function tag=semanticTag(src,port,sid)
name=get_param(src,'Name');
if strcmp(get_param(src,'BlockType'),'SubSystem')
 out=find_system(src,'SearchDepth',1,'BlockType','Outport');
 for k=1:numel(out)
  if str2double(get_param(out{k},'Port'))==port,name=get_param(out{k},'Name');break;end
 end
end
tag=matlab.lang.makeValidName(['S' sid '_' name '_' num2str(port)]);
end
