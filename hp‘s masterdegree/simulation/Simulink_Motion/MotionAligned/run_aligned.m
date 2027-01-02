function run_aligned(stages,ids)
% Run the v1.13 plant using the measured M12 inputs. No source model edits.
if nargin<1,stages=[5 10 11 1:4 6:9 12];end
if nargin<2,ids=1:3;end
pwdAtEntry=pwd;back=onCleanup(@()cd(pwdAtEntry));
cd(fileparts(mfilename('fullpath')))
if ~isfolder('runs'),mkdir runs;end
m='MatchedReplay';load_system(m);
C=readmatrix('inputs/cases.csv');
tags={'replay','mass','inertia','state','matched','noPreload','halfStep','noB','span','guide','guideNoB','check'};
for stage=stages
 for j=ids
  code=num2str(C(j,1));tag=tags{stage};
  A=readmatrix(['inputs/' code '.csv']);R=readmatrix(['inputs/' code '_old.csv']);
  q=R(1,:);if stage>=4,q=A(1,:);end
  P=buffer_config('buffer',q(3),q(4),1000);
  if stage>=2,P.m=C(j,2);end
  if stage>=3,P.Iz=C(j,3);end
  P.v0=q(5);P.mode=7;P.frac=1;P.Ts=.001;P.step=.000125;P.endTime=5;
  if ismember(stage,[7 12]),P.step=P.step/2;end
  if ismember(stage,[8 11 12]),P.B=0;end
  if stage==9,P.b=15;end
  if ismember(stage,[10 11 12]),P.b=17;end
  t=(0:P.Ts:P.endTime)';
  if stage>=5
   assert(max(abs(A(1:end-1,1)-t(1:size(A,1)-1)))<1e-6)
   F=A(min((1:numel(t))',size(A,1)),8:9);
   if stage~=6,F=F+500;end
   P.K=F*P.r*P.eta;
  else
   P.K=interp1(R(:,1),R(:,8:9),min(t,R(end,1)),'linear');
  end
  P.limit=max(800,max(P.K,[],'all')+1);
  in=Simulink.SimulationInput(m);
  in=in.setVariable('P',P,'Workspace',m);
  in=in.setModelParameter('StopTime','5','FixedStep',num2str(P.step,16));
  in=in.setBlockParameter(Simulink.ID.getFullName([m ':15']),'InitialCondition',mat2str([P.v0;q(6);deg2rad(q(7))],16));
  for sid=[80 109]
   in=in.setBlockParameter(Simulink.ID.getFullName([m ':' num2str(sid)]),'Numerator','[P.tau 1]');
  end
  tic;out=sim(in);
  tt=out.tout(:);k=unique([1:round(.001/P.step):numel(tt) numel(tt)]);
  X=tt(k);
  for field={'pose','rates','ML','MR','TL','TR','omegaL','omegaR','TdL','TdR'}
   z=out.logsout.get(field{1}).Values;V=squeeze(z.Data);
   if size(V,1)~=numel(z.Time),V=V';end
   X=[X interp1(z.Time,V,tt(k),'previous','extrap')];
  end
  X(:,[4 7])=rad2deg(X(:,[4 7]));
  err=max(abs(X(1:end-1,8:9)-P.K(1:size(X,1)-1,:)),[],'all');
  fprintf('%s %s %.2fs end %.5f x %.4f v %.4f torque residual %.6g Nm\n',code,tag,toc,X(end,[1 2 5]),err);
  assert(all(isfinite(X),'all') && max(abs(X(1,2:7)-q(2:7)))<1e-7 && err<1e-6)
  T=array2table(X,'VariableNames',{'t_s','x_m','y_m','psi_deg','vx_mps','vy_mps','r_dps','ML_Nm','MR_Nm','TL_N','TR_N','omegaL','omegaR','TdL_N','TdR_N'});
  writetable(T,['runs/' code '_' tag '.csv']);
 end
end
end
