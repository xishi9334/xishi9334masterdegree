function reproduce
% 在本目录重跑全部工况，会更新同名结果文件。请先另存自己的试算结果。
cd(fileparts(mfilename('fullpath')));
if ~isfile('contact_mpc.mexw64'),mex('-R2018a','-O','contact_mpc.c');end
if ~isfile('symmetric_mpc.mexw64'),mex('-R2018a','-O','-DMEAN_ONLY','-output','symmetric_mpc','contact_mpc.c');end
if ~isfile('soft_mpc.mexw64'),mex('-R2018a','-O','-DSOFT_START','-output','soft_mpc','stop_mpc.c');end
for k={'main','search','refine','bounds','scale','verify'},run_contact(k{1});end
for k={'edge','symmetric','equalrate'},run_edge(k{1});end
run_boundary('boundary');matched('main');matched('best');run_check('check');
disp('结果已更新，使用 Python 运行 summarize.py 即可重建对比页。');
end
