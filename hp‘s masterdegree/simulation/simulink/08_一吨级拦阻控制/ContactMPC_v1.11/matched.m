function S=matched(group)
% matched('main') 使用默认方案，matched('best') 选各正向工况三组搜索的最小可行横移。
if nargin==0,group='main';end
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='ContactNMPC_v1_11';D=load('main.mat');
if strcmp(group,'best')
 for name=["search","refine"]
   U=load(name+".mat");D.S=[D.S;U.S];D.traces=[D.traces U.traces];
 end
end
rows={};traces={};curve={};j=0;
for n=[4 8 12 16]
 B=D.S(n,:);ix=find(D.S.offset_m==B.offset_m & D.S.yaw0_deg==B.yaw0_deg & D.S.policy=="coupled" & D.S.feasible);
 [~,i]=min(abs(D.S.y_m(ix)));k=ix(i);B=D.S(k,:);V=D.traces{k};
 tests=0;if strcmp(group,'main')&&n==4,tests=[0 1];end
 for f=tests
    P=mpc_params(B.offset_m,B.yaw0_deg);P.mode=7;P.frac=f;
    idx=abs(V.t_s/P.Ts-round(V.t_s/P.Ts))<1e-6;
    P.K=[V.cmdL_Nm(idx) V.cmdR_Nm(idx)];
    assert(max(abs(V.t_s(idx)-(0:nnz(idx)-1)'*P.Ts))<1e-7);
    in=Simulink.SimulationInput(m);in=in.setVariable('P',P,'Workspace',m);
    out=sim(in);[a,W]=planar_measure(out,P);j=j+1;
    a.id=j;a.source=B.group;a.srcId=B.id;a.seed=B.seed;a.srcY=B.y_m;a.srcX=B.x_m;a.srcYaw=B.yaw_deg;
    a.slipState=out.logsout.get('cumSlip').Values.Data(end);
    a.slipLimit=.1;a.tLimit=50;a.xLimit=20;
    a.slipOK=max(a.slipState,a.slipPath_m)<=a.slipLimit;a.tensionOK=a.maxInternal_N<=a.tLimit;a.distanceOK=a.x_m<=a.xLimit;
    a.feasible=a.crossed && a.slipOK && a.tensionOK && a.distanceOK;
    a.target=a.feasible && abs(a.y_m)<=.1 && abs(a.yaw_deg)<=1;
    a.group=string(['matched_' group]);a.policy="mean";if f,a.policy="replay";assert(abs(a.y_m-B.y_m)<.0001);end
    a.deltaY=abs(a.y_m)-abs(B.y_m);rows{j}=a;
    v=W(unique([1:round(.002/P.step):height(W) height(W)]),:);
    traces{j}=v;v=v(unique([1:4:height(v) height(v)]),:);v.id=repmat(j,height(v),1);curve{j}=v;
    fprintf('mean %g %g f=%g y %.5f src %.5f x %.3f slip %.5f T %.2f ok %d\n',B.offset_m,B.yaw0_deg,f,a.y_m,B.y_m,a.x_m,a.slipPath_m,a.maxInternal_N,a.feasible)
    S=vertcat(rows{:});writetable(S,['matched_' group '.csv']);
 end
end
save(['matched_' group '.mat'],'traces','S');writetable(vertcat(curve{:}),['matched_' group '_curves.csv']);
end
