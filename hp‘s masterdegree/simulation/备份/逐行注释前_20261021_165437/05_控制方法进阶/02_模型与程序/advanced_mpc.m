function [command,diagnostic]=advanced_mpc(t,u,previous,P,C)
% Successive geometry scheduling, affine prediction, 2 tension references.
% QP hard constraints: reference amplitude and per-upper-tick rate.
% Shared dimensionless slack softens predicted tension, y and yaw bounds.
N=C.horizon; h=C.mpcTs; nx=8; nu=2;
x=[u(3)-P.initialCGX_m;u(5);u(4);u(6);u(7);u(8);u(1);u(2)];
F=eye(nx); G=zeros(nx,nu*N); affine=zeros(nx,1);
Phi=zeros(nx*N,nx); Gamma=zeros(nx*N,nu*N); offset=zeros(nx*N,1); target=zeros(nx*N,1);
Q=zeros(nx*N);
for j=1:N
    future=j*h;
    xn=x(1)+max(x(2)*future-0.5*P.nominalDeceleration_mps2*future^2,0);
    g=arrest_geometry([P.initialCGX_m+xn x(3) max(x(2)-P.nominalDeceleration_mps2*future,0) x(4:6)'],P);
    A=zeros(nx); B=zeros(nx,2); c=zeros(nx,1);
    A(1,2)=1; A(2,2)=-P.longitudinalViscous_Nspm/P.mass_kg;
    A(2,7:8)=g([5 7])/P.mass_kg;
    c(2)=-P.rollingResistanceCoeff*P.gravity_mps2;
    A(3,4)=1; A(4,4)=-P.lateralDamping_Nspm/P.mass_kg;
    A(4,7:8)=g([6 8])/P.mass_kg;
    A(5,6)=1; A(6,6)=-P.yawDamping_NmspRad/P.yawInertia_kgm2;
    rx=-P.hookBehindCG_m*cos(x(5)); ry=-P.hookBehindCG_m*sin(x(5));
    A(6,7:8)=(rx*g([6 8])-ry*g([5 7]))/P.yawInertia_kgm2;
    Fx=g([5 7])*x(7:8); Fy=g([6 8])*x(7:8);
    A(6,5)=P.hookBehindCG_m*(sin(x(5))*Fy+cos(x(5))*Fx)/P.yawInertia_kgm2;
    c(6)=-A(6,5)*x(5);
    A(7:8,7:8)=-eye(2)/C.tensionLag_s; B(7:8,:)=eye(2)/C.tensionLag_s;
    Z=expm([A B c;zeros(3,11)]*h);
    Ad=Z(1:nx,1:nx); Bd=Z(1:nx,nx+(1:nu)); cd=Z(1:nx,end);
    F=Ad*F; G=Ad*G; G(:,2*j-1:2*j)=G(:,2*j-1:2*j)+Bd; affine=Ad*affine+cd;
    rows=(j-1)*nx+(1:nx); Phi(rows,:)=F; Gamma(rows,:)=G; offset(rows)=affine;
    % Penalize departure from the verified lateral force guidance as well as
    % raw state error; this prevents a short horizon from over-correcting y.
    guide=[0 0 P.lateralPositionGain_Npm P.lateralVelocityGain_Nspm ...
        -P.yawAngleGain_NpRad -P.yawRateGain_NspRad g(6) g(8)];
    Q(rows,rows)=C.mpcQ+C.mpcGuidanceWeight*(guide'*guide);
    tr=min(t+future,P.targetStopTime_s);
    target(rows)=[P.initialSpeed_mps*tr-0.5*P.nominalDeceleration_mps2*tr^2; ...
        max(P.initialSpeed_mps-P.nominalDeceleration_mps2*tr,0);0;0;0;0;0;0];
end
Q(end-nx+1:end,end-nx+1:end)=C.mpcTerminalFactor*Q(end-nx+1:end,end-nx+1:end);
D=kron(eye(N)-diag(ones(N-1,1),-1),eye(2));
prev=zeros(2*N,1); prev(1:2)=previous;
H=2*(Gamma'*Q*Gamma+C.mpcInputWeight*eye(2*N)+C.mpcRateWeight*(D'*D));
f=2*(Gamma'*Q*(Phi*x+offset-target)-C.mpcRateWeight*D'*prev);
H=blkdiag((H+H')/2+1e-8*eye(2*N),2*C.mpcSlackWeight); f=[f;0];
rate=C.mpcTensionRate_Nps*h;
Aineq=[D zeros(2*N,1);-D zeros(2*N,1)]; bineq=[rate+prev;rate-prev];
% Normalize soft constraints so one common slack has a defined scale.
S=zeros(4,nx); S(1,7)=1/C.mpcPredictedTensionMax_N; S(2,8)=1/C.mpcPredictedTensionMax_N;
S(3,3)=1/C.mpcLateralSoftBound_m; S(4,5)=1/C.mpcYawSoftBound_rad;
select=kron(eye(N),S); SG=select*Gamma; sb=select*(Phi*x+offset);
Aineq=[Aineq;SG -ones(4*N,1);-SG -ones(4*N,1)];
bineq=[bineq;ones(4*N,1)-sb;ones(4*N,1)+sb];
lower=[zeros(2*N,1);0]; upper=[P.tensionReferenceMax_N*ones(2*N,1);inf];
clock=tic;
if C.forceMpcFailure
    solution=[]; flag=-99;
else
    [solution,~,flag]=quadprog(H,f,Aineq,bineq,[],[],lower,upper,[],C.qpOptions);
end
elapsed=1000*toc(clock); violation=0; slack=0;
if flag>0 && ~isempty(solution)
    violation=max([Aineq*solution-bineq;lower-solution;solution-upper;0]);
    if violation<=1e-5
        command=solution(1:2)'; slack=solution(end);
        diagnostic=[flag elapsed slack violation]; return
    end
    flag=-98;
end
% Explicit non-optimizing fallback; retains amplitude and slew constraints.
r=arrest_reference_manager([u(3) u(5)],P); g=arrest_geometry(u(3:8),P);
fy=-P.lateralPositionGain_Npm*u(4)-P.lateralVelocityGain_Nspm*u(6) ...
    +P.yawAngleGain_NpRad*u(7)+P.yawRateGain_NspRad*u(8);
a=arrest_tension_allocator([r(2) min(max(fy,-P.lateralForceMax_N),P.lateralForceMax_N) g(5:9) 2],P);
command=previous(:)'+min(max(a(1:2)-previous(:)',-rate),rate);
command=min(max(command,0),P.tensionReferenceMax_N);
diagnostic=[flag elapsed slack violation];
end
