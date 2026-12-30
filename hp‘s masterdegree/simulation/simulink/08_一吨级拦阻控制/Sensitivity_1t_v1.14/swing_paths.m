function [eL,uL,eR,uR,direction]=swing_paths(q,w,p,beta,db)
b=p(1);h=p(2);y0=p(3);psi0=p(4);arm=p(5);
si=sin(q(3));co=cos(q(3));sk=sin(q(3)+beta);ck=cos(q(3)+beta);
xh=q(1)+h*(cos(psi0)-co)+arm*(co-ck);
yh=q(2)-h*si+arm*(si-sk);
vxh=w(1)+(h-arm)*si*w(3)+arm*sk*(w(3)+db);
vyh=w(2)-(h-arm)*co*w(3)-arm*ck*(w(3)+db);
dyL=b-yh;dyR=-b-yh;
L=max(1e-8,hypot(xh,dyL));R=max(1e-8,hypot(xh,dyR));
eL=L-abs(b-y0+h*sin(psi0));eR=R-abs(-b-y0+h*sin(psi0));
uL=(xh*vxh-dyL*vyh)/L;uR=(xh*vxh-dyR*vyh)/R;
direction=[-xh/L;dyL/L;-xh/R;dyR/R];
end
