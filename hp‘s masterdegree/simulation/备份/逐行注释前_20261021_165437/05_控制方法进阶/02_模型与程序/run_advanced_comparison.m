function results=run_advanced_comparison()
folder=fileparts(mfilename('fullpath')); addpath(folder);
output=fullfile(folder,'..','03_对比结果'); if ~isfolder(output),mkdir(output);end
P=advanced_params(); C=advanced_control_config(P);
results=cell(6,1); metrics=cell(6,1);
for k=0:5
    C.method=k;
    fprintf('RUN_METHOD %d %s\n',k,C.labels(k+1));
    [results{k+1},metrics{k+1}]=simulate_advanced_control(P,C);
    assert(metrics{k+1}.Finite&&metrics{k+1}.NonnegativeTension&&metrics{k+1}.CurrentBounds&&metrics{k+1}.ReferenceBounds);
    fprintf('DONE %d stop=%.4f distance=%.3f peak=%.3f y=%.4f failures=%d\n', ...
        k,metrics{k+1}.StopTime_s,metrics{k+1}.StopDistance_m,metrics{k+1}.PeakTension_N, ...
        metrics{k+1}.StopLateral_m,metrics{k+1}.MpcFailures);
end
T=struct2table(vertcat(metrics{:})); writetable(T,fullfile(output,'六方法统一工况指标.csv'));
save(fullfile(output,'六方法完整结果.mat'),'P','C','results','metrics');
plot_advanced_results(results,C,output);
gain=table(C.forceGrid_N',C.lqrMaxRealPole',C.lqiMaxRealPole', ...
    VariableNames={'BrakingForce_N','LqrMaxRealPole','LqiMaxRealPole'});
writetable(gain,fullfile(output,'LQR_LQI设计工作点.csv'));
disp(T(:,{'Label','Stopped','StopDistance_m','PeakTension_N','StopLateral_m','MpcFailures'}));
write_advanced_report();
end
