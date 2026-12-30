function [TL,TR,vs,theta,cap,TdL,TdR,dz,diag]=axial_chain(eL,uL,eR,uR,n,qL,wL,qR,wR,s,p,z)
% 轴向集中质量链。第 1 段接卷筒，第 N 段接钩。左右各预留 7 个内部节点。
% z(1:14) 为轴向位移，z(15:28) 为对应速度。N=1 无内部节点。
N=int32(p(1));k=p(2)*double(N);d=p(3)*double(N);
L0=p(8)-p(9)+p(10)*sin(p(11));R0=2*p(8)-L0;
kL=k;kR=k;
if p(12)>0,kL=k*p(8)/L0;kR=k*p(8)/R0;end
mL=p(7)*L0/double(N);mR=p(7)*R0/double(N);
theta=acos(max(-1,min(1,-(n(1)*n(3)+n(2)*n(4)))));
dz=zeros(28,1);tens=zeros(8,2);U=0;W=0;
% 位移、速度边界从筒端向钩端排列。压缩段不传力。
x=qL;y=qR;v=wL;w=wR;
for i=1:7
    if i<N
        ext=z(i)-x;du=z(i+14)-v;
        [tens(i,1),E,P]=link(ext,du,kL,d);
        U=U+E+.5*mL*z(i+14)^2;W=W+P;
        ext=z(i+7)-y;du=z(i+21)-w;
        [tens(i,2),E,P]=link(ext,du,kR,d);
        U=U+E+.5*mR*z(i+21)^2;W=W+P;
        x=z(i);y=z(i+7);v=z(i+14);w=z(i+21);
    end
end
% 钩侧两段由穿钩速度耦合。静摩擦先判断，滑动时隐式求解速度与摩擦系数。
a=eL-s-x;b=eR+s-y;
L=kL*a+d*(uL-v);R=kR*b+d*(uR-w);
[TL,TR,vs,cap,mu]=sliding(L,R,a,b,theta,d,p(4),p(5),p(6));
tens(N,1)=TL;tens(N,2)=TR;
TdL=tens(1,1);TdR=tens(1,2);
for i=1:7
    if i<N
        dz(i)=z(i+14);dz(i+7)=z(i+21);
        dz(i+14)=(tens(i+1,1)-tens(i,1))/mL;
        dz(i+21)=(tens(i+1,2)-tens(i,2))/mR;
    end
end
U=U+.5*(kL*max(0,a)^2+kR*max(0,b)^2);
W=W+(TL-kL*max(a,0))*(uL-v-vs)+(TR-kR*max(b,0))*(uR-w+vs);
diag=[mu;U;W;max(max(tens));min(a,b);min(W,0)];
end
function [T,E,P]=link(ext,du,k,d)
f=k*max(ext,0);T=0;
if ext>0,T=max(0,f+d*du);end
E=.5*f*max(0,ext);P=(T-f)*du;
end
function [TL,TR,vs,cap,mu]=sliding(L,R,a,b,theta,d,mus,mud,vS)
S=L+R;D=L-R;mu=mus;TL=0;TR=0;vs=0;cap=0;
if min(a,b)<-1e-10 || a+b<=0 || S<=0
    vs=D/(2*d);return
end
cap=S*tanh(.5*mus*theta);
if abs(D)<=cap
    TL=L;TR=R;return
end
if mus>mud
    lo=0;hi=abs(D)/(2*d);
    for j=1:30
        mid=.5*(lo+hi);
        m=mud+(mus-mud)*exp(-mid/vS);
        if 2*d*mid+S*tanh(.5*m*theta)<abs(D),lo=mid;else,hi=mid;end
    end
    mu=mud+(mus-mud)*exp(-.5*(lo+hi)/vS);
    cap=S*tanh(.5*mu*theta);
end
diff=sign(D)*cap;vs=(D-diff)/(2*d);
TL=.5*(S+diff);TR=.5*(S-diff);
end
