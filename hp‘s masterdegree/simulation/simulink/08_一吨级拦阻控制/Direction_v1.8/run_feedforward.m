function F=run_feedforward()
% 比较不依赖实时张力反馈的开环前馈与无制动短时响应
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
m='HaoPlanar_1t_v1_8'; P=planar_params;
B=P;L=.25;M=.02;F=L*M;B.lam=L;B.mu=F;
B.m=P.m*M;B.v0=P.v0*L;B.b=P.b*L;B.h=P.h*L;B.Iz=P.Iz*M*L^2;
B.Cr=P.Cr*M*L^2;B.Cy=P.Cy*M;B.Fmax=P.Fmax*F;
B.k=P.k*M;B.d=P.d*M;B.J=P.J*M;B.B=P.B*M;
B.limit=P.limit*F;B.fixed=P.fixed*F;B.diffLimit=P.diffLimit*F;
F=table;
for ic=[1.5 6;1.5 -6;1 4;0 0;1.5 4;1 6;1 -6;1 -4;1.5 -4]'
 for mode=[1 0]
  A=B;A.mode=mode;A.e=ic(1)*A.lam;A.psi=deg2rad(ic(2));
  if mode==0,A.fixed=0;A.endTime=.1;end
  in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);
  in=in.setModelParameter('StopTime',num2str(A.endTime));
  out=sim(in);[a,V]=planar_measure(out,A);
  [~,id]=max(max(V.TL_N(V.t_s<=.1),V.TR_N(V.t_s<=.1)));a.tFirst_s=V.t_s(id);
  a.avgBrake=trapz(V.t_s,(V.cmdL_Nm+V.cmdR_Nm)/2)/a.t_s;
  F=[F;a];writetable(F,'feedforward.csv');
  fprintf('%g %+g mode%d peak %.4f N x %.3f\n',ic(1),ic(2),mode,a.hit100_kN*1000,a.x_m)
 end
end
end
