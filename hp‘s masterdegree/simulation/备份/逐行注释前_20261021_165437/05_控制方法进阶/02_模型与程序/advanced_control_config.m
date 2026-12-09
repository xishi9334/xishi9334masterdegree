function C=advanced_control_config(P)
% Six selectable algorithms on the same nonlinear Simulink physical plant.
C.method=0;
C.labels=["固定前馈PI","平滑参考PI","增益调度PI","调度LQR纠偏","调度LQI纠偏","约束MPC"];
C.Ts=P.controllerSampleTime_s;
C.referenceRate_Nps=80;
C.gainSpeedBreakpoints=[0 30 100 200];
C.kpScale=[0.8 0.9 1.1 1.3]; C.kiScale=[0.7 0.8 1.0 1.1];
C.gainAngleBreakpoints=[0 0.25 0.65 1];
C.angleScale=[0.65 0.8 1 1];
C.forceGrid_N=[5 15 25 40 55 75];
C.lqrQ=diag([25 12 15 2]); C.lqrR=0.12;
C.lqiQ=diag([25 12 15 2 0.3]);
C.Klqr=zeros(numel(C.forceGrid_N),4);
C.Klqi=zeros(numel(C.forceGrid_N),5);
C.lqrMaxRealPole=zeros(size(C.forceGrid_N));
C.lqiMaxRealPole=C.lqrMaxRealPole;
for k=1:numel(C.forceGrid_N)
    A=[0 1 0 0;0 -P.lateralDamping_Nspm/P.mass_kg 0 0; ...
       0 0 0 1;0 0 -P.hookBehindCG_m*C.forceGrid_N(k)/P.yawInertia_kgm2 -P.yawDamping_NmspRad/P.yawInertia_kgm2];
    B=[0;1/P.mass_kg;0;-P.hookBehindCG_m/P.yawInertia_kgm2];
    assert(rank(ctrb(A,B))==4,'Lateral model is not controllable');
    [C.Klqr(k,:),~,poles]=lqr(A,B,C.lqrQ,C.lqrR);
    C.lqrMaxRealPole(k)=max(real(poles));
    sys=ss(A,B,[1 0 0 0],0);
    [C.Klqi(k,:),~,poles]=lqi(sys,C.lqiQ,C.lqrR);
    C.lqiMaxRealPole(k)=max(real(poles));
end
assert(all(C.lqrMaxRealPole<0)&&all(C.lqiMaxRealPole<0));
C.lateralIntegralMax_ms=0.5;
C.lateralIntegralLeak_pS=0.05;
C.mpcTs=0.05; C.horizon=30;
C.tensionLag_s=0.12; % Prediction approximation, not identified hardware data.
C.mpcQ=diag([0.4 7 20 8 8 1 0.002 0.002]);
C.mpcGuidanceWeight=5;
C.mpcInputWeight=0.002; C.mpcRateWeight=0.08;
C.mpcTerminalFactor=4;
C.mpcTensionRate_Nps=C.referenceRate_Nps;
C.mpcPredictedTensionMax_N=50;
C.mpcLateralSoftBound_m=1.2;
C.mpcYawSoftBound_rad=deg2rad(20);
C.mpcSlackWeight=1e5;
C.forceMpcFailure=false;
C.qpOptions=optimoptions('quadprog','Display','off','Algorithm','interior-point-convex', ...
    'ConstraintTolerance',1e-7,'OptimalityTolerance',1e-6,'MaxIterations',100);
C.scheduledInner=true;
end
