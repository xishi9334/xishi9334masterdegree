function fbbench(modes,hs,N,tag)
global fh traces syncRead
load_system('simulink')
for mode=modes
try
mdl=char("Testfb_"+mode); if bdIsLoaded(mdl),close_system(mdl,0);end
new_system(mdl);
add_block('simulink/Continuous/Integrator',[mdl '/v'])
add_block('simulink/Math Operations/Sum',[mdl '/a'],'Inputs','+-')
add_line(mdl,'a/1','v/1')
tcp=startsWith(mode,'tcp'); syncRead=mode=="tcpSync";fh=.001;
b=[mdl '/bus'];
if tcp
 add_block('simulink/User-Defined Functions/Level-2 MATLAB S-Function',b,'FunctionName','fb_tcp_sfun');
 if mode=="tcpNow",set_param(b,'FunctionName','fb_now_sfun');end;add_line(mdl,'v/1','bus/2');add_line(mdl,'bus/1','a/1');x='bus/2';
else
 add_block('simulink/Sources/Sine Wave',[mdl '/sig'],'Frequency','2*pi')
 add_line(mdl,'sig/1','a/1')
 if mode=="native"
 add_block('simulink/Continuous/Integrator',b);x='bus/1';
 else
 add_block('built-in/FMU',b);set_param(b,'FMUName',char(mode+".fmu"));
 disp(get_param(b,'Ports'));x='bus/2';
 add_block('simulink/Sinks/Terminator',[mdl '/unused']);add_line(mdl,'bus/1','unused/1')
 end
end
add_line(mdl,'v/1','bus/1');add_line(mdl,x,'a/2');
for nm=["vel","pos"]
 add_block('simulink/Sinks/To Workspace',[mdl '/' char(nm)],'VariableName',char(nm),'SaveFormat','Timeseries');
end
add_line(mdl,'v/1','vel/1');add_line(mdl,x,'pos/1')
for h=hs
 if ~tcp && mode~="fbbusCo2" && h~=hs(1),continue;end
 fh=h;
 in=Simulink.SimulationInput(mdl);
 in=in.setModelParameter('SolverType','Fixed-step','Solver','ode4','FixedStep','0.0005','StopTime','1','ReturnWorkspaceOutputs','on');
 if mode=="fbbusCo2",in=in.setBlockParameter(b,'FMUSampleTime',num2str(h));end
 for j=0:N
 key=tag+mode+"_"+round(h*1e6)+"_"+j;
 disp(key);traces=zeros(round(1/h)+1,5);
 if tcp
 writematrix(h,key+".req","FileType","text");wt=tic;
 while ~isfile(key+".ok"),pause(.03);if toc(wt)>120,error('timeout');end;end
 end
 tw=tic;out=sim(in);wall=toc(tw);et=out.SimulationMetadata.TimingInfo.ExecutionElapsedWallTime;
 writematrix([out.vel.Time out.vel.Data],key+"v.csv")
 writematrix([out.pos.Time out.pos.Data],key+"x.csv")
 writematrix([wall et],key+"t.csv")
 if tcp,writematrix(traces,key+"r.csv");end
 disp([out.vel.Time(end) out.vel.Data(end) out.pos.Data(end) wall et])
 end
end
catch err
disp(getReport(err,'extended','hyperlinks','off'))
end
end
end

