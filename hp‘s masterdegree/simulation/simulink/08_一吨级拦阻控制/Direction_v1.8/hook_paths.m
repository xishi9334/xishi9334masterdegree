function [eL,uL,eR,uR,direction]=hook_paths(q,w,p)
% q=[重心前进距离,横移,偏航角]。w 是相应速度，正 y 为左。
b=p(1);h=p(2);y0=p(3);psi0=p(4);
si=sin(q(3));co=cos(q(3));
xh=q(1)+h*(cos(psi0)-co);yh=q(2)-h*si;
vxh=w(1)+h*si*w(3);vyh=w(2)-h*co*w(3);
dyL=b-yh;dyR=-b-yh;
L=max(1e-8,hypot(xh,dyL));R=max(1e-8,hypot(xh,dyR));
eL=L-abs(b-y0+h*sin(psi0));eR=R-abs(-b-y0+h*sin(psi0));
uL=(xh*vxh-dyL*vyh)/L;uR=(xh*vxh-dyR*vyh)/R;
direction=[-xh/L;dyL/L;-xh/R;dyR/R];
end
