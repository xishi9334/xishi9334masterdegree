function y = arrest_command_selector(u,P)
%ARREST_COMMAND_SELECTOR Select baseline or closed-loop current commands.
% u = [mode iLeftPI iRightPI].
mode = round(u(1));
if mode == 0
    iLeft = P.constantCurrent_A;
    iRight = P.constantCurrent_A;
else
    iLeft = u(2);
    iRight = u(3);
end
y = [iLeft iRight];
end
