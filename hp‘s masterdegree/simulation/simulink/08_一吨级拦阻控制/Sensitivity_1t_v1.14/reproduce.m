function reproduce(compile)
% 重算全部批次会刷新同名数据，修改过的数据请先备份
cd(fileparts(mfilename('fullpath')));
if nargin>0 && compile
 clear mex
 mex('-R2018a','-O','buffer_mpc.c');
end
for i=1:4,sweep(i);end
for i=1:4,check_cases(i);end
run_buffer('seeds',[60 1400 20 80 1.5 6 295 1;60 1600 20 80 1.5 6 295 1;60 1400 20 80 1.5 6 831 1;60 1600 20 80 1.5 6 831 1;60 1600 20 80 1.5 6 99 2]);
end
