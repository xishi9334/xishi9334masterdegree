function checks=validate_advanced_controls()
% Numerical algorithm checks. Integrated scenario checks are run separately.
P=advanced_params(); C=advanced_control_config(P);
u=[0 0 P.initialCGX_m P.initialLateralPosition_m P.initialSpeed_mps 0 P.initialYaw_rad 0 0 0 25 25];
names=strings(0,1); passed=false(0,1);
record('AllScheduledDesignPolesStable',all(C.lqrMaxRealPole<0)&&all(C.lqiMaxRealPole<0));
record('UpperInnerSampleTimesAlign',abs(C.mpcTs/C.Ts-round(C.mpcTs/C.Ts))<1e-10);
for method=0:5
 C.method=method; z=zeros(12,1); prior=[0 0]; valid=true; slew=true;
 for k=1:25
  [o,z]=advanced_controller_step((k-1)*C.Ts,u,z,P,C);
  valid=valid&&all(isfinite(o))&&all(o(1:2)>=0)&all(o(1:2)<=P.currentCommandMax_A+1e-8);
  if method>=1,slew=slew&&all(abs(o(3:4)'-prior)<=C.referenceRate_Nps*C.Ts+1e-7);end
  prior=o(3:4)';
 end
 record("Method"+method+"FiniteAndBounded",valid);
 if method>=1,record("Method"+method+"ReferenceSlew",slew);end
end
C.method=4; z=zeros(12,1); u(1:2)=[150 150];
for k=1:500,[~,z]=advanced_controller_step(k*C.Ts,u,z,P,C);end
record('CurrentIntegralBounded',all(z(1:2)>=P.tensionIntegratorMin_A-1e-8)&&all(z(1:2)<=P.tensionIntegratorMax_A+1e-8));
record('LateralIntegralBounded',abs(z(5))<=C.lateralIntegralMax_ms+1e-8);
C.method=5; C.forceMpcFailure=true; u(1:2)=[0 0]; previous=[10 12];
[ref,d]=advanced_mpc(0.5,u,previous,P,C);
record('ForcedQpFailureReported',d(1)==-99);
record('FallbackAmplitude',all(ref>=0)&all(ref<=P.tensionReferenceMax_N));
record('FallbackSlew',all(abs(ref-previous)<=C.mpcTensionRate_Nps*C.mpcTs+1e-8));
C.forceMpcFailure=false;
u(5)=0; [o,z]=advanced_controller_step(12,u,zeros(12,1),P,C);
record('StoppedCommandsReset',all(o(1:4)==0)&&all(z(1:2)==0));
checks=table(names,passed,'VariableNames',{'Check','Passed'});
folder=fileparts(mfilename('fullpath'));
writetable(checks,fullfile(folder,'..','04_验证与限制','算法数值检查.csv'));
assert(all(passed),'Algorithm numerical check failed');
fprintf('ALGORITHM_CHECKS_OK %d/%d\n',sum(passed),numel(passed));
function record(name,result),names(end+1,1)=name;passed(end+1,1)=logical(result);end
end
