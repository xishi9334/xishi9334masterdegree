function S=run_check(group)
% 三种边界均为仿真筛查假设。顺序为 20 kg 下滑移 m、任一段张力 N、距离 m。
if nargin==0,group='check';end
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='ContactNMPC_v1_11';if ~isfile([m '.slx']),build_planar;end
A=mpc_params;F=mpc_params(1.5,6,1000);
ic=[.375 6;.375 4;.25 6;.25 4];
opts={'coupled'};bounds=[.10 50 20];trials=[99 .008 500 14];
switch group
case 'check'
    ic=[.375 6;.375 6;.375 6;.25 4];
otherwise,error('Unknown trial group')
end
rows={};traces={};forecast={};curve={};j=0;
for xy=ic'
 for b=bounds'
  for r=trials'
   for k=1:numel(opts)
    j=j+1;P=A;if j>=3,P=F;end
    D=load('matched_best.mat','S');seed=D.S.seed(1+3*(j==4));
    if j==2,seed=831;end
    for file=["main" "search" "refine"]
        U=load(file+".mat","S");b0=U.S(U.S.seed==seed & U.S.policy=="coupled",:);
        if height(b0)>0,r=[seed b0.yawWeight(1) b0.starts(1) b0.rolls(1)];break;end
    end
    L=P.lam/.25;G=P.mu/.005;
    P.e=xy(1)*L;P.psi=deg2rad(xy(2));P.bounds=b'.*[L G L];
    P.seed=r(1);P.yawWeight=r(2);P.initialTrials=r(3);P.rollTrials=r(4);
    if j<=2,P.step=.0000625;end
    switch opts{k}
        case 'off',P.mode=6;P.frac=0;
        case 'on',P.mode=6;
        case 'guard',P.mode=8;
    end
    in=Simulink.SimulationInput(m);in=in.setVariable('P',P,'Workspace',m);
    out=sim(in);[a,V]=planar_measure(out,P);
    assert(all(isfinite(V{:,:}),'all') && a.minT_N>-1e-7 && a.minPower_W>=-1e-7 && a.violation_N<1e-6);
    a.id=j;a.policy=string(opts{k});a.group=string(group);if strcmp(group,'symmetric'),a.policy="symmetric";end
    a.slipLimit=P.bounds(1);a.tLimit=P.bounds(2);a.xLimit=P.bounds(3);
    a.seed=P.seed;a.yawWeight=P.yawWeight;a.starts=P.initialTrials;a.rolls=P.rollTrials;
    a.slipState=out.logsout.get('cumSlip').Values.Data(end);
    a.slipOK=max(a.slipState,a.slipPath_m)<=a.slipLimit;
    a.tensionOK=a.maxInternal_N<=a.tLimit;
    a.distanceOK=a.x_m<=a.xLimit;
    a.feasible=a.crossed && a.slipOK && a.tensionOK && a.distanceOK;
    a.target=a.feasible && abs(a.y_m)<=.10*L && abs(a.yaw_deg)<=1;
    f=out.logsout.get('forecast').Values;Q=squeeze(f.Data);
    if size(Q,1)~=numel(f.Time),Q=Q';end
    ix=find(abs(f.Time/P.interval-round(f.Time/P.interval))<1e-6 & f.Time<5.2);
    Q=Q(ix,:);forecast{j}=[f.Time(ix) Q];a.first_s=Q(1,13);
    a.med_s=median(Q(2:end,13));a.max_s=max(Q(2:end,13));a.overruns=sum(Q(2:end,13)>P.interval);
    a.firstForecastY=Q(1,5)*L;a.firstForecastSlip=Q(1,2)*L;
    a.predViolations=sum(Q(:,11)>1e-9);a.minBrake_Nm=min([V.cmdL_Nm;V.cmdR_Nm]);
    a.maxSpan_Nm=max(abs(V.cmdL_Nm-V.cmdR_Nm));
    rows{j}=a;v=V(unique([1:round(.002/P.step):height(V) height(V)]),:);
    traces{j}=v;v=v(unique([1:4:height(v) height(v)]),:);v.id=repmat(j,height(v),1);curve{j}=v;
    fprintf('%s %d %s e %.3f psi %g y %.5f yaw %.3f x %.3f slip %.5f T %.2f ok %d peakY %.4f initial %.3fs next %.4fs\n',group,j,a.policy,P.e,xy(2),a.y_m,a.yaw_deg,a.x_m,a.slipPath_m,a.maxInternal_N,a.feasible,a.peakAbsY_m,a.first_s,a.med_s)
    S=vertcat(rows{:});writetable(S,[group '.csv']);
   end
  end
 end
end
save([group '.mat'],'traces','forecast','S','A','F');
writetable(vertcat(curve{:}),[group '_curves.csv']);
end
