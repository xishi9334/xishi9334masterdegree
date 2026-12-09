function [P,C]=advanced_initialize()
% InitFcn preserves SimulationInput overrides, defaults only when absent.
if evalin('base','exist(''P'',''var'')')
    P=evalin('base','P');
    assert(isfield(P,'mass_kg')&&isfield(P,'tensionKp_ApN'),'Use START_05 to load this model parameters');
else
    P=advanced_params();
end
if evalin('base','exist(''C'',''var'')'), C=evalin('base','C');else,C=advanced_control_config(P);end
end
