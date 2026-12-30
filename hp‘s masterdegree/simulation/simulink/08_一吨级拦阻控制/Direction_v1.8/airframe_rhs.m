function [acc,groundLoss]=airframe_rhs(TL,TR,q,w,n,p)
% 钩点合力、轮胎侧向阻尼和偏航阻尼。未引入方向舵和独立的偏航执行器。
m=p(1);J=p(2);h=p(3);Cy=p(4);Cr=p(5);cap=p(6);
si=sin(q(3));co=cos(q(3));
Fx=TL*n(1)+TR*n(3);Fy=TL*n(2)+TR*n(4);
vside=-w(1)*si+w(2)*co;
Ft=-min(cap,max(-cap,Cy*vside));
Mz=h*(si*Fx-co*Fy)-Cr*w(3);
acc=[(Fx-si*Ft)/m;(Fy+co*Ft)/m;Mz/J];
groundLoss=-Ft*vside+Cr*w(3)^2;
end
