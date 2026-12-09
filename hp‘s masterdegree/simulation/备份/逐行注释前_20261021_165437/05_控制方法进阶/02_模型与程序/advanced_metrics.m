function M=advanced_metrics(d,P,C)
t=d.time; v=d.values; tc=d.controllerTime; q=d.controller;
M.Method=C.method; M.Label=C.labels(C.method+1);
i=find(v(:,2)<=P.stopDetectionSpeed_mps,1);
M.Stopped=~isempty(i);
if isempty(i), i=numel(t); M.StopTime_s=NaN; M.StopDistance_m=NaN;else,M.StopTime_s=t(i);M.StopDistance_m=v(i,1);end
active=1:i; moving=v(:,2)>P.stopDetectionSpeed_mps;
M.PeakTension_N=max(v(:,9:10),[],'all');
M.CapturePeakTension_N=max(v(t<=0.3,9:10),[],'all');
M.PeakDeceleration_mps2=max(-v(moving,4));
M.MaxAbsLateral_m=max(abs(v(active,5))); M.StopLateral_m=v(i,5);
M.MaxAbsYaw_deg=max(abs(rad2deg(v(active,7)))); M.StopYaw_deg=rad2deg(v(i,7));
M.SpeedRMSE_mps=sqrt(trapz(t(active),(v(active,2)-v(active,3)).^2)/max(t(i),eps));
M.TensionRMSE_N=sqrt(trapz(t(active),mean((v(active,9:10)-v(active,11:12)).^2,2))/max(t(i),eps));
M.PeakCurrent_A=max(v(:,13:14),[],'all');
sat=any(v(:,13:14)>=0.99*P.currentCommandMax_A,2);
M.CurrentSaturation_s=trapz(t,double(sat));
M.FaultDuration_s=trapz(t,double(v(:,22)>0));
M.PeakAllocationError_N=max(v(:,24));
% Ignore exact t=0 initialization and the deliberate stop-to-zero transition.
valid=diff(tc)>1e-10 & tc(2:end)<t(i) & tc(2:end)>C.Ts;
rates=abs(diff(q(:,3:4))./max(diff(tc),eps));
if any(valid),M.PeakReferenceRate_Nps=max(rates(valid,:),[],'all');else,M.PeakReferenceRate_Nps=NaN;end
if C.method==5
    diagnostics=advanced_mpc_diagnostics(d,C);
    fields=fieldnames(diagnostics);
    for k=1:numel(fields),M.(fields{k})=diagnostics.(fields{k});end
else
    M.MpcSolves=0; M.MpcFailures=0; M.MpcMeanSolve_ms=NaN; M.MpcMaxSolve_ms=NaN;
    M.MpcMaxSlack=0; M.MpcMaxConstraintViolation=0;
end
M.Finite=all(isfinite(v),'all')&&all(isfinite(q),'all');
M.NonnegativeTension=min(v(:,9:10),[],'all')>=-1e-9;
M.CurrentBounds=min(v(:,13:14),[],'all')>=-1e-8&&M.PeakCurrent_A<=P.currentCommandMax_A+1e-6;
M.ReferenceBounds=min(q(:,3:4),[],'all')>=-1e-8&&max(q(:,3:4),[],'all')<=P.tensionReferenceMax_N+1e-6;
end
