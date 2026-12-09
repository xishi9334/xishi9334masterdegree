function info=START_06(action) % 一吨级初步模型的独立学习入口。
if nargin<1, action="open"; end % 默认打开模型，run执行三模式完整对照。
action=string(action); % 统一输入类型以检查操作名称。
assert(isscalar(action)&&any(action==["open","run"]),'操作支持open或run'); % 在执行前校验操作名称。
folder=fullfile(fileparts(mfilename('fullpath')),'02_模型与参数'); % 根据入口定位配套模型目录。
model='FullScale_Arresting_1t'; % 指定一吨级独立模型的名称。
if bdIsLoaded(model) % 对已打开模型先核对文件位置。
 assert(strcmpi(get_param(model,'FileName'),fullfile(folder,[model '.slx'])),'请先保存并关闭其他目录的一吨级模型副本'); % 避免静默复用其他文件夹副本。
end % 结束已打开模型核对。
cd(folder); addpath(folder,'-begin'); % 确保当前阶段函数优先解析。
open_system(fullfile(folder,[model '.slx'])); % 打开带中文部件备注的模型。
arresting_model_init(model,true); % 刷新一吨级独立工作区参数。
info=struct('stage',6,'model',model,'folder',folder); % 返回当前模型及目录，便于入口调用者核对。
if action=="run", info.metrics=run_fullscale_1t(); end % 按用户选择执行三模式完整仿真。
end % 结束入口函数。
