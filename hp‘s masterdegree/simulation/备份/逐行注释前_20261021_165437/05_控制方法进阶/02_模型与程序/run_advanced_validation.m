function run_advanced_validation()
folder=fileparts(mfilename('fullpath'));addpath(folder);
validation=fullfile(folder,'..','04_验证与限制');
validate_advanced_controls();
files=dir(fullfile(folder,'*.m'));
for k=1:numel(files)
 issues=checkcode(fullfile(folder,files(k).name),'-id');
 assert(~any(strcmp({issues.id},'PARSE')),'MATLAB parse error');
end
P0=advanced_params(); C0=advanced_control_config(P0);
nominal=load(fullfile(folder,'..','03_对比结果','六方法完整结果.mat'),'metrics');
rows=cell(0,1); saved=cell(0,1);
for scenario=1:4
 P=P0; C=C0;
 if scenario==1
  name="镜像偏心"; P.initialLateralPosition_m=-P.initialLateralPosition_m;P.initialYaw_rad=-P.initialYaw_rad;
 elseif scenario==2
  name="质量与柔性参数变化";P.mass_kg=24;P.cableStiffness_Npm=1200;P.drumInertia_kgm2=0.0045;P.currentActuatorTimeConstant_s=0.045;
 elseif scenario==3
  name="恒定横向扰动力";P.externalLateralForce_N=0.5;
 else
  name="电流受限";P.currentCommandMax_A=0.15;
 end
 P=refreshGeometry(P);
 % Design gains stay at nominal values: these are robustness, not retuning runs.
 for method=0:5
  if scenario==4 && ~ismember(method,[0 5]),continue;end
  C.method=method;
  fprintf('VALIDATION %s method=%d\n',name,method);
  [d,M]=simulate_advanced_control(P,C);
  assert(M.Finite&&M.NonnegativeTension&&M.CurrentBounds&&M.ReferenceBounds,'Physical bound check failed');
  M.Scenario=name;rows{end+1,1}=M;saved{end+1,1}=d; %#ok<AGROW>
 end
end
T=struct2table(vertcat(rows{:}));writetable(T,fullfile(validation,'工况变化与受限能力.csv'));
save(fullfile(validation,'变化工况完整结果.mat'),'rows','saved','P0','C0');
% Numerical convergence: refine plant solver step, preserve controller clocks.
refine=cell(6,1);
for method=0:5
 P=P0;P.maxStep_s=P0.maxStep_s/2;C=C0;C.method=method;
 [~,M]=simulate_advanced_control(P,C); base=nominal.metrics{method+1};
 fields={'StopTime_s','StopDistance_m','PeakTension_N','StopLateral_m','PeakDeceleration_mps2'};
 delta=zeros(1,numel(fields));
 for j=1:numel(fields),delta(j)=abs(M.(fields{j})-base.(fields{j}));end
 refine{method+1}=struct('Method',method,'StopTimeAbs_s',delta(1),'StopDistanceAbs_m',delta(2), ...
  'PeakTensionAbs_N',delta(3),'StopLateralAbs_m',delta(4),'DecelerationAbs_mps2',delta(5));
 assert(delta(1)<=0.02&&delta(2)<=0.10&&delta(3)<=0.20&&delta(4)<=0.01&&delta(5)<=0.10, ...
  'Step refinement is not converged within declared tolerances');
end
writetable(struct2table(vertcat(refine{:})),fullfile(validation,'步长细化检查.csv'));
% Reflection symmetry is a physical sign and independent-controller check.
for method=0:5
 mirrored=rows{method+1};base=nominal.metrics{method+1};
 assert(abs(mirrored.StopDistance_m-base.StopDistance_m)<0.10);
 assert(abs(mirrored.StopLateral_m+base.StopLateral_m)<0.01);
end
fprintf('ADVANCED_VALIDATION_OK: 19 algorithm checks, 20 changed scenarios, 6 step-refined runs\n');
run_mpc_additional_checks();
plot_advanced_validation();
write_advanced_report();
close_system('Arresting_Advanced_Control',0);
end
function P=refreshGeometry(P)
P.initialCGX_m=P.hookBehindCG_m*cos(P.initialYaw_rad);
xh=P.initialCGX_m-P.hookBehindCG_m*cos(P.initialYaw_rad);
yh=P.initialLateralPosition_m-P.hookBehindCG_m*sin(P.initialYaw_rad);
P.cableRestLeft_m=hypot(xh-P.anchorX_m,yh-P.leftAnchorY_m);
P.cableRestRight_m=hypot(xh-P.anchorX_m,yh-P.rightAnchorY_m);
end
