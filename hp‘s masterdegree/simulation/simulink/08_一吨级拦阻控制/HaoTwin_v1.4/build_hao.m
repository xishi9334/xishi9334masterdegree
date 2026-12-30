function m=build_hao(P)
% 新建独立模型；仅在模型文件不存在时调用。保持用户后续手工修改。
m='HaoTwin_1t_v1_4';
if isfile([m '.slx']) || bdIsLoaded(m),error('Use run_hao to run the existing model.');end
load_system('simulink');new_system(m);
set_param(m,'Solver','ode4','SolverType','Fixed-step','FixedStep','P.step','StopTime','P.endTime',...
 'SignalLogging','on','SignalLoggingName','logsout','ReturnWorkspaceOutputs','on','SaveOutput','off');
W=get_param(m,'ModelWorkspace');assignin(W,'P',P);
% 顶层。反馈均通过本层局部标签传递。
for k=1:2
 tag=['T' char(76+6*(k-1))];
 B(m,'From',['Aircraft_' tag],30,95+60*k,64,24,'GotoTag',tag);
 B(m,'From',['Feedback_' tag],30,400+60*k,64,24,'GotoTag',tag);
end
B(m,'From','Projection',30,275,64,24,'GotoTag','cosX');
p=Sub(m,'01 Aircraft',160,125,160,180,{'TL','TR','c'},{'x','v','decel'});
B(p,'Sum','Sum tensions',112,80,36,70,'Inputs','++');
B(p,'Product','Axial force',222,100,50,68);
B(p,'Gain','Inverse mass',338,110,76,44,'Gain','1/P.m');
B(p,'Gain','Decelerate',465,114,60,38,'Gain','-1');
B(p,'Integrator','Speed',594,111,48,44,'InitialCondition','P.v0');
B(p,'Integrator','Position',699,109,48,44);
L(p,'TL','Sum tensions'); L(p,'TR','Sum tensions/2');L(p,'Sum tensions','Axial force');L(p,'c','Axial force/2');
chain(p,{'Axial force','Inverse mass','Decelerate','Speed','Position','x'});
L(p,'Speed','v');L(p,'Inverse mass','decel');
note(p,'01   纵向受力与运动      两侧张力先投影，再积分求速度和位置。挂索点为原点。',25,12);
p=Sub(m,'02 Geometry',415,105,162,135,{'x','v'},{'extension','lineSpeed','c'});
B(p,'Product','Square',135,73,50,60);
B(p,'Constant','Half span squared',130,182,75,34,'Value','P.b^2');
B(p,'Sum','Sum squares',265,97,37,63,'Inputs','++');
B(p,'Sqrt','Side length',362,110,46,40);
B(p,'Bias','Length change',523,40,81,38,'Bias','-P.b');
B(p,'Product','Direction cosine',525,185,56,62,'Inputs','*/');
B(p,'Product','Projected speed',676,192,48,55);
L(p,'x','Square');L(p,'x','Square/2');chain(p,{'Square','Sum squares','Side length','Length change','extension'});
L(p,'Half span squared','Sum squares/2');L(p,'x','Direction cosine');L(p,'Side length','Direction cosine/2');
L(p,'Direction cosine','c');L(p,'Direction cosine','Projected speed');L(p,'v','Projected speed/2');L(p,'Projected speed','lineSpeed');
note(p,'02   索路几何      L = sqrt(x² + b²)       c = x / L       放索几何速度 = c v',25,8);
B(m,'Goto','cosX',624,300,74,24,'GotoTag','cosX');
L(m,'01 Aircraft','02 Geometry');L(m,'01 Aircraft/2','02 Geometry/2');L(m,'02 Geometry/3','cosX');
B(m,'Terminator','Deceleration',366,342,22,22);L(m,'01 Aircraft/3','Deceleration');
B(m,'Compare To Zero','First stop',404,25,80,35,'relop','<=');
B(m,'Stop Simulation','Stop',560,24,45,38);L(m,'01 Aircraft/2','First stop');L(m,'First stop','Stop');
B(m,'Level-2 MATLAB S-Function','03 MATLAB control',160,428,174,125,'FunctionName','hao_pid',...
 'Parameters','[P.Ts P.mode P.limit P.fixed P.Kp P.Ki P.Kd P.Tf P.lead], P.ref');
L(m,'Feedback_TL','03 MATLAB control');L(m,'Feedback_TR','03 MATLAB control/2');
L(m,'Aircraft_TL','01 Aircraft');L(m,'Aircraft_TR','01 Aircraft/2');L(m,'Projection','01 Aircraft/3');
B(m,'Terminator','Target',405,581,22,22);L(m,'03 MATLAB control/3','Target');
for j=1:2
 s='LR';side=s(j);tag=['T' side];name=['0' num2str(3+j) ' Drum ' side];
 p=Sub(m,name,803,66+(j-1)*300,168,196,{'lengthIn','speedIn','command'},{'tension'});
 drum(p,side);
 B(m,'Goto',['Return_' tag],1040,150+(j-1)*300,65,26,'GotoTag',tag);
 L(m,name,['Return_' tag]);L(m,'02 Geometry',[name '/1']);L(m,'02 Geometry/2',[name '/2']);
 L(m,['03 MATLAB control/' num2str(j)],[name '/3']);
 logline(m,name,1,tag);logline(m,'03 MATLAB control',j,['cmd' side]);
end
logline(m,'01 Aircraft',1,'x');logline(m,'01 Aircraft',2,'v');logline(m,'01 Aircraft',3,'decel');
logline(m,'02 Geometry',1,'lengthChange');logline(m,'02 Geometry',2,'u');
logline(m,'03 MATLAB control',3,'Tref');
note(m,'1 t  |  40 m/s      双侧电磁制动与张力反馈',25,18);
note(m,'MATLAB 每 2 ms 更新一次转矩指令。修改 hao_parameters.m 后运行 run_hao。',55,646);
note(m,'左右索张力经 TL、TR 返回机体与控制器。状态首次过零时停止。',640,642);
set_param(m,'ZoomFactor','FitSystem');
save_system(m);
end
function drum(p,s)
note(p,['侧别 ' s '     伸长与伸长率 → 单向张力 → 卷筒净力矩 → 角速度与放索量'],20,10);
B(p,'Sum','Stretch',128,69,37,52,'Inputs','+-');
B(p,'Sum','Stretch rate',128,182,37,52,'Inputs','+-');
B(p,'Gain','Stiffness',215,75,60,34,'Gain','P.k');
B(p,'Gain','Damping',215,185,60,34,'Gain','P.d');
B(p,'Sum','Elastic plus viscous',338,98,35,64,'Inputs','++');
B(p,'Saturate','Pull only',442,107,56,44,'LowerLimit','0','UpperLimit','inf');
B(p,'Constant','Slack',440,245,50,29,'Value','0');
B(p,'Switch','Taut',578,105,55,100,'Criteria','u2 > Threshold','Threshold','0');
L(p,'lengthIn','Stretch');L(p,'speedIn','Stretch rate');
chain(p,{'Stretch','Stiffness','Elastic plus viscous','Pull only','Taut','tension'});
L(p,'Stretch','Taut/2');L(p,'Slack','Taut/3');chain(p,{'Stretch rate','Damping','Elastic plus viscous/2'});
B(p,'Gain','Cable torque',700,189,66,38,'Gain','P.r');
B(p,'Sum','Torque balance',820,252,36,94,'Inputs','+--');
B(p,'Gain','Inverse inertia',930,277,62,40,'Gain','1/P.J');
B(p,'Integrator','Omega',1080,273,52,52,'LimitOutput','on','LowerSaturationLimit','0','UpperSaturationLimit','inf');
B(p,'Gain','Drag',864,441,57,38,'Gain','P.B','Orientation','left');
B(p,'Gain','Payout speed',710,526,74,38,'Gain','P.r','Orientation','left');
B(p,'Integrator','Payout',439,520,53,47,'Orientation','left');
B(p,'Gain','Actuator gain',133,322,70,42,'Gain',['P.gain' s]);
B(p,'Saturate','Limit',272,321,60,42,'UpperLimit','P.limit','LowerLimit','0');
B(p,'Transfer Fcn','Brake dynamics',416,316,115,51,'Numerator','[1]','Denominator','[P.tau 1]');
B(p,'Gain','Referred torque',610,323,81,42,'Gain','1/P.eta');
chain(p,{'command','Actuator gain','Limit','Brake dynamics','Referred torque','Torque balance/2'});
chain(p,{'Taut','Cable torque','Torque balance','Inverse inertia','Omega','Drag','Torque balance/3'});
chain(p,{'Omega','Payout speed','Payout','Stretch/2'}); L(p,'Payout speed','Stretch rate/2');
logline(p,'Omega',1,['omega' s]);logline(p,'Payout',1,['q' s]);logline(p,'Brake dynamics',1,['M' s]);
note(p,'仅允许放索，卷筒转速下限为零。制动为一阶等效转矩，尚未代入实测转速特性。',25,623);
end
function p=Sub(m,n,x,y,w,h,ins,outs)
p=[m '/' n];add_block('built-in/Subsystem',p,'Position',[x y x+w y+h],'BackgroundColor','lightBlue');
for j=1:numel(ins),B(p,'Inport',ins{j},24,70+(j-1)*113,40,20,'Port',num2str(j));end
for j=1:numel(outs),B(p,'Outport',outs{j},858,45+(j-1)*100,44,20,'Port',num2str(j));end
end
function B(m,t,n,x,y,w,h,varargin)
switch t
 case 'Compare To Zero',lib='simulink/Logic and Bit Operations/Compare To Zero';
 case 'Stop Simulation',lib='simulink/Sinks/Stop Simulation';
 case 'Level-2 MATLAB S-Function',lib='simulink/User-Defined Functions/Level-2 MATLAB S-Function';
 case 'Bias',lib='simulink/Math Operations/Bias';
 case 'Sqrt',lib='simulink/Math Operations/Sqrt';
 case 'Transfer Fcn',lib='simulink/Continuous/Transfer Fcn';
 otherwise,lib=['built-in/' t];
end
add_block(lib,[m '/' n],'Position',[x y x+w y+h],varargin{:});
end
function L(m,a,b)
if ~contains(a,'/'),a=[a '/1'];end
if ~contains(b,'/'),b=[b '/1'];end
add_line(m,a,b,'autorouting','smart');
end
function chain(m,names)
for j=2:numel(names),L(m,names{j-1},names{j});end
end
function logline(m,name,j,tag)
ph=get_param([m '/' name],'PortHandles');port=ph.Outport(j);
set_param(port,'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',tag);
end
function note(m,txt,x,y)
a=Simulink.Annotation(m,txt);a.Position=[x y];a.FontSize=12;
end

