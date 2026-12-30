function S=check_cases(i)
% 验证候选方案。每一条差动控制立即跟随一次取消差动的平均力矩回放。
configs=[50 1200 15 80;60 1600 20 80;60 1200 20 100;60 1400 20 80];
ic=[1.5 6;1.5 4;1 6;1 4];
A=[repmat(configs(i,:),4,1) ic repmat([99 1],4,1)];
A=repelem(A,2,1);A(2:2:end,8)=0;
S=run_buffer(sprintf('check%d',i),A);
end
