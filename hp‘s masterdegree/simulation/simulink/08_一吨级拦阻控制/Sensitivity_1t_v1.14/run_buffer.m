function S=run_buffer(group,design)
% 每行 [速度, 每侧力矩限值, 张力限值kN, 距离限值, 偏心, 偏航, 种子, 输出差动比例]
if nargin<1,group='trial';end
if nargin<2,design=[50 800 10 80 1.5 6 99 1];end
old=pwd;back=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='Sensitivity_1t_v1_14';
Simulink.fileGenControl('set','CacheFolder',fullfile(pwd,'cache',group),'CodeGenFolder',fullfile(pwd,'cache',group,'code'),'createDir',true);
rows={};traces={};early={};forecast={};
for j=1:size(design,1)
  row=design(j,:);speed=row(1);xy=row(5:6);
  P=buffer_config(speed,row(2),row(3),row(4),row(5),row(6));
  P.seed=row(7);pol='buffer';
  if row(8)==0
    % 用前一条差动试验的平均力矩回放，隔离差动贡献
    assert(j>1 && isequal(design(j-1,1:7),row(1:7)) && design(j-1,8)==1);
    Z=traces{j-1};idx=abs(Z.t_s/P.Ts-round(Z.t_s/P.Ts))<1e-6;
    P.K=[Z.cmdL_Nm(idx) Z.cmdR_Nm(idx)];P.mode=7;P.frac=0;pol='replay';
  end
  if row(8)==2,P.step=P.step/2;end
  in=Simulink.SimulationInput(m);in=in.setVariable('P',P,'Workspace',m);out=sim(in);
  [a,V]=planar_measure(out,P);t=V.t_s;T=[V.TL_N V.TR_N];assert(abs(V.vx_mps(1)-speed)<1e-9 && a.mass==1000);a.v0=speed;a.vEnd=V.vx_mps(end);
  assert(all(isfinite(V{:,:}),'all') && a.minT_N>-1e-7 && a.minPower_W>=-1e-7 && a.violation_N<1e-6)
  a.group=string(group);a.policy=string(pol);a.id=j;a.seed=P.seed;
  a.S=max(out.logsout.get('cumSlip').Values.Data(end),a.slipPath_m);
  a.slipLimit=P.bounds(1);a.tLimit=P.bounds(2);a.xLimit=P.bounds(3);
  a.Mlimit=P.limit;a.slipOK=a.S<=a.slipLimit;a.forceOK=a.maxInternal_N<=a.tLimit;a.xOK=a.x_m<=a.xLimit;
  assert(a.peakCmd_Nm<=P.limit+1e-6 && a.cmdMax_Nm<=570.000001);
  a.vAtLimit=NaN;
  if a.x_m>=a.xLimit,ii=find(V.x_m>=a.xLimit,1);a.vAtLimit=interp1(V.x_m(ii-1:ii),V.vx_mps(ii-1:ii),a.xLimit);end
  for side='LR'
    om=V.(['omega' side]);M=V.(['M' side '_Nm']);pw=M.*om/1000;
    [peak,ix]=max(pw);
    a.(['rpm' side])=max(om)*30/pi;a.(['E_kJ' side])=trapz(t,pw);
    a.(['peak_kW' side])=peak;a.(['P_rpm' side])=om(ix)*30/pi;a.(['P_M' side])=M(ix);
    a.(['Mmax' side])=max(M);a.(['slew' side])=max(abs(V.(['cmd' side '_Nm'])-M))/P.tau;
    a.(['Ehalf_kW' side])=max(movmean(pw,round(.5/P.step),'Endpoints','discard'));
  end
  a.maxRPM=max(a.rpmL,a.rpmR);a.maxE=max(a.E_kJL,a.E_kJR);a.maxP=max(a.peak_kWL,a.peak_kWR);
  a.maxM=max(a.MmaxL,a.MmaxR);a.maxP05=max(a.Ehalf_kWL,a.Ehalf_kWR);
  a.maxSlew=max(a.slewL,a.slewR);a.Epair=a.E_kJL+a.E_kJR;
  a.drift=abs(a.y_m)-abs(a.offset_m);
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
  fprintf('M%.0f T%.0f D%.0f ',P.limit,P.bounds(2),P.bounds(3));fprintf('%s %d %s e %.4f psi %g hit %.3f rate %.2f wave2 %.2f peak %.2f x %.3f y %.4f yaw %.3f slip %.4f OK %d\n',group,j,pol,P.e,xy(2),a.hit100_N,a.R10,a.wave2_N,a.maxInternal_N,a.x_m,a.y_m,a.yaw_deg,a.S,a.feasible)
  rows{j}=a;S=vertcat(rows{:});writetable(S,[group '.csv']);
end
save([group '.mat'],'traces','early','forecast','S');
writetable(vertcat(curve{:}),[group '_curves.csv']);writetable(vertcat(zoom{:}),[group '_zoom.csv']);
end
