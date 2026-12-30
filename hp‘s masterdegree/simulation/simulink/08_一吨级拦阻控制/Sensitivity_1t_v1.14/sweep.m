function S=sweep(i)
% 四批可独立运行，1、2 为 50 m/s，3、4 为 60 m/s
v=50+10*(i>=3);
[M,T,D]=ndgrid([800 1200 1600],[20 15 10],[80 100 120]);
A=[M(:) T(:) D(:);1000 20 80;1100 20 80;1300 20 80;1400 20 80;1200 20 70;1400 20 70];
A=A(1+mod(i-1,2):2:end,:);N=size(A,1);
S=run_buffer(sprintf('grid%d',i),[repmat(v,N,1) A repmat([1.5 6 99 1],N,1)]);
end
