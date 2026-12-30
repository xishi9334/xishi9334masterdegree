function [M,R]=measure_hao(out,P)
% 单独读取各端口的实际记录，离散控制量按上一采样保持。
R=table(out.tout(:),'VariableNames',{'t'});
ports={'x','v','decel','lengthChange','u','TL','TR','qL','qR','omegaL','omegaR','ML','MR','Tref','cmdL','cmdR'};
for j=1:numel(ports)
 name=ports{j};z=out.logsout.get(name).Values;
 if isequal(z.Time(:),R.t)
    R.(name)=z.Data(:);
 else
    R.(name)=interp1(z.Time(:),z.Data(:),R.t,'previous','extrap');
 end
end
i=find(R.v<=0,1);stopped=~isempty(i);
if stopped
 R=R(1:i,:);f=R.v(i-1)/(R.v(i-1)-R.v(i));
 R{i,:}=R{i-1,:}+f*(R{i,:}-R{i-1,:});R.v(i)=0;
end
t=R.t;R.gLong=R.decel/P.g;
R.brake_kW_L=R.ML.*R.omegaL/1000;R.brake_kW_R=R.MR.*R.omegaR/1000;
E0=P.m*P.v0^2/2;
K=.5*P.m*R.v.^2+.5*P.J*(R.omegaL.^2+R.omegaR.^2);
U=0;Q=0;
for s='LR'
 e=R.lengthChange-R.(['q' s]);rate=R.u-P.r*R.(['omega' s]);
 U=U+.5*P.k*max(0,e).^2;
 Q=Q+(R.(['T' s])-P.k*max(0,e)).*rate;
end
R.brake_kJ_L=cumtrapz(t,R.brake_kW_L);R.brake_kJ_R=cumtrapz(t,R.brake_kW_R);
R.drag_kJ=cumtrapz(t,P.B*(R.omegaL.^2+R.omegaR.^2)/1000);
R.cableDiss_kJ=cumtrapz(t,Q/1000);
R.cableStored_kJ=U/1000;
R.kinetic_kJ=K/1000;
R.driveLoss_kJ=(1/P.eta-1)*(R.brake_kJ_L+R.brake_kJ_R);
R.residual_kJ=E0/1000-R.kinetic_kJ-R.cableStored_kJ-R.brake_kJ_L-R.brake_kJ_R-R.driveLoss_kJ-R.drag_kJ-R.cableDiss_kJ;
idx=t<=min(t(end),P.ref(end,1));
err2=((R.TL-R.Tref).^2+(R.TR-R.Tref).^2)/2;
rmse=sqrt(trapz(t(idx),err2(idx))/t(find(idx,1,'last')));
[peak,k]=max(R.gLong);
M=table(P.mode,P.step,P.gainR,stopped,t(end),R.x(end),R.v(end),peak,t(k),max(R.TL),max(R.TR),rmse,...
 max(R.ML),max(R.MR),max(R.omegaL)*30/pi,max(R.omegaR)*30/pi,max(R.brake_kW_L),max(R.brake_kW_R),...
 R.brake_kJ_L(end),R.brake_kJ_R(end),R.qL(end),R.qR(end),max(abs(R.residual_kJ))*1000/E0*100,...
 'VariableNames',{'mode','step_s','gainR','stopped','end_s','x_m','vEnd_mps','peak_g','tPeak_s','TL_N','TR_N','rmse_N',...
 'ML_Nm','MR_Nm','rpmL','rpmR','peakL_kW','peakR_kW','EL_kJ','ER_kJ','qL_m','qR_m','maxEnergyErr_pct'});
end
