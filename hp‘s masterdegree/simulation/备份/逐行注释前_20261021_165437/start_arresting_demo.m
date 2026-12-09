function info = start_arresting_demo(stage, action)
%START_ARRESTING_DEMO Open or run one self-contained learning stage.
%   start_arresting_demo(1)        opens the 20 kg constant-current model.
%   start_arresting_demo(2)        opens both paper PI/PID models.
%   start_arresting_demo(3)        opens the detailed dual-brake model.
%   start_arresting_demo(4)        opens both adapted 20 kg PI/PID models.
%   start_arresting_demo(1,"run")  simulates and plots stage 1.
%   start_arresting_demo(2,"run")  compares PI and PID on the same plant.
%   start_arresting_demo(3,"run")  compares all three detailed control modes.
%   start_arresting_demo(4,"run")  compares PI/PID for 20 kg, 20 m/s.
%   start_arresting_demo(2,"baseline") runs only the paper PI baseline.
% Original SLX files are not rebuilt or saved by this entry point.

packageFolder = fileparts(mfilename("fullpath"));
if nargin < 1 || isempty(stage)
    stage = menu("选择学习阶段", ...
        "01 恒流动力学入门（20 kg、20 m/s）", ...
        "02 论文PI与PID对比（24000 kg、80 m/s）", ...
        "03 双侧张力与主动纠偏（20 kg、20 m/s）", ...
        "04 20kg版PI与PID对比（20 kg、20 m/s）", ...
        "05 控制方法进阶（平滑PI、调度PI、LQR、LQI、MPC）");
    if stage == 0
        info = struct();
        return
    end
end
if nargin < 2
    action = "open";
end
validateattributes(stage, {'numeric'}, {'scalar','integer','>=',1,'<=',5});
action = string(action);
if ~isscalar(action) || ~any(action == ["open","run","baseline"])
    error("Arresting:UnknownAction", "操作只支持 open、run、baseline。");
end
if action == "baseline" && stage ~= 2
    error("Arresting:BaselineStage", "baseline 操作只用于第二阶段论文PI模型。");
end

if stage == 5
    advancedFolder=fullfile(packageFolder,"05_控制方法进阶");
    addpath(advancedFolder,'-begin');
    advancedAction=action;
    if action == "run", advancedAction="compare"; end
    info=start_advanced_control(2,advancedAction);
    return
end

stageFolders = ["01_恒流动力学入门","02_论文PI与PID对比", ...
    "03_双侧张力与纠偏","04_20kg_PI与PID对比"];
modelGroups = {{'ConstCurrent_Arrest_20kg'}, ...
    {'EM_Arresting_Prelim','EM_Arresting_PID'}, ...
    {'Detailed_Dual_Brake_Arresting'}, ...
    {'EM_Arresting_PI_20kg','EM_Arresting_PID_20kg'}};
parameterFunctions = ["const_current_arrest_params","em_arresting_params", ...
    "detailed_arresting_params","em_arresting_20kg_params"];
runScripts = ["run_const_current_arrest_20kg.m","run_compare_pi_pid.m", ...
    "run_detailed_arresting_comparison.m","run_compare_pi_pid_20kg.m"];
stageRoot = fullfile(packageFolder,stageFolders(stage));
stageFolder = fullfile(stageRoot,"02_模型与参数");

% Do not silently reuse a same-named model opened from the source archive.
for k = 1:numel(modelGroups{stage})
    model = modelGroups{stage}{k};
    if bdIsLoaded(model)
        loadedFile = get_param(model,"FileName");
        expectedFile = fullfile(stageFolder,model + ".slx");
        if ~strcmpi(char(loadedFile),char(expectedFile))
            error("Arresting:DifferentModelCopy", ...
                "同名模型已从其他目录打开：%s。请先保存并关闭该模型，再运行此入口。",loadedFile);
        end
    end
end

% Stay in the selected folder so subsequent editor runs resolve locally.
% This is a folder collection, not a MATLAB Project; no recursive path setup.
addpath(packageFolder,'-begin');
addpath(stageFolder,'-begin');
cd(stageFolder);
rehash path;
expectedParameterFile = fullfile(stageFolder,parameterFunctions(stage) + ".m");
if ~strcmpi(which(parameterFunctions(stage)),char(expectedParameterFile))
    error("Arresting:ParameterPath", "参数函数没有解析到当前阶段目录。");
end
assignin('base','P',feval(parameterFunctions(stage)));
fprintf("\n当前学习阶段：%s\n",stageFolders(stage));
fprintf("参数入口：%s.m\n",parameterFunctions(stage));
fprintf("说明：%s\n",fullfile(stageRoot,"01_原理与操作说明","00_本阶段学习步骤.md"));

if action == "open"
    fprintf("已重新载入本阶段参数P。修改参数文件后，请再次运行本阶段START入口。\n");
    fprintf("不同阶段共用变量名P，切换后请通过对应入口重新运行，不要直接混用。\n");
    for k = 1:numel(modelGroups{stage})
        open_system(fullfile(stageFolder,modelGroups{stage}{k} + ".slx"));
    end
else
    if action == "baseline"
        run(fullfile(stageFolder,"run_em_arresting.m"));
    else
        run(fullfile(stageFolder,runScripts(stage)));
    end
    fprintf("\n本次曲线和MAT数据：%s\n",fullfile(stageRoot,"03_结果与分析"));
end
info = struct('Stage',stage,'Folder',stageFolder, ...
    'ParameterFile',expectedParameterFile,'ResultsFolder',fullfile(stageRoot,"03_结果与分析"));
end
