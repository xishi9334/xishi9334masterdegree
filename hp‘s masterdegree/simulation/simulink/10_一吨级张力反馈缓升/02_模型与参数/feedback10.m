function z=feedback10(u,P) % 接收时钟、本侧滤波张力和再次低通的张力。
t=u(1); % 获取挂索后秒数，避免将向量整体送给时间函数。
if P.riseMode~=3,z=ramp09(t,P);return;end % 旧三组使用完全相同的第09阶段开环曲线。
q=min(1,max(0,t/P.riseTime_s)); % 将时间限制在缓升区间。
feed=P.constantBrake_Nm*q^2*(3-2*q); % 用三次S形生成前馈力矩，单位N·m。
target=feed*P.speedRatio/(P.transmissionEfficiency*P.drumRadius_m); % 由准静态平衡计算张力参考，不将其作为真实索力施加。
rate=(u(2)-u(3))/P.fbLag; % 对测得张力做带限微分，估计N/s。
gain=1+min(1,max(0,rate/P.fbSlope)); % 张力上升越快，增益越高，范围为1至2。
correction=gain*(P.fbKp*(u(2)-target)+P.fbKd*rate); % 张力偏高或快速上升时减矩，下降时允许恢复。
command=max(0,min(P.fbMax,feed-correction)); % 保持被动制动，不允许输出驱动转矩。
z=command/P.constantBrake_Nm; % 与后级平台值相乘，得到折算到卷筒的实际阻力矩。
end % 完成单侧实时反馈计算。
