function run_mpc_additional_checks()
% Prediction mismatch and integrated solver failure, separate from nominal.
folder=fileparts(mfilename('fullpath')); addpath(folder);
P=advanced_params(); C=advanced_control_config(P); C.method=5;
rows=cell(3,1); data=cell(3,1);
for k=1:3
 config=C;
 if k==1,config.tensionLag_s=0.06;scenario="预测内环滞后0.06s";
 elseif k==2,config.tensionLag_s=0.24;scenario="预测内环滞后0.24s";
 else,config.forceMpcFailure=true;scenario="强制QP失败与回退";end
 [data{k},M]=simulate_advanced_control(P,config);M.Scenario=scenario;
 assert(M.Finite&&M.ReferenceBounds&&M.CurrentBounds&&M.NonnegativeTension);
 if k==3
  assert(M.MpcFailures==M.MpcSolves&&M.MpcFailures>0,'Failure not reported');
  assert(M.PeakReferenceRate_Nps<=config.referenceRate_Nps+1e-5);
 end
 rows{k}=M;
end
output=fullfile(folder,'..','04_验证与限制');
writetable(struct2table(vertcat(rows{:})),fullfile(output,'MPC预测误差与失败回退.csv'));
save(fullfile(output,'MPC附加检查完整结果.mat'),'rows','data');
fprintf('MPC_ADDITIONAL_CHECKS_OK 3 scenarios\n');
end
