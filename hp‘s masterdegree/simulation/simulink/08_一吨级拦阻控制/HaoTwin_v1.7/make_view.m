function make_view(S,traces,folder)
G=S(S.group=="grid",:);
payload=table2struct(G);
for j=1:numel(payload)
 V=traces{G.id(j)};
 k=unique([1:height(V),height(V)]);
 payload(j).trace=round(V{k,{'t_s','x_m','y_m','psi_deg','vx_mps','TL_N','TR_N','long_g','lat_g','r_dps','cmdL_Nm','cmdR_Nm'}},6);
end
data=jsonencode(payload);
page='compare.html';if height(G)>56,page='compare3.html';end
f=fopen(fullfile(folder,page),'w','n','UTF-8');cleanup=onCleanup(@()fclose(f));
fprintf(f,'%s',strrep(fileread('viewer_template.html'),'__TRACES__',data));
end
