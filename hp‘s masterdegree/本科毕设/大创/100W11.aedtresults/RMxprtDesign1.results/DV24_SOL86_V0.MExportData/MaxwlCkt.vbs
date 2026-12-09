' -------------------------------------------------------------------------------  
' Script Created by RMxprt Version 2016.0 to generate netlist for external circuit 
' Expect 3 args, first the project name,                                           
'                second the design name,                                           
'                third the path to export netlist                                  
' ---------------------------------------------------------------------------------
Dim oAnsoftApp
Dim oDesktop
Dim oProject
Dim oDesign
Dim oEditor
Dim oModule
On Error Resume Next
Set oAnsoftApp = CreateObject("Ansoft.ElectronicsDesktop")
On Error Goto 0
Set oArgs = AnsoftScript.arguments
Set oDesktop = oAnsoftApp.GetAppDesktop()
Set oProject = oDesktop.GetActiveProject
if (oArgs.Count > 0) then 
  oProject.InsertDesign "Maxwell Circuit", oArgs(0), "", ""
else
  oProject.InsertDesign "Maxwell Circuit", "", "", ""
end if
Set oDesign = oProject.GetActiveDesign()
Set oEditor = oDesign.SetActiveEditor("SchematicEditor")
oDesign.ChangeProperty Array("NAME:AllTabs", Array("NAME:LocalVariableTab", _
  Array("NAME:PropServers", "LocalVariables"), Array("NAME:NewProps", Array(_
  "NAME:Kle", "PropType:=", "VariableProp", "UserDef:=", true, "Value:=", "1"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "14"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.127, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.127)", "(0.03556, 0.127)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;14;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil0"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "21"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", 0.127, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.127)", "(0.0508, 0.127)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;21;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "28"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", 0.127, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.127)", "(0.06604, 0.127)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;28;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "35"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", 0.127, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.127)", "(0.08128, 0.127)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;35;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar0_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;35;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;35;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "15deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "42"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", 0.127, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.127)", "(0.02032, 0.127)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;42;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar1_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;42;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;42;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "165deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.127)", "(0.00508, 0.127)")), Array("NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.127)", "(0.02032, 0.11938)", "(0.06096, 0.11938)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.127)", "(0.06096, 0.12446)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "49"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.11684, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.11684)", "(0.03556, 0.11684)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;49;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil1"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "56"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", 0.11684, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.11684)", "(0.0508, 0.11684)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;56;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "63"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", 0.11684, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.11684)", "(0.06604, 0.11684)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;63;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "70"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", 0.11684, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.11684)", "(0.08128, 0.11684)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;70;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar1_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;70;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;70;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "345deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "77"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", 0.11684, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.11684)", "(0.02032, 0.11684)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;77;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar2_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;77;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;77;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "135deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.11684)", "(0.00508, 0.11684)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.11684)", "(0.02032, 0.10922)", "(0.06096, 0.10922)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.11684)", "(0.06096, 0.11938)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "84"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.10668, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.10668)", "(0.03556, 0.10668)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;84;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil2"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "91"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", 0.10668, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.10668)", "(0.0508, 0.10668)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;91;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "98"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", 0.10668, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.10668)", "(0.06604, 0.10668)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;98;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "105"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.10668, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.10668)", "(0.08128, 0.10668)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;105;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar2_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;105;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;105;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "315deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "112"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.10668, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.10668)", "(0.02032, 0.10668)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;112;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar3_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;112;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;112;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "105deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.10668)", "(0.00508, 0.10668)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.10668)", "(0.02032, 0.09906)", "(0.06096, 0.09906)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.10668)", "(0.06096, 0.10922)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "119"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.09652, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.09652)", "(0.03556, 0.09652)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;119;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil3"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "126"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", _
  0.09652, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.09652)", "(0.0508, 0.09652)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;126;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "133"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0.09652, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.09652)", "(0.06604, 0.09652)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;133;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "140"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.09652, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.09652)", "(0.08128, 0.09652)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;140;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar3_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;140;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;140;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "285deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "147"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.09652, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.09652)", "(0.02032, 0.09652)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;147;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar4_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;147;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;147;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "75deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.09652)", "(0.00508, 0.09652)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.09652)", "(0.02032, 0.0889)", "(0.06096, 0.0889)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.09652)", "(0.06096, 0.09906)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "154"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.08636, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.08636)", "(0.03556, 0.08636)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;154;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil4"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "161"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", _
  0.08636, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.08636)", "(0.0508, 0.08636)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;161;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "168"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0.08636, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.08636)", "(0.06604, 0.08636)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;168;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "175"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.08636, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.08636)", "(0.08128, 0.08636)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;175;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar4_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;175;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;175;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "255deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "182"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.08636, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.08636)", "(0.02032, 0.08636)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;182;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar5_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;182;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;182;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "45deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.08636)", "(0.00508, 0.08636)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.08636)", "(0.02032, 0.07874)", "(0.06096, 0.07874)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.08636)", "(0.06096, 0.0889)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "189"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.0762, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.0762)", "(0.03556, 0.0762)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;189;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil5"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "196"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", 0.0762, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.0762)", "(0.0508, 0.0762)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;196;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "203"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", 0.0762, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.0762)", "(0.06604, 0.0762)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;203;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "210"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", 0.0762, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.0762)", "(0.08128, 0.0762)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;210;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar5_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;210;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;210;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "225deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "217"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", 0.0762, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.0762)", "(0.02032, 0.0762)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;217;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar6_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;217;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;217;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "15deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.0762)", "(0.00508, 0.0762)")), Array("NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.0762)", "(0.02032, 0.06858)", "(0.06096, 0.06858)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.0762)", "(0.06096, 0.07874)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "224"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.06604, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.06604)", "(0.03556, 0.06604)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;224;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil6"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "231"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", _
  0.06604, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.06604)", "(0.0508, 0.06604)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;231;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "238"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0.06604, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.06604)", "(0.06604, 0.06604)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;238;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "245"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.06604, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.06604)", "(0.08128, 0.06604)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;245;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar6_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;245;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;245;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "195deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "252"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.06604, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.06604)", "(0.02032, 0.06604)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;252;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar7_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;252;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;252;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "345deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.06604)", "(0.00508, 0.06604)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.06604)", "(0.02032, 0.05842)", "(0.06096, 0.05842)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.06604)", "(0.06096, 0.06858)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "259"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.05588, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.05588)", "(0.03556, 0.05588)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;259;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil7"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "266"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", _
  0.05588, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.05588)", "(0.0508, 0.05588)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;266;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "273"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0.05588, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.05588)", "(0.06604, 0.05588)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;273;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "280"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.05588, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.05588)", "(0.08128, 0.05588)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;280;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar7_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;280;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;280;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "165deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "287"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.05588, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.05588)", "(0.02032, 0.05588)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;287;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar8_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;287;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;287;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "315deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.05588)", "(0.00508, 0.05588)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.05588)", "(0.02032, 0.04826)", "(0.06096, 0.04826)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.05588)", "(0.06096, 0.05842)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "294"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.04572, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.04572)", "(0.03556, 0.04572)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;294;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil8"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "301"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", _
  0.04572, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.04572)", "(0.0508, 0.04572)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;301;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "308"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0.04572, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.04572)", "(0.06604, 0.04572)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;308;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "315"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.04572, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.04572)", "(0.08128, 0.04572)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;315;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar8_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;315;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;315;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "135deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "322"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.04572, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.04572)", "(0.02032, 0.04572)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;322;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar9_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;322;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;322;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "285deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.04572)", "(0.00508, 0.04572)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.04572)", "(0.02032, 0.0381)", "(0.06096, 0.0381)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.04572)", "(0.06096, 0.04826)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "329"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.03556, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.03556)", "(0.03556, 0.03556)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;329;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil9"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "336"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", _
  0.03556, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.03556)", "(0.0508, 0.03556)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;336;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "343"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0.03556, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.03556)", "(0.06604, 0.03556)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;343;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "350"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.03556, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.03556)", "(0.08128, 0.03556)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;350;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar9_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;350;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;350;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "105deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "357"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.03556, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.03556)", "(0.02032, 0.03556)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;357;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar10_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;357;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;357;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "255deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.03556)", "(0.00508, 0.03556)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.03556)", "(0.02032, 0.02794)", "(0.06096, 0.02794)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.03556)", "(0.06096, 0.0381)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "364"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.0254, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.0254)", "(0.03556, 0.0254)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;364;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil10"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "371"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", 0.0254, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.0254)", "(0.0508, 0.0254)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;371;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "378"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", 0.0254, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.0254)", "(0.06604, 0.0254)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;378;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "385"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", 0.0254, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.0254)", "(0.08128, 0.0254)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;385;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar10_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;385;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;385;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "75deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "392"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", 0.0254, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.0254)", "(0.02032, 0.0254)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;392;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar11_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;392;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;392;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "225deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.0254)", "(0.00508, 0.0254)")), Array("NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.0254)", "(0.02032, 0.01778)", "(0.06096, 0.01778)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.0254)", "(0.06096, 0.02794)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Winding", _
  "Id:=", "399"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", _
  0.01524, "Degrees:=", 0, "Flip:=", true) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0.01524)", "(0.03556, 0.01524)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Winding;399;0"), Array(_
  "NAME:ChangedProps", Array("NAME:name", "OverridingDef:=", true, "Value:=", _
  "Coil11"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ind", "Id:=", _
  "406"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", _
  0.01524, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0.01524)", "(0.0508, 0.01524)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ind;406;0"), Array("NAME:ChangedProps", _
  Array("NAME:L", "OverridingDef:=", true, "Value:=", "3.03211e-05H*Kle"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "413"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0.01524, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.01524)", "(0.06604, 0.01524)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;413;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "0.0584485ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "420"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.07112, "Y:=", _
  0.01524, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0762, 0.01524)", "(0.08128, 0.01524)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;420;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar11_pos"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;420;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;420;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "45deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC", "Id:=", _
  "427"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.01016, "Y:=", _
  0.01524, "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.01524, 0.01524)", "(0.02032, 0.01524)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;427;0"), Array("NAME:ChangedProps", _
  Array("NAME:name", "OverridingDef:=", true, "Value:=", "ar0_neg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;427;0"), Array("NAME:ChangedProps", _
  Array("NAME:MOD", "OverridingDef:=", true, "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC;427;0"), Array("NAME:ChangedProps", _
  Array("NAME:LagAngle", "OverridingDef:=", true, "Value:=", "195deg"))))
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.01524)", "(0.00508, 0.01524)")), Array("NAME:Attributes", "Page:=", _
  1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.02032, 0.01524)", "(0.02032, 0.00762)", "(0.0635, 0.00762)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0.01524)", "(0.06096, 0.01778)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.0635, 0.00762)", "(0.0635, 0.12446)", "(0.06096, 0.12446)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.127)", "(0, 0.01524)")), Array("NAME:Attributes", "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.08128, 0.127)", "(0.08128, 0.01524)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "BarC_Model", _
  "Id:=", "434"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0889, "Y:=", _
  0.07112, "Degrees:=", 0, "Flip:=", false) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC_Model;434;0"), Array(_
  "NAME:ChangedProps", Array("NAME:DeviceName", "OverridingDef:=", true, _
  "Value:=", "ComModel"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC_Model;434;0"), Array(_
  "NAME:ChangedProps", Array("NAME:R", "OverridingDef:=", true, "Value:=", _
  "0.00860644ohm"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC_Model;434;0"), Array(_
  "NAME:ChangedProps", Array("NAME:WidB", "OverridingDef:=", true, "Value:=", _
  "44.1212deg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC_Model;434;0"), Array(_
  "NAME:ChangedProps", Array("NAME:WidC", "OverridingDef:=", true, "Value:=", _
  "21.9235deg"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@BarC_Model;434;0"), Array(_
  "NAME:ChangedProps", Array("NAME:Period", "OverridingDef:=", true, _
  "Value:=", "360deg"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "VDC", "Id:=", _
  "441"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.0254, "Y:=", 0, _
  "Degrees:=", -90, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.03048, 0)", "(0.03556, 0)")), Array("NAME:Attributes", "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@VDC;441;0"), Array("NAME:ChangedProps", _
  Array("NAME:Name", "OverridingDef:=", true, "Value:=", "src"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@VDC;441;0"), Array("NAME:ChangedProps", _
  Array("NAME:V", "OverridingDef:=", true, "Value:=", "22V"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Res", "Id:=", _
  "448"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.04064, "Y:=", 0, _
  "Degrees:=", 0, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.04572, 0)", "(0.0508, 0)")), Array("NAME:Attributes", "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;448;0"), Array("NAME:ChangedProps", _
  Array("NAME:Name", "OverridingDef:=", true, "Value:=", "src"))))
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Res;448;0"), Array("NAME:ChangedProps", _
  Array("NAME:R", "OverridingDef:=", true, "Value:=", "1e-06ohm"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "Ammeter", _
  "Id:=", "455"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.05588, "Y:=", _
  0, "Degrees:=", 90, "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.06096, 0)", "(0.06604, 0)")), Array("NAME:Attributes", "Page:=", 1) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@Ammeter;455;0"), Array(_
  "NAME:ChangedProps", Array("NAME:Name", "OverridingDef:=", true, "Value:=", _
  "Isrc"))))
oEditor.CreateComponent Array("NAME:ComponentProps", "Name:=", "VoltmeterG", _
  "Id:=", "462"), Array("NAME:Attributes", "Page:=", 1, "X:=", 0.08636, "Y:=", _
  0, "Degrees:=", -90, "Flip:=", false) 
oEditor.ChangeProperty Array("NAME:AllTabs", Array("NAME:PassedParameterTab", _
  Array("NAME:PropServers", "CompInst@VoltmeterG;462;0"), Array(_
  "NAME:ChangedProps", Array("NAME:Name", "OverridingDef:=", true, "Value:=", _
  "Vin"))))
oEditor.CreateGround Array("NAME:GroundProps", "Id:=", "7"), Array(_
  "NAME:Attributes", "Page:=", 1, "X:=", 0, "Y:=", -0.00254, "Degrees:=", 0, _
  "Flip:=", false) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0, 0.01524)", "(0, 0)", "(0.02032, 0)")), Array("NAME:Attributes", _
  "Page:=", 1) 
oEditor.CreateWire Array("NAME:WireData", "Id:=", "1", "Points:=", Array(_
  "(0.08128, 0.01524)", "(0.08128, 0)", "(0.06604, 0)")), Array(_
  "NAME:Attributes", "Page:=", 1) 
if (oArgs.Count > 0) then 
  oProject.SetActiveDesign oArgs(0)
end if
oEditor.ZoomToFit
if (oArgs.Count > 1) then 
  oDesign.ExportNetList "", oArgs(1)
end if
