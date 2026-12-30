function export_slip
% 同一套力矩回放，先减去等均值无差动的响应，再投影到锁死增量波形。
R=load('replay.mat'); rows={};
for j=1:2:height(R.S)
    a=R.traces{j};b=R.traces{j+1};
    t=(0:.002:1)';assert(a.t_s(end)>1 && b.t_s(end)>1);
    val=@(T,name)interp1(T.t_s,T.(name),t);
    D=@(T)val(T,'TL_N')-val(T,'TR_N');
    signal=D(b)-D(a);
    drive=val(b,'ML_Nm')-val(b,'MR_Nm');
    if R.S.muHook(j)==-1,ref=signal;act=drive;end
    row=R.S(j+1,{'offset_m','yaw0_deg','muHook'});
    row.maxTorqueMismatch_Nm=max(abs(act-drive));
    row.project_pct=100*trapz(t,ref.*signal)/trapz(t,ref.^2);
    row.absRatio_pct=100*trapz(t,abs(signal))/trapz(t,abs(ref));
    row.deltaD_Ns=trapz(t,abs(signal));row.maxDeltaD_N=max(abs(signal));
    row.project200_pct=100*trapz(t(1:101),ref(1:101).*signal(1:101))/trapz(t(1:101),ref(1:101).^2);
    row.yReplayOff_m=a.y_m(end);row.yReplayOn_m=b.y_m(end);
    rows{end+1}=row;
end
S=vertcat(rows{:});writetable(S,'transfer.csv');
export_traces('main');
if isfile('guard.mat'),export_traces('guard');end
end
