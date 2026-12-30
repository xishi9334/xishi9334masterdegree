function export_traces(group)
data=load([group '.mat']);A={};
for i=1:height(data.S)
    V=data.traces{i};V=V(unique([1:5:height(V) height(V)]),:);
    T=V(:,{'t_s','x_m','y_m','psi_deg','vx_mps','TL_N','TR_N','ML_Nm','MR_Nm','slip_m','slip_mps','theta_rad','cap_N','payL_m','payR_m'});
    T.id=repmat(i,height(T),1);A{i}=T;
end
writetable(vertcat(A{:}),[group '_curves.csv'])
end
