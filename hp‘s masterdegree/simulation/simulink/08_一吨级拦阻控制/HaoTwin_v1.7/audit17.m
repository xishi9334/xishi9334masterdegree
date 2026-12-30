function audit17(mode)
if nargin<1,mode=5;end
% 在固定轨迹上复算控制器，测量各次计划更新耗时。单次本机离线测量。
root=fileparts(mfilename('fullpath'));old=pwd;c=onCleanup(@()cd(old));cd(root)
if mode==6,load('results/soft.mat','S','traces','P');else,load('results/runs.mat','S','traces','P');end
G=S(S.group=="grid"&S.mode==mode,:);
assert(height(G)==28)
T=cell(height(G),1);
for j=1:height(G)
    R=traces{G.id(j)};e=G.offset_m(j);psi=deg2rad(G.yaw0_deg(j));
    a=[P.Ts mode P.limit P.fixed P.Kp P.Ki P.Kd P.Tf P.lead P.r*P.eta P.diffLimit e psi P.ga P.nmpc];
    z=zeros(182,1);
    samples=find(abs(R.t_s/.04-round(R.t_s/.04))<1e-8 & R.t_s<3.48-1e-8 & R.t_s<R.t_s(end));
    data=zeros(numel(samples),6);
    for l=1:numel(samples)
        i=samples(l);q=[R.x_m(i);R.y_m(i);deg2rad(R.psi_deg(i))];
        v=[R.vx_mps(i);R.vy_mps(i);deg2rad(R.r_dps(i))];F=[R.TL_N(i);R.TR_N(i)];
        b=tic;[u,~,z]=nmpc_tick(R.t_s(i),q,v,F,a,z);ms=1000*toc(b);
        data(l,:)=[e G.yaw0_deg(j) R.t_s(i) ms u(:)'];
    end
    T{j}=data;
end
W=array2table(vertcat(T{:}),'VariableNames',{'offset_m','yaw0_deg','t_s','elapsed_ms','left_Nm','right_Nm'});
if mode==6,writetable(W,'results/timing_soft.csv');else,writetable(W,'results/timing.csv');end
for initial=[true false]
 t=sort(W.elapsed_ms((W.t_s==0)==initial));
 fprintf('Initial %d n=%d median %.3f ms P95 %.3f ms max %.3f ms exceeds40 %d\n',initial,numel(t),median(t),t(ceil(.95*numel(t))),max(t),sum(t>40));
end
if mode==6,return;end
% 挂索首冲对照。仅仿真最初 0.10 s，不做制动能力评估。
m='HaoPlanar_1t_v1_7';K=[];
for pair=[1.5 6;1.5 4;1 6;1 4;1.5 -6;0 0]'
 A=P;A.mode=0;A.fixed=0;A.e=pair(1);A.psi=deg2rad(pair(2));
 in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);in=in.setModelParameter('StopTime','0.10');
 out=sim(in);[M,~]=planar_measure(out,A);
 C=S(S.offset_m==pair(1)&abs(S.yaw0_deg-pair(2))<1e-7&S.group=="grid",:);
 K=[K;pair' M.hit100_kN C.hit100_kN' M.earlyLat_g C.earlyLat_g' M.impulse100_Ns C.impulse100_Ns']; %#ok<AGROW>
end
Z=array2table(K,'VariableNames',{'offset_m','yaw0_deg','zero_kN','GA_kN','NMPC_kN','zero_g','GA_g','NMPC_g','zero_Ns','GA_Ns','NMPC_Ns'});
writetable(Z,'results/onset.csv');disp(Z)
end
