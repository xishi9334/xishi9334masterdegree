function z=ramp09(t,P) % 将挂索后秒数转换成无量纲制动系数。
if P.riseMode==0,z=ones(size(t));return;end % 基准工况自起点起始终使用全力矩。
assert(P.riseTime_s>0); % 缓升时间必须大于零。
q=min(1,max(0,t./P.riseTime_s)); % 在指定时间内由零升至一，到达平台后保持。
if P.riseMode==1,z=q;else,z=q.^2.*(3-2*q);end % 线性按时间比例给定，三次S形的两端斜率均为零。
end % 返回两侧共用的时间律。
