function M=advanced_mpc_diagnostics(d,C)
% Count actual scheduled upper updates, not changes of held timing values.
% Upper update at t=0 appears at the output after the explicit one-tick delay.
t=d.controllerTime;q=d.controller;
phase=(t-C.Ts)/C.mpcTs;
hits=find(t>=C.Ts-1e-9 & abs(phase-round(phase))<1e-7);
M.MpcSolves=numel(hits);M.MpcFailures=sum(q(hits,9)<=0);
M.MpcMeanSolve_ms=mean(q(hits,10));M.MpcMaxSolve_ms=max(q(hits,10));
M.MpcMaxSlack=max(q(:,11));M.MpcMaxConstraintViolation=max(q(:,12));
end
