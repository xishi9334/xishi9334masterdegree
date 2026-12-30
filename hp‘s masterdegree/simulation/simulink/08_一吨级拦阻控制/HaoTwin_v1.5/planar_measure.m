function [M,Z]=planar_measure(out,P)
t=out.tout(:);
V=table(t);ports={'pose','rates','acc','groundLoss','TL','TR','eL','eR','uL','uR','qL','qR','omegaL','omegaR','ML','MR','Tref','delta','cmdL','cmdR'};
for j=1:numel(ports)
 name=ports{j};z=out.logsout.get(name).Values;
 vals=squeeze(z.Data);if size(vals,1)~=numel(z.Time),vals=vals';end
 if ~isequal(z.Time(:),t),vals=interp1(z.Time(:),vals,t,'previous','extrap');end
 V.(name)=vals;
end
i=find(V.rates(:,1)<=0,1);stopped=~isempty(i);
if stopped
 V=V(1:i,:);f=V.rates(i-1,1)/(V.rates(i-1,1)-V.rates(i,1));
 V{i,:}=V{i-1,:}+f*(V{i,:}-V{i-1,:});V.rates(i,1)=0;
end
t=V.t;x=V.pose(:,1);y=V.pose(:,2);psi=rad2deg(V.pose(:,3));vy=V.rates(:,2);r=rad2deg(V.rates(:,3));
TL=V.TL;TR=V.TR;dg=-V.acc(:,1)/P.g;
E0=.5*P.m*P.v0^2;
E=.5*P.m*sum(V.rates(:,1:2).^2,2)+.5*P.Iz*V.rates(:,3).^2;
W=V.groundLoss;
for s='LR'
 e=max(V.(['e' s])-V.(['q' s]),0);omega=V.(['omega' s]);u=V.(['u' s])-P.r*omega;
 E=E+.5*P.k*e.^2+.5*P.J*omega.^2;
 W=W+(V.(['T' s])-P.k*e).*u+P.B*omega.^2+V.(['M' s]).*omega/P.eta;
end
enErr=max(abs(E+cumtrapz(t,W)-E0))/E0*100;
sat=V.cmdL>=P.limit-1e-7|V.cmdR>=P.limit-1e-7;
M=table(P.e,rad2deg(P.psi),P.mode,P.step,stopped,t(end),x(end),y(end),psi(end),vy(end),r(end),...
 max(abs(y)),max(abs(y-P.e)),max(abs(psi)),sqrt(trapz(t,y.^2)/t(end)),sqrt(trapz(t,psi.^2)/t(end)),...
 max(TL),max(TR),max(abs(TL-TR)),max(dg),max(abs(V.acc(:,2)))/P.g,...
 max(abs(V.delta)),trapz(t,double(sat))/t(end)*100,enErr, ...
 'VariableNames',{'offset_m','yaw0_deg','mode','step_s','crossed','t_s','x_m','y_m','yaw_deg','vy_mps','yawRate_dps',...
 'peakAbsY_m','peakTravelY_m','peakYaw_deg','rmsY_m','rmsYaw_deg','peakL_N','peakR_N','maxDiff_N','long_g','lat_g','maxHalfDiffRef_N','sat_pct','energyErr_pct'});
Z=table(t,x,y,psi,V.rates(:,1),vy,r,TL,TR,V.Tref+V.delta,V.Tref-V.delta,V.ML,V.MR,dg,V.acc(:,2)/P.g,...
 'VariableNames',{'t_s','x_m','y_m','psi_deg','vx_mps','vy_mps','r_dps','TL_N','TR_N','refL_N','refR_N','ML_Nm','MR_Nm','long_g','lat_g'});
end
