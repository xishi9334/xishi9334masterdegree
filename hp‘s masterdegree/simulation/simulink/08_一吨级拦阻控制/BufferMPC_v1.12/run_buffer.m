function S=run_buffer(group)
if nargin==0,group='new';end
old=pwd;back=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='BufferNMPC_v1_12';ic=[.375 6;.375 4;.25 6;.25 4];mass=20;
switch group
 case 'ablation',names={'gate','unlocked'};
 case 'base',names={'free','guard','old','oldpos'};
 case 'new',names={'buffer','mean'};
 case 'trade',names={'balanced'};
 case 'scale',names={'old','buffer','balanced'};ic=ic([1 4],:)*diag([4 1]);mass=1000;
 case 'verify',names={'old','buffer','balanced'};ic=ic(1,:);
 case 'replay',names={'matched'};Z=load('new.mat');
 case 'mild',names={'old','buffer','balanced'};ic=[.15 2;.0875 4;.375 -6];
 otherwise,error('Unknown batch')
end
rows={};traces={};early={};forecast={};j=0;
for xy=ic'
 for k=1:numel(names)
  j=j+1;pol=names{k};
  if strcmp(pol,'matched')
    P=buffer_config('buffer',xy(1),xy(2),mass);
    V=Z.traces{2*j-1};P.mode=7;P.frac=0;idx=abs(V.t_s/P.Ts-round(V.t_s/P.Ts))<1e-6;
    P.K=[V.cmdL_Nm(idx) V.cmdR_Nm(idx)];
  else
    P=buffer_config(pol,xy(1),xy(2),mass);
  end
  if strcmp(group,'verify'),P.step=P.step/2;end
  in=Simulink.SimulationInput(m);in=in.setVariable('P',P,'Workspace',m);out=sim(in);
  [a,V]=planar_measure(out,P);t=V.t_s;T=[V.TL_N V.TR_N];F=P.mu/.005;
  assert(all(isfinite(V{:,:}),'all') && a.minT_N>-1e-7 && a.minPower_W>=-1e-7 && a.violation_N<1e-6)
  a.group=string(group);a.policy=string(pol);a.id=j;a.seed=P.seed;
  a.S=max(out.logsout.get('cumSlip').Values.Data(end),a.slipPath_m);
  a.slipLimit=P.bounds(1);a.tLimit=P.bounds(2);a.xLimit=P.bounds(3);
  a.feasible=a.crossed && a.S<=a.slipLimit && a.maxInternal_N<=a.tLimit && a.x_m<=a.xLimit;
  a.target=a.feasible && abs(a.y_m)<=.1*P.lam/.25 && abs(a.yaw_deg)<=1;
  h=t<=.1+1e-10;[a.hit100_N,p]=max(max(T(h,:),[],2));a.peak_ms=t(p)*1000;
  a.hookSum_N=max(sum(T(h,:),2));a.hit500_N=max(T(t<=.5,:),[],'all');
  a.latePeak_N=max([0;max(T(t>.1,:),[],2)]);
  a.wave2_N=max([0;max(T(t>.1 & t<=.5,:),[],2)]);
  for ms=[1 5 10]
    n=round(ms*.001/P.step);rate=(T(n+1:end,:)-T(1:end-n,:))/(n*P.step);
    tr=t(n+1:end);a.(sprintf('R%d',ms))=max(rate(tr<=.1+1e-10,:),[],'all');
    if ms==10
      a.Rall=max(rate,[],'all');a.Rlate=max([0;max(rate(tr>.1,:),[],2)]);
      a.R2=max([0;max(rate(tr>.1 & tr<=.5,:),[],2)]);
      a.Rrms=sqrt(mean(max(rate(tr<=.5,:),0).^2,'all'));
      V.rise_Nps=[nan(n,1);max(rate,[],2)];
    end
  end
  a.first_s=NaN;a.med_s=NaN;a.overrun=NaN;a.predBad=NaN;forecast{j}=[];
  if P.mode==9
    f=out.logsout.get('forecast').Values;Q=squeeze(f.Data);if size(Q,1)~=numel(f.Time),Q=Q';end
    ix=find(abs(f.Time/P.interval-round(f.Time/P.interval))<1e-6 & f.Time<5.2);
    Q=Q(ix,:);forecast{j}=[f.Time(ix) Q];a.first_s=Q(1,13);
    a.med_s=median(Q(2:end,13));a.overrun=sum(Q(2:end,13)>P.interval);a.predBad=sum(Q(:,11)>1e-9);
  end
  traces{j}=V(unique([1:round(.002/P.step):height(V) height(V)]),:);
  v=V(t<=.5,{'t_s','TL_N','TR_N','rise_Nps','cmdL_Nm','cmdR_Nm','lat_g','long_g'});early{j}=v;
  w=traces{j};w=w(unique([1:4:height(w) height(w)]),:);w.id=repmat(j,height(w),1);curve{j}=w;
  v=v(1:round(.00025/P.step):end,:);v.id=repmat(j,height(v),1);zoom{j}=v;
  fprintf('%s %d %s e %.4f psi %g hit %.3f rate %.2f wave2 %.2f peak %.2f x %.3f y %.4f yaw %.3f slip %.4f OK %d\n',group,j,pol,P.e,xy(2),a.hit100_N,a.R10,a.wave2_N,a.maxInternal_N,a.x_m,a.y_m,a.yaw_deg,a.S,a.feasible)
  rows{j}=a;S=vertcat(rows{:});writetable(S,[group '.csv']);
 end
end
save([group '.mat'],'traces','early','forecast','S');
writetable(vertcat(curve{:}),[group '_curves.csv']);writetable(vertcat(zoom{:}),[group '_zoom.csv']);
end
