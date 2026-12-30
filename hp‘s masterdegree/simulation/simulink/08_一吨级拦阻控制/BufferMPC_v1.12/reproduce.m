function reproduce(recompile)
% 重跑同一目录下的批次，会更新同名结果文件
if nargin==0,recompile=false;end
cd(fileparts(mfilename('fullpath')));
if recompile
 clear mex
 mex('-R2018a','-O','contact_mpc.c')
 mex('-R2018a','-O','-DSOFT_START','-output','soft_mpc','stop_mpc.c')
 mex('-R2018a','-O','buffer_mpc.c')
 mex('-R2018a','-O','-DMEAN_ONLY','-output','buffer_mean','buffer_mpc.c')
 mex('-R2018a','-O','-DFREE_ONSET','-output','buffer_unlocked','buffer_mpc.c')
 mex('-R2018a','-O','-DGATE_ONLY','-output','buffer_gate','buffer_mpc.c')
end
for k={'base','new','trade','replay','ablation','verify','scale'},run_buffer(k{1});end
end
