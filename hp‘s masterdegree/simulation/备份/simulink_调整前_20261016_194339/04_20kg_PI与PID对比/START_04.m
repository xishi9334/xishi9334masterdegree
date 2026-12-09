%% Open the independent 20 kg PI/PID models and load their parameters.
% Start here before clicking Run inside either model. All stages share P.
stageFolder=fileparts(mfilename('fullpath'));
addpath(stageFolder,'-begin');
cd(stageFolder);
P=em_arresting_20kg_params();
models=["EM_Arresting_PI_20kg","EM_Arresting_PID_20kg"];
for k=1:numel(models)
    expectedFile=fullfile(stageFolder,models(k)+'.slx');
    if bdIsLoaded(models(k))
        assert(strcmpi(get_param(models(k),'FileName'),expectedFile), ...
            'Save and close the same-named model opened from another folder first.');
    end
    open_system(expectedFile);
end
fprintf('已载入20 kg参数P。运行 run_compare_pi_pid_20kg 可生成对比曲线。\n');
