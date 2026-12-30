function S=run_center(group)
if nargin==0,group='c50';end
old=pwd;back=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='BufferNMPC_1t_v1_13';ic=[0 0];mass=1000;
speed=str2double(group(2:3));assert(ismember(speed,[40 50 60]));
names={'free','buffer'};
if group(1)=='s',names={'mean'};end
if group(1)=='b',names={'balanced'};end
if group(1)=='h',ic=ic(1,:);names={'buffer'};end
rows={};traces={};early={};forecast={};j=0;
for xy=ic'
 for k=1:numel(names)
  j=j+1;pol=names{k};
  P=buffer_config(pol,xy(1),xy(2),mass);P.v0=speed;
  if group(1)=='h',P.step=P.step/2;end
  in=Simulink.SimulationInput(m);in=in.setVariable('P',P,'Workspace',m);out=sim(in);
  [a,V]=planar_measure(out,P);t=V.t_s;T=[V.TL_N V.TR_N];assert(abs(V.vx_mps(1)-speed)<1e-9 && a.mass==1000);a.v0=speed;a.vEnd=V.vx_mps(end);
  assert(all(isfinite(V{:,:}),'all') && a.minT_N>-1e-7 && a.minPower_W>=-1e-7 && a.violation_N<1e-6)
  a.group=string(group);a.policy=string(pol);a.id=j;a.seed=P.seed;
  a.S=max(out.logsout.get('cumSlip').Values.Data(end),a.slipPath_m);
  a.slipLimit=P.bounds(1);a.tLimit=P.bounds(2);a.xLimit=P.bounds(3);
  a.slipOK=a.S<=.4;a.forceOK=a.maxInternal_N<=10000;a.xOK=a.x_m<=80;
  a.v80=NaN;if a.x_m>=80,ii=find(V.x_m>=80,1);a.v80=interp1(V.x_m(ii-1:ii),V.vx_mps(ii-1:ii),80);end
  a.feasible=a.crossed && a.S<=a.slipLimit && a.maxInternal_N<=a.tLimit && a.x_m<=a.xLimit;
  a.target=a.feasible && abs(a.y_m)<=.4 && abs(a.yaw_deg)<=1;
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
