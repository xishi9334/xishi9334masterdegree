function [acc,loss,ddbeta]=swing_rhs(TL,TR,q,w,n,p,beta,db)
% 机身与钩体用相对角 beta 和绝对机头角 psi 表示。质量和重心不随横摆改变。
m=p(1);J=p(2);h=p(3);Cy=p(4);Cr=p(5);cap=p(6);
arm=p(7);Jh=p(8);K=p(9);C=p(10);
si=sin(q(3));co=cos(q(3));
Fx=TL*n(1)+TR*n(3);Fy=TL*n(2)+TR*n(4);
vside=-w(1)*si+w(2)*co;
Ft=-min(cap,max(-cap,Cy*vside));
Munit=si*Fx-co*Fy;
loss=-Ft*vside+Cr*w(3)^2;
if p(11)>0
    reaction=K*beta+C*db;
    yawAcc=((h-arm)*Munit+reaction-Cr*w(3))/(J-Jh);
    Mtip=arm*(sin(q(3)+beta)*Fx-cos(q(3)+beta)*Fy);
    ddbeta=(Mtip-reaction)/Jh-yawAcc;
    loss=loss+C*db^2;
else
    yawAcc=(h*Munit-Cr*w(3))/J;ddbeta=0;
end
acc=[(Fx-si*Ft)/m;(Fy+co*Ft)/m;yawAcc];
end
