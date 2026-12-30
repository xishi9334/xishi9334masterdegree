load('preOpp.mat');
P=planar_params;m='HaoPlanar_1t_v1_6';
load_system(m);W=get_param(m,'ModelWorkspace');assignin(W,'P',P);save_system(m);
for j=find(S.mode==4 & S.offset_m.*S.yaw0_deg<0 & abs(S.offset_m)>.7)'
 A=P;A.e=S.offset_m(j);A.psi=deg2rad(S.yaw0_deg(j));A.mode=4;
 in=Simulink.SimulationInput(m);in=in.setVariable('P',A,'Workspace',m);
 out=sim(in);[a,V]=planar_measure(out,A);
 a.id=j;a.Cy=A.Cy;a.group=S.group(j);S(j,:)=a;
 traces{j}=V(unique([1:round(A.Ts/A.step):height(V),height(V)]),:);
 disp(a)
end
assert(all(S.crossed))
writetable(S,'results/summary.csv');save('results/runs.mat','S','traces','P');
analysis16(S,traces,'results');
[M,Z]=one_case(1.5,6,4);assert(abs(M.y_m-S.y_m(2))<1e-8);
disp('DONE')
