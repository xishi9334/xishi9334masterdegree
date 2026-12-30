function m=build_planar(P)
if nargin==0,P=mpc_params;end
m='ContactNMPC_v1_11';
if isfile([m '.slx']) || bdIsLoaded(m),error('Existing model: use run_contact');end
load_system('simulink');new_system(m);
set_param(m,'Solver','ode4','SolverType','Fixed-step','FixedStep','P.step','StopTime','P.endTime',...
 'SignalLogging','on','SignalLoggingName','logsout','ReturnWorkspaceOutputs','on','SaveOutput','off');
W=get_param(m,'ModelWorkspace');assignin(W,'P',P);
p=Sub(m,'01 Aircraft',148,135,174,210,{'TL','TR','directions'},{'q','velocity','acc','loss','beta','betaRate'});
B(p,'Constant','Mass and tires',154,405,172,42,'Value','[P.m;P.Iz;P.h;P.Cy;P.Cr;P.Fmax;P.arm;P.Ihook;P.Khook;P.Chook;P.swing]');
fun(p,'Forces',[307 66 486 315],'swing_rhs');
B(p,'Integrator','Joint rate',549,447,54,47);
B(p,'Integrator','Joint angle',684,447,54,47);
chain(p,{'Forces/3','Joint rate','Joint angle','beta'});
L(p,'Joint rate','betaRate');L(p,'Joint rate','Forces/8');L(p,'Joint angle','Forces/7');
B(p,'Integrator','Rates',544,112,56,50,'InitialCondition','[P.v0;0;0]');
B(p,'Integrator','Pose',696,112,56,50,'InitialCondition','[0;P.e;P.psi]');
L(p,'TL','Forces');L(p,'TR','Forces/2');L(p,'Pose','Forces/3');L(p,'Rates','Forces/4');
L(p,'directions','Forces/5');L(p,'Mass and tires','Forces/6');
chain(p,{'Forces','Rates','Pose','q'});L(p,'Rates','velocity');L(p,'Forces','acc');L(p,'Forces/2','loss');
note(p,'机身三自由度 + 钩体相对横摆角。弹簧与阻尼的反力矩回传机身。',28,6);
p=Sub(m,'02 Hook geometry',510,119,170,220,{'q','velocity','beta','betaRate'},{'eL','uL','eR','uR','directions'});
B(p,'Constant','Geometry',107,283,152,44,'Value','[P.b;P.h;P.e;P.psi;P.arm]');
fun(p,'Paths',[369 68 568 343],'swing_paths');
L(p,'beta','Paths/4');L(p,'betaRate','Paths/5');
L(m,'01 Aircraft/5','02 Hook geometry/3');L(m,'01 Aircraft/6','02 Hook geometry/4');
logline(m,'01 Aircraft',5,'beta');logline(m,'01 Aircraft',6,'db');
L(p,'q','Paths');L(p,'velocity','Paths/2');L(p,'Geometry','Paths/3');
names={'eL','uL','eR','uR','directions'};
for j=1:5,L(p,['Paths/' num2str(j)],names{j});end
note(p,'活动钩尖几何   |   e 为相对初始长度变化，u 为钩点速度在索上的投影',22,8);
B(m,'Level-2 MATLAB S-Function','03 Tension and yaw',445,470,205,278,'FunctionName','ctrl_window',...
 'Parameters','[P.Ts P.mode P.limit P.fixed P.Kp P.Ki P.Kd P.Tf P.lead P.r*P.eta P.diffLimit P.e P.psi P.ga P.nmpc P.on P.off P.frac P.lam P.mu P.muHat P.bounds P.yawWeight P.seed P.initialTrials P.rollTrials P.interval], P.ref, P.K');
% 额外的穿钩位移积分器与两侧卷筒闭环
c='04 Cable and contact';
p=Sub(m,c,841,104,176,337,{'eL','uL','eR','uR','n','payL','rateL','payR','rateR'},{'left','right','drumLeft','drumRight','ropeState'});
set_param([p '/ropeState'],'Position',[895 815 947 835]);
B(p,'Mux','Rope state',777,760,6,126,'Inputs','3');
B(p,'Sum','Load',124,801,32,54,'Inputs','++');
B(p,'Abs','Magnitude',122,715,47,33);
B(p,'Constant','Free',132,904,46,26,'Value','0');
B(p,'Switch','Loaded',270,775,42,78,'Criteria','u2 > Threshold','Threshold','1e-7');
B(p,'Integrator','Cumulative slip',441,803,56,44);
fun(p,'AxialChain',[346 56 538 530],'axial_chain');
B(p,'Integrator','Axial states',594,603,63,45,'Orientation','left','InitialCondition','zeros(28,1)');
chain(p,{'AxialChain/8','Axial states','AxialChain/12'});
B(p,'Terminator','Energy and mu',767,541,22,22);
L(p,'AxialChain/9','Energy and mu');logline(p,'AxialChain',9,'info');
L(p,'AxialChain','Load');L(p,'AxialChain/2','Load/2');
chain(p,{'AxialChain/3','Magnitude','Loaded'});L(p,'Load','Loaded/2');L(p,'Free','Loaded/3');
L(p,'Axial states','Rope state');
chain(p,{'Loaded','Cumulative slip','Rope state/3'});L(p,'Rope state','ropeState');
logline(p,'Cumulative slip',1,'cumSlip');
L(p,'AxialChain/6','drumLeft');L(p,'AxialChain/7','drumRight');
set_param([p '/drumLeft'],'Position',[858 345 902 365]);
set_param([p '/drumRight'],'Position',[858 411 902 431]);
for ix=1:9
 names={'eL','uL','eR','uR','n','payL','rateL','payR','rateR'};
 set_param([p '/' names{ix}],'Position',[44 67+43*(ix-1) 90 87+43*(ix-1)]);
 L(p,names{ix},['AxialChain/' num2str(ix)]);
end
B(p,'Integrator','Slip distance',329,613,59,48,'Orientation','left');
B(p,'Constant','Cable and friction',67,481,145,39,'Value','[P.sections;P.k;P.d;P.muStatic;P.muHook;P.vS;P.rhoLine;P.b;P.e;P.h;P.psi;P.kLaw]');
L(p,'Cable and friction','AxialChain/11');
chain(p,{'AxialChain/3','Slip distance','AxialChain/10'});
L(p,'Slip distance','Rope state/2');logline(p,'Slip distance',1,'slip');logline(p,'AxialChain',3,'slipRate');
L(p,'AxialChain','left');L(p,'AxialChain/2','right');
B(p,'Terminator','Wrap angle',777,387,23,23);
B(p,'Terminator','Capacity',777,477,23,23);
L(p,'AxialChain/4','Wrap angle');L(p,'AxialChain/5','Capacity');
logline(p,'AxialChain',4,'wrap');logline(p,'AxialChain',5,'cap');
note(p,'分段弹簧与节点惯性 → 钩端张力 → 起滑与滑速 → 卷筒端张力和节点反馈',30,8);
note(p,'P.sections 为每侧段数，muStatic 为静摩擦上限，muHook 为高速动摩擦系数。',34,974);
for ix=1:5,L(m,['02 Hook geometry/' num2str(ix)],[c '/' num2str(ix)]);end
B(m,'Mux','Hook drum and rope states',323,778,7,145,'Inputs','5');
for ii=1:2,L(m,['01 Aircraft/' num2str(4+ii)],['Hook drum and rope states/' num2str(ii)]);end
L(m,[c '/5'],'Hook drum and rope states/5');
L(m,'Hook drum and rope states','03 Tension and yaw/5');
B(m,'Terminator','Forecast',770,741,24,24);
L(m,'03 Tension and yaw/5','Forecast');logline(m,'03 Tension and yaw',5,'forecast');
for j=1:2
 s='LR';side=s(j);tag=['T' side];name=['0' num2str(4+j) ' Drum ' side];
 p=Sub(m,name,1215,104+(j-1)*318,150,182,{'tension','command'},{'payout','speed','state'});
 drum(p,side);
 B(m,'Goto',['Act' side],1440,267+(j-1)*318,62,24,'GotoTag',['act' side]);
 B(m,'From',['Read' side],178,836+40*(j-1),73,22,'GotoTag',['act' side]);
 L(m,[name '/3'],['Act' side]);L(m,['Read' side],['Hook drum and rope states/' num2str(j+2)]);
 B(m,'Goto',['Return_' tag],1096,40+(j-1)*478,62,26,'GotoTag',tag);
 B(m,'From',['Actual_' tag],22,85+70*j,64,27,'GotoTag',tag);
 B(m,'From',['Measured_' tag],288,425+55*j,60,26,'GotoTag',tag);
 L(m,['Actual_' tag],['01 Aircraft/' num2str(j)]);L(m,['Measured_' tag],['03 Tension and yaw/' num2str(j)]);
 L(m,[c '/' num2str(j)],['Return_' tag]);L(m,[c '/' num2str(j+2)],[name '/1']);logline(m,c,j+2,['Td' side]);
 L(m,['03 Tension and yaw/' num2str(j)],[name '/2']);
 for k=1:2
    code=['dr' side num2str(k)];
    B(m,'Goto',['Put_' code],1440,139+(j-1)*318+66*(k-1),63,25,'GotoTag',code);
    B(m,'From',['Get_' code],731,295+(j-1)*74+37*(k-1),62,21,'GotoTag',code);
    L(m,[name '/' num2str(k)],['Put_' code]);L(m,['Get_' code],[c '/' num2str(3+2*j+k)]);
 end
 logline(m,c,j,tag);logline(m,'03 Tension and yaw',j,['cmd' side]);
 L(m,['01 Aircraft/' num2str(j)],['02 Hook geometry/' num2str(j)]);
 L(m,['01 Aircraft/' num2str(j)],['03 Tension and yaw/' num2str(j+2)]);
end
B(m,'Goto','Unit vectors',582,377,74,24,'GotoTag','geom');
B(m,'From','Projection',22,298,64,24,'GotoTag','geom');L(m,'Projection','01 Aircraft/3');L(m,'02 Hook geometry/5','Unit vectors');
B(m,'Demux','Velocity',421,22,5,64,'Outputs','3');
L(m,'01 Aircraft/2','Velocity');
B(m,'Compare To Zero','First stop',517,14,80,35,'relop','<=');
B(m,'Stop Simulation','Stop',676,11,45,38);chain(m,{'Velocity','First stop','Stop'});
for j=1:2
 B(m,'Terminator',['Aux' num2str(j)],458+23*j,46+22*j,15,15);
 L(m,['Velocity/' num2str(j+1)],['Aux' num2str(j)]);
 B(m,'Terminator',['Monitor' num2str(j)],340,329+45*j,18,18);
 L(m,['01 Aircraft/' num2str(j+2)],['Monitor' num2str(j)]);
 B(m,'Terminator',['Reference' num2str(j)],730,538+53*j,18,18);
 L(m,['03 Tension and yaw/' num2str(j+2)],['Reference' num2str(j)]);
end
names={'pose','rates','acc','groundLoss'};
for j=1:4, logline(m,'01 Aircraft',j,names{j});end
names={'eL','uL','eR','uR'};
for j=1:4,logline(m,'02 Hook geometry',j,names{j});end
logline(m,'03 Tension and yaw',3,'Tref');logline(m,'03 Tension and yaw',4,'delta');
note(m,'钩索约束预测控制    v1.11',22,28);
note(m,'mpc_params 设置约束，run_contact 运行对照。03 每次按钩体、卷筒、绳段状态和已用滑移预算重新预测。',33,993);
note(m,'状态顺序   x、y、偏航角。左侧为正。',30,726);
set_param(m,'ZoomFactor','FitSystem');save_system(m);
end
function fun(p,n,box,file)
b=[p '/' n];add_block('simulink/User-Defined Functions/MATLAB Function',b,'Position',box);
rt=sfroot;obj=rt.find('-isa','Stateflow.EMChart','Path',b);obj.Script=fileread([file '.m']);
switch file
case 'axial_chain'
    dims=[1 1 1 1 1 1 1 28 6];ins=[1 1 1 1 4 1 1 1 1 1 12 28];
case 'swing_paths'
    dims=[1 1 1 1 4];ins=[3 3 5 1 1];
otherwise
    dims=[3 1 1];ins=[1 1 3 3 4 11 1 1];
end
data=obj.find('-isa','Stateflow.Data');
for k=1:numel(data)
    d=data(k);
    if strcmp(d.Scope,'Output'),d.Props.Array.Size=num2str(dims(d.Port));end
    if strcmp(d.Scope,'Input'),d.Props.Array.Size=num2str(ins(d.Port));end
end
end
function drum(p,s)
note(p,['侧别 ' s '     筒端张力 → 卷筒力矩 → 角速度 → 放索速度及长度'],20,10);
set_param([p '/payout'],'Position',[125 549 169 569]);
set_param([p '/speed'],'Position',[125 444 169 464]);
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
chain(p,{'tension','Cable torque','Torque balance','Inverse inertia','Omega','Drag','Torque balance/3'});
chain(p,{'Omega','Payout speed','Payout','payout'}); L(p,'Payout speed','speed');
B(p,'Mux','Drum state',1200,445,5,98,'Inputs','3');set_param([p '/state'],'Position',[1320 477 1364 497]);
L(p,'Payout','Drum state');L(p,'Omega','Drum state/2');L(p,'Brake dynamics','Drum state/3');L(p,'Drum state','state');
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
