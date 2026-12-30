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
 add_block('simulink/Continuous/Integrator',[mdl '/plant'])
 add_line(mdl,ports{2},'plant/1')
 add_block('simulink/Sinks/To Workspace',[mdl '/out3'],'VariableName','out3','SaveFormat','Timeseries');
 add_line(mdl,'plant/1','out3/1')
 for h=[.0005 .001 .005 .01]
 if mode~="busCo2" && h>.0005,continue;end
 in=Simulink.SimulationInput(mdl);
 in=in.setModelParameter('SolverType','Fixed-step','Solver','ode4','FixedStep','0.0005','StopTime','1','ReturnWorkspaceOutputs','on');
 if mode=="busCo2",in=in.setBlockParameter(b,'FMUSampleTime',num2str(h));end
 for j=1:8
 tic;out=sim(in);wall(j)=toc;et(j)=out.SimulationMetadata.TimingInfo.ExecutionElapsedWallTime;
 end
 t=out.out2.Time;y=out.out2.Data;u=out.out1.Data;
 assert(isequal(t,out.out1.Time))
 disp([h length(t) max(abs(y-(1-cos(2*pi*t))/(2*pi))) median(wall(2:end))])
 save("chain"+mode+"_"+round(h*1e6)+".mat",'t','y','u','wall','et')
 writematrix([out.out3.Time out.out3.Data],"chain"+mode+"_"+round(h*1e6)+".csv");
 writematrix([wall;et]',"chain"+mode+"_"+round(h*1e6)+"_tim.csv");
 end
 catch err
 disp(getReport(err,'extended','hyperlinks','off'))
 end
end


