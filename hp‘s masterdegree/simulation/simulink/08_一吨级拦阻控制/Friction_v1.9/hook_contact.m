function [TL,TR,vs,theta,cap]=hook_contact(eL,uL,eR,uR,n,qL,wL,qR,wR,s,p)
% s>0 表示绳索由右向左穿过钩。输入 wL,wR 为卷筒放索线速度。
% 共享一根无质量绳。左右同 k、d，静动摩擦相同。负系数只用于旧版锁死回归。
k=p(1);d=p(2);mu=p(3);
theta=acos(max(-1,min(1,-(n(1)*n(3)+n(2)*n(4)))));
a=eL-qL-s; b=eR-qR+s;
L=k*a+d*(uL-wL); R=k*b+d*(uR-wR);
vs=0; TL=0; TR=0; cap=0;
if mu<0
    if a>0,TL=max(0,L);end
    if b>0,TR=max(0,R);end
    cap=TL+TR;return
end
% 整索松弛时不传力。总伸长与穿钩滑移无关。
S=L+R;
if min(a,b)<-1e-10 || a+b<=0 || S<=0
    % 失张时不冻结两侧材料分配。用零张力差的松弛解消除虚假压缩。
    vs=(L-R)/(2*d);
    return
end
cap=S*tanh(.5*mu*theta);
D=L-R;
if abs(D)<=cap
    TL=L; TR=R;
else
    lim=sign(D)*cap;
    vs=(D-lim)/(2*d);
    TL=.5*(S+lim); TR=.5*(S-lim);
end
end
