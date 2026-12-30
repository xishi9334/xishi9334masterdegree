function [S,traces]=run_window()
% 可修改的作用时长与执行器响应对照。v1.8. 仅支持 0 2 5 6 四种模式。
old=pwd;cleanup=onCleanup(@()cd(old));cd(fileparts(mfilename('fullpath')));
P=planar_params;m='HaoPlanar_1t_v1_8';if ~isfile([m '.slx']),build_planar(P);end
B=P;L=.25;M=.02;F=L*M;B.lam=L;B.mu=F;
B.m=P.m*M;B.v0=P.v0*L;B.b=P.b*L;B.h=P.h*L;B.Iz=P.Iz*M*L^2;
B.Cr=P.Cr*M*L^2;B.Cy=P.Cy*M;B.Fmax=P.Fmax*F;
B.k=P.k*M;B.d=P.d*M;B.J=P.J*M;B.B=P.B*M;
B.limit=P.limit*F;B.fixed=P.fixed*F;B.diffLimit=P.diffLimit*F;
% mode, start, end, differential fraction, actuator tau, drum inertia factor
base=[0 0 6 1;2 0 6 1;6 0 6 0;6 0 6 1];
gate=[base;6 .05 6 1;6 .1 6 1;6 .2 6 1;6 .4 6 1;6 .8 6 1;6 1.2 6 1;6 0 .2 1;6 0 .5 1;6 0 1 1;6 0 1.5 1;6 0 2 1;6 0 2.5 1;6 0 6 .5;6 0 6 .25];
jobs=[];
for ic=[1.5 6;1.5 -6;1 4;0 0;1.5 4;1 6;1 -6;1 -4;1.5 -4]'
 g=gate;if ic(1)==0||ic(2)==-4||ic(1)==1&&ic(2)~=4||ic(1)==1.5&&ic(2)==4,g=base;end
 jobs=[jobs;repmat(ic',size(g,1),1) g repmat([.03 1],size(g,1),1)];
end
for tau=[.01 .06 .1 .2],jobs=[jobs;repmat([1.5 6],2,1) base(3:4,:) repmat([tau 1],2,1)];end
for f=[.5 2 4],jobs=[jobs;repmat([1.5 6],3,1) base([1 3 4],:) repmat([.03 f],3,1)];end
jobs=[jobs;1.5 6 6 0 6 1 .03 1]; % 最后一项是全尺寸回归
rows=cell(size(jobs,1),1);traces=rows;
for j=1:numel(rows)
 A=B;if j==numel(rows),A=P;end
 p=jobs(j,:);A.e=p(1)*A.lam;A.psi=deg2rad(p(2));A.mode=p(3);A.on=p(4);A.off=p(5);A.frac=p(6);A.tau=p(7);A.J=A.J*p(8);
 in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);
 out=sim(in);[a,V]=planar_measure(out,A);a.id=j;a.mass=A.m;a.on=A.on;a.off=A.off;a.frac=A.frac;a.tau=A.tau;a.Jfactor=p(8);
 [~,id]=max(max(V.TL_N(V.t_s<=.1),V.TR_N(V.t_s<=.1)));a.tFirst_s=V.t_s(id);
 a.avgBrake=trapz(V.t_s,(V.cmdL_Nm+V.cmdR_Nm)/2)/a.t_s;
 a.nearZero_ms=1000*sum(abs(V.TL_N-V.TR_N)<1e-6)*A.step;
 rows{j}=a;traces{j}=V(unique([1:4:height(V),height(V)]),:);
 fprintf('%d/%d mode%d off%.3f yaw%g [%g,%g] f%g t%g J%g  x%.3f y%.4f psi%.2f hit%.2f N\n',j,numel(rows),A.mode,A.e,p(2),p(4),p(5),p(6),p(7),p(8),a.x_m,a.y_m,a.yaw_deg,a.hit100_kN*1000)
 if mod(j,4)==0||j==numel(rows),S=vertcat(rows{1:j});writetable(S,'window.csv');end
end
save('window.mat','P','B','S','traces');
end
