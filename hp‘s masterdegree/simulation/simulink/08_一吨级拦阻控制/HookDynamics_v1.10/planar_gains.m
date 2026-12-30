function K=planar_gains(P,A)
% 在无偏航、无偏心轨迹上线性化，离散有限时域 LQR。
% 状态 y,vy,psi,r。输入 delta 为半张力差，单位 kN，实际对象含限幅及传动滞后。
dt=P.Ts; m=P.m; J=P.Iz; h=P.h;
t=(0:dt:A.time_s(end))'; V=interp1(A.time_s,[A.x_m A.v_mps A.tension_N],t);
F=P.Qend;K=zeros(numel(t),4);
for j=numel(t):-1:1
 x=V(j,1);v=V(j,2);T=V(j,3);l=hypot(x,P.b);
 k=2*T*x^2/l^3;f=2*T*x/l;d=2000*P.b/l;
 % 近似侧力 = -k*(y-h*psi)+d*delta，偏航力矩 = -h*(侧力+f*psi)
 Ac=[0 1 0 0;-k/m -P.Cy/m (h*k+P.Cy*v)/m 0;0 0 0 1;h*k/J 0 -h*(h*k+f)/J -P.Cr/J];
 B=dt*[0;d/m;0;-h*d/J]; D=eye(4)+dt*Ac;
 K(j,:)=(B'*F*D)/(dt*P.R+B'*F*B);
 F=dt*P.Q+D'*F*(D-B*K(j,:)); F=(F+F')/2;
end
end
