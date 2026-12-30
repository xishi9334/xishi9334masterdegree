function [M,Z]=planar_measure(out,P)
t=out.tout(:);
V=table(t);ports={'pose','rates','acc','groundLoss','TL','TR','eL','eR','uL','uR','qL','qR','omegaL','omegaR','ML','MR','Tref','delta','cmdL','cmdR','slip','slipRate','wrap','cap','beta','db','info','TdL','TdR'};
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
W=V.groundLoss+(TL-TR).*V.slipRate+V.info(:,3);
E=E+V.info(:,2)+P.swing*(.5*P.Ihook*((V.rates(:,3)+V.db).^2-V.rates(:,3).^2)+.5*P.Khook*V.beta.^2);
for s='LR'
 omega=V.(['omega' s]);E=E+.5*P.J*omega.^2;
 W=W+P.B*omega.^2+V.(['M' s]).*omega/P.eta;
end
enErr=max(abs(E+cumtrapz(t,W)-E0))/E0*100;
sat=V.cmdL>=P.limit-1e-7|V.cmdR>=P.limit-1e-7;
M=table(P.e,rad2deg(P.psi),P.mode,P.step,stopped,t(end),x(end),y(end),psi(end),vy(end),r(end),...
 max(abs(y)),max(abs(y-P.e)),max(abs(psi)),sqrt(trapz(t,y.^2)/t(end)),sqrt(trapz(t,psi.^2)/t(end)),...
 max(TL),max(TR),max(abs(TL-TR)),max(dg),max(abs(V.acc(:,2)))/P.g,...
 max(abs(V.delta)),trapz(t,double(sat))/t(end)*100,enErr, ...
 'VariableNames',{'offset_m','yaw0_deg','mode','step_s','crossed','t_s','x_m','y_m','yaw_deg','vy_mps','yawRate_dps',...
 'peakAbsY_m','peakTravelY_m','peakYaw_deg','rmsY_m','rmsYaw_deg','peakL_N','peakR_N','maxDiff_N','long_g','lat_g','maxHalfDiffRef_N','sat_pct','energyErr_pct'});
% 从原始记录计算。以左端指令作为保持区间的实际值。
u=max(V.cmdL,V.cmdR);duration=@(b)100*sum(diff(t).*double(b(1:end-1)))/t(end);
M.sat_pct=duration(sat);M.near_pct=duration(u>=.95*P.limit);
M.low_pct=duration(min(V.cmdL,V.cmdR)<=1e-7);
M.diff_pct=duration(abs(V.delta)>=P.diffLimit-1e-6);
M.peakCmd_Nm=max(u);M.sat_s=M.sat_pct*t(end)/100;
M.reverse_deg=max([0;-sign(P.psi)*psi]);if P.psi==0,M.reverse_deg=nan;end
M.peak_kN=max([TL;TR])/1e3;M.hit100_kN=max([TL(t<=.1);TR(t<=.1)])/1e3;
M.hit500_kN=max([TL(t<=.5);TR(t<=.5)])/1e3;
k=round(.01/P.step);
M.rise10_kNps=max([TL(1+k:end-1)-TL(1:end-k-1);TR(1+k:end-1)-TR(1:end-k-1)])/(k*P.step*1000);
M.peakRate_dps=max(abs(r));
M.earlyLat_g=max(abs(V.acc(t<=.1,2)))/P.g;
if any(t>.1),M.lateLat_g=max(abs(V.acc(t>.1,2)))/P.g;else,M.lateLat_g=NaN;end
M.rmsLat_g=sqrt(trapz(t,V.acc(:,2).^2)/t(end))/P.g;
M.impulse100_Ns=trapz(t(t<=.1),TL(t<=.1)+TR(t<=.1));
M.effort_pct=duration(abs(V.cmdL-V.cmdR)>=2*P.diffLimit*P.r*P.eta-1e-6);
Z=table(t,x,y,psi,V.rates(:,1),vy,r,TL,TR,V.Tref+V.delta,V.Tref-V.delta,V.ML,V.MR,dg,V.acc(:,2)/P.g,...
 'VariableNames',{'t_s','x_m','y_m','psi_deg','vx_mps','vy_mps','r_dps','TL_N','TR_N','refL_N','refR_N','ML_Nm','MR_Nm','long_g','lat_g'});
D=TL-TR;fric=D.*V.slipRate;
M.muHook=P.muHook;M.active=P.frac;M.mass=P.m;
taut=(TL+TR)>1e-7;
M.slack_s=duration(~taut & t>.01)*t(end)/100;
M.slipPath_m=trapz(t,abs(V.slipRate).*taut);M.freePath_m=trapz(t,abs(V.slipRate).*(~taut));
M.payoutMax_m=max([V.qL;V.qR]);M.speedMax_mps=P.r*max([V.omegaL;V.omegaR]);M.net_m=V.slip(end);M.slip_s=duration(abs(V.slipRate)>1e-5 & taut)*t(end)/100;
M.minPower_W=min(fric);M.heat_J=trapz(t,fric);M.violation_N=max([0;abs(D)-V.cap]);
M.minExt_m=min(V.info(taut,5));
M.minT_N=min([TL;TR]);
M.peakSlip_mps=max(abs(V.slipRate));M.absD_Ns=trapz(t,abs(D));
M.firstD_Ns=trapz(t(t<=1),abs(D(t<=1)));M.firstCap_Ns=trapz(t(t<=1),V.cap(t<=1));
M.cmdDiff_Nms=trapz(t,abs(V.cmdL-V.cmdR));M.cmdMax_Nm=max(abs(V.cmdL-V.cmdR));
M.actualMax_Nm=max(abs(V.ML-V.MR));M.avgBoth_Nms=trapz(t,(V.cmdL+V.cmdR)/2);
Z.slip_m=V.slip;Z.slip_mps=V.slipRate;Z.theta_rad=V.wrap;Z.cap_N=V.cap;
Z.payL_m=V.qL;Z.payR_m=V.qR;
M.sections=P.sections;M.muStatic=P.muStatic;M.vS=P.vS;M.swing=P.swing;
M.rhoLine=P.rhoLine;M.kLaw=P.kLaw;M.Khook=P.Khook;M.Ihook=P.Ihook;M.Chook=P.Chook;
M.hookMax_deg=max(abs(rad2deg(V.beta)));M.hookFinal_deg=rad2deg(V.beta(end));
M.hook200_deg=max(abs(rad2deg(V.beta(t<=.2))));
M.hit100_N=1000*M.hit100_kN;M.peak_N=1000*M.peak_kN;
M.maxTD_N=max([V.TdL;V.TdR]);M.DiffEnds_N=max(abs([V.TdL-TL;V.TdR-TR]));
M.maxInternal_N=max(V.info(:,4));M.minCableW=min(V.info(:,3));
M.slideMinMu=min([P.muStatic;V.info(taut,1)]);M.slideMaxMu=max(V.info(:,1));
M.midEvent=double(stopped && abs(y(end))<=.4 && abs(psi(end))<=1);
M.rmsDelta_N=sqrt(trapz(t,((V.TdL-TL).^2+(V.TdR-TR).^2)/2)/t(end));
Z.beta_deg=rad2deg(V.beta);Z.betaRate_dps=rad2deg(V.db);Z.mu=V.info(:,1);Z.drumL_N=V.TdL;Z.drumR_N=V.TdR;
Z.omegaL=V.omegaL;Z.omegaR=V.omegaR;Z.cmdL_Nm=V.cmdL;Z.cmdR_Nm=V.cmdR;
end
