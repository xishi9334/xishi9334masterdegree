function [d,c,Tmean,mem]=allocate_v16(t,q,v,K,a,T0,ff,prev)
% q=[x y psi], v=[vx vy r]。d 为目标半张力差，c 为共同前馈转矩。
dt=a(1); lim=a(3); scale=a(10); dmax=a(11);
% 1. 初始条件调度。左偏左航时难度相加，镜像得到同样的调度量。
u=unit((abs(a(12)+.2*rad2deg(a(13)))-1.5)/1.2);
A=a(14:41);B=a(42:69);C=a(70:97);
if u<.58,w=A+u/.58*(B-A);else,w=B+(u-.58)/.42*(C-B);end
% 偏心与偏航异号时，对大偏心挂索单独加入缓冲调度。
blend=opposite_mix(a);
w=w+blend*(a(98:125)-w);
% 2. 逐渐过渡到原 TVLQR 末段反馈。w(23) 固定为零，保留回中目标。
f=unit((t-.38)/.6);g=unit((t-1.2)/.65);
gain=(1-f)*w(1:4)+f*((1-g)*w([5 5 8 9])+g);
target=-1000*(K(1:4).*gain)*[q(2);v(2);q(3);v(3)];
% 3. 差动指令渐入，在偏航角过零前后暂时收窄允许范围，再限制变化率。
cap=min(dmax,T0)*unit((t-w(19))/w(6));
cap=cap*(1-w(20)*unit((t-w(28))/w(26))*unit((w(28)+w(26)+w(27)-t)/w(27)));
cap=cap*(1-w(24)*unit((t-1)/.95)*unit((3.2-t)/.9));
step=dt*dmax/w(7);mem=prev+min(step,max(-step,min(cap,max(-cap,target))-prev));
d=mem;
% 4. 调整共同转矩。中段降低共同力矩，后段按位置、速度偏差补偿制动。
late=unit((t-1.38)/.45)*unit((3.38-t)/.35);
boost=w(10)*unit((.20-t)/.08)*unit((t-.038)/.04)-w(11)*unit((t-.54)/.26)*unit((1.52-t)/.37)...
 +w(12)*unit((t-1.10)/.35)*unit((2.12-t)/.45)+w(13)*late+w(14)*unit((t-2.1)/.5)*unit((3.4-t)/.4);
c=ff+boost-w(15)*unit((.32-t)/.12)*unit(t/.08)+w(18)*unit((t-.31)/.12)*unit((.75-t)/.23);
dx=q(1)-K(5);dv=v(1)-K(6);
c=c+min(200,max(-160,w(21)*(dv+.65*dx)))*unit((t-1.20)/.38)*unit((3.3-t)/.6);
% 5. 在左右共同转矩与差动转矩间分配余量，输出后仍受 PID 和物理限幅约束。
margin=w(16)+(w(22)-w(16))*unit((t-.6)/.65);
h=scale*abs(d);c=min(lim-h,max(h,c));
c=c-w(17)*max(0,c+h-lim+margin);
shift=w(25)*unit((t-1.04)/.50)*min(h,max(0,ff+boost-c));
d=d-sign(d)*shift/scale;c=c+shift;
Tmean=max(abs(d),T0+(c-ff)/scale);
end
function y=unit(x)
y=min(1,max(0,x));
end
