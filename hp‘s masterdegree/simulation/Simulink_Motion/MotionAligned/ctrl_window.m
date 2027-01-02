function ctrl_window(b)
% MATLAB Level-2 S-Function，每个采样点由 Simulink 直接调用。
b.NumDialogPrms=3;
b.DialogPrmsTunable={'Nontunable','Nontunable','Nontunable'};
b.NumInputPorts=5;b.NumOutputPorts=5;
b.InputPort(5).Dimensions=38;b.InputPort(5).DatatypeID=0;b.InputPort(5).DirectFeedthrough=true;
b.OutputPort(5).Dimensions=13;b.OutputPort(5).DatatypeID=0;
for j=1:4
    b.InputPort(j).Dimensions=1+2*(j>=3);b.InputPort(j).DatatypeID=0;
    b.InputPort(j).DirectFeedthrough=true;
end
for j=1:4
    b.OutputPort(j).Dimensions=1;b.OutputPort(j).DatatypeID=0;
end
a=b.DialogPrm(1).Data;
% Replay reads only the input table and clock. No current feedback is used.
if a(2)==7
    for j=1:5,b.InputPort(j).DirectFeedthrough=false;end
end
b.SampleTimes=[a(1) 0];
b.RegBlockMethod('PostPropagationSetup',@allocate);
b.RegBlockMethod('InitializeConditions',@reset);
b.RegBlockMethod('Outputs',@tick);
b.RegBlockMethod('Update',@commit);
end
function allocate(b)
b.NumDworks=1;b.Dwork(1).Name='memory';b.Dwork(1).Dimensions=182;
b.Dwork(1).DatatypeID=0;b.Dwork(1).Complexity='Real';b.Dwork(1).UsedAsDiscState=true;
end
function reset(b)
b.Dwork(1).Data=zeros(182,1);
end
function tick(b)
% 仅计算当前输出，状态只在 Update 提交
[cmd,ref,m,delta]=control(b);
a=b.DialogPrm(1).Data;
if a(2)==9
    b.OutputPort(5).Data=m(33:45);
else
    b.OutputPort(5).Data=zeros(13,1);
end
b.OutputPort(1).Data=cmd(1); b.OutputPort(2).Data=cmd(2); b.OutputPort(3).Data=ref; b.OutputPort(4).Data=delta;
end
function commit(b)
[~,~,z]=control(b);
b.Dwork(1).Data=z;
end
function [cmd,ref,z,delta]=control(b)
% 等时间缩比：位置和速度乘 lam，索力和直驱转矩乘 mu。
a=b.DialogPrm(1).Data;
if a(2)==9
    [cmd,ref,z,delta]=contact_tick(b.CurrentTime,b.InputPort(3).Data,b.InputPort(4).Data,b.InputPort(5).Data,a,b.Dwork(1).Data);return
end
if a(2)==7
    R=b.DialogPrm(3).Data;idx=min(size(R,1),1+round(b.CurrentTime/a(1)));
    cmd=R(idx,:)';cmd=mean(cmd)+a(142)*(cmd-mean(cmd));ref=mean(cmd)/a(10);
    delta=(cmd(1)-cmd(2))/(2*a(10));z=b.Dwork(1).Data;return
end
if a(2)==0
    cmd=[a(4);a(4)];ref=0;delta=0;z=b.Dwork(1).Data;return
end
[cmd,ref,z,delta]=normalized(b);
u=a(142)*double(b.CurrentTime>=a(140)-1e-10 && b.CurrentTime<a(141)-1e-10);
cmd=a(144)*(mean(cmd)+u*(cmd-mean(cmd)));
ref=a(144)*ref;delta=a(144)*u*delta;
if a(2)==8
    % 可选保护试算。按当前包角与估计摩擦系数，限制指令中的差动分量。
    [~,~,~,~,n]=hook_paths(b.InputPort(3).Data./[a(143);a(143);1],zeros(3,1),[5;1.8;a(12)/a(143);a(13)]);
    phi=acos(max(-1,min(1,-dot(n(1:2),n(3:4)))));
    lim=mean(cmd)*tanh(.5*a(145)*phi);
    half=max(-lim,min(lim,(cmd(1)-cmd(2))*.5));
    cmd=mean(cmd)+[half;-half];delta=half/a(10);
end
end
function [cmd,ref,z,delta]=normalized(b)
a=b.DialogPrm(1).Data; R=b.DialogPrm(2).Data;
lam=a(143);mu=a(144);
a(12)=a(12)/lam;a(3)=a(3)/mu;a(11)=a(11)/mu;
scale=[lam;lam;1];
if a(2)==8,a(2)=6;end
if a(2)==5 || a(2)==6
    [cmd,ref,z,delta]=nmpc_tick(b.CurrentTime,b.InputPort(3).Data./scale,b.InputPort(4).Data./scale,...
        [b.InputPort(1).Data;b.InputPort(2).Data]/mu,a,b.Dwork(1).Data);
    return
end
Ts=a(1);mode=a(2);lim=a(3);kp=a(5);ki=a(6);kd=a(7);tf=a(8);
% 参考表有等时间间隔，停稳前如超出表尾则维持末值
q=min(max(0,b.CurrentTime/R(2,1)),size(R,1)-1);
j=min(1+floor(q),size(R,1)-1);f=q-j+1;
row=(1-f)*R(j,:)+f*R(j+1,:);ref=row(2);
qf=min(max(0,(b.CurrentTime+a(9))/R(2,1)),size(R,1)-1);
jf=min(1+floor(qf),size(R,1)-1);f=qf-jf+1;
ff=max(0,(1-f)*R(jf,3)+f*R(jf+1,3));
T=[b.InputPort(1).Data;b.InputPort(2).Data]/mu;
s=b.Dwork(1).Data;I=s(1:2);delta=0;memory=0;
if mode==3
    K=b.DialogPrm(3).Data; q=b.InputPort(3).Data; vel=b.InputPort(4).Data;
    idx=min(round(b.CurrentTime/Ts)+1,size(K,1));
    % 左、右增量反号。限幅确保参考张力非负。挂索初期渐入。
    bound=min(a(11),ref);
    delta=-1000*K(idx,1:4)*[q(2);vel(2);q(3);vel(3)];
    delta=min(1,max(0,(b.CurrentTime-.04)/.12))*max(-bound,min(bound,delta));
elseif mode==4
    K=b.DialogPrm(3).Data; idx=min(round(b.CurrentTime/Ts)+1,size(K,1));
    [delta,ff,ref,memory]=allocate_v16(b.CurrentTime,b.InputPort(3).Data,b.InputPort(4).Data,K(idx,:),a,ref,ff,s(7));
end
inc=[delta;-delta];
err=ref+inc-T;
% 测量微分避免目标阶跃引起微分冲击；低通滤波，条件积分防饱和
D=(tf*s(5:6)+T-s(3:4))/(tf+Ts);
raw=ff+a(10)*inc+kp*err+I-kd*D;
if mode==4 && b.CurrentTime<.048
    raw=raw*(1-opposite_mix(a));
end
if mode==0
    raw=[a(4);a(4)];
elseif mode==1
    raw=[ff;ff];
else
    keep=(raw<lim | err<0) & (raw>0 | err>0);
    I=I+ki*Ts*err.*keep;
end
cmd=max(0,min(lim,raw));z=[I;T;D;memory;zeros(175,1)];
end
