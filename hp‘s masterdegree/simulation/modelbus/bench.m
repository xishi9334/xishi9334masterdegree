load_system('simulink')
for mode=["native","busMo2","busCo2"]
 try
 mdl=char("Test_"+mode);if bdIsLoaded(mdl),close_system(mdl,0);end
 new_system(mdl);
 if mode=="native"
 add_block('simulink/Sources/Sine Wave',[mdl '/sig'],'Frequency','2*pi')
 add_block('simulink/Continuous/Integrator',[mdl '/int'])
 add_line(mdl,'sig/1','int/1');ports={'sig/1','int/1'};
 else
 b=[mdl '/bus'];add_block('built-in/FMU',b);
 set_param(b,'FMUName',char(mode+".fmu"));
 disp(get_param(b,'Ports'));ports={'bus/1','bus/2'};
 end
 for k=1:2
 nm=['out' num2str(k)];add_block('simulink/Sinks/To Workspace',[mdl '/' nm],'VariableName',nm,'SaveFormat','Timeseries');
 add_line(mdl,ports{k},[nm '/1'])
 end
 for h=[.01 .005 .001 .0005]
 in=Simulink.SimulationInput(mdl);
 in=in.setModelParameter('SolverType','Fixed-step','Solver','ode4','FixedStep',num2str(h),'StopTime','1','ReturnWorkspaceOutputs','on');
 if mode=="busCo2",in=in.setBlockParameter(b,'FMUSampleTime',num2str(h));end
 for j=1:6
 tic;out=sim(in);wall(j)=toc;et(j)=out.SimulationMetadata.TimingInfo.ExecutionElapsedWallTime;
 end
 t=out.out2.Time;y=out.out2.Data;u=out.out1.Data;
 assert(isequal(t,out.out1.Time))
 disp([h length(t) max(abs(y-(1-cos(2*pi*t))/(2*pi))) median(wall(2:end))])
 save(mode+"_"+round(h*1e6)+".mat",'t','y','u','wall','et')
 writematrix([t u y],mode+"_"+round(h*1e6)+".csv");
 writematrix([wall;et]',mode+"_"+round(h*1e6)+"_tim.csv");
 end
 catch err
 disp(getReport(err,'extended','hyperlinks','off'))
 end
end
