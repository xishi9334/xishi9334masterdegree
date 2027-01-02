function y = arrest_geometry(u,P) % 把质心位置、速度与姿态换算为尾钩位置、左右索长、索长变化率及单位方向。
%ARREST_GEOMETRY Cable lengths, rates and force directions.
% u = [x y vx vy psi yawRate].  The hook is behind the CG.
x = u(1); lat = u(2); vx = u(3); vy = u(4); % 计算或保存测量质心纵向坐标，单位m；计算或保存质心横向坐标，单位m；计算或保存测量质心纵向速度，单位m/s；计算或保存横向速度，单位m/s。
psi = u(5); yawRate = u(6); % 计算或保存偏航角，单位rad；计算或保存偏航角速度，单位rad/s。

rx = -P.hookBehindCG_m*cos(psi); % 计算或保存尾钩相对质心力臂的纵向分量，单位m；位于后方时为负。
ry = -P.hookBehindCG_m*sin(psi); % 计算或保存尾钩相对质心力臂的横向分量，单位m。
xHook = x + rx; % 计算或保存尾钩纵向位置，单位m。
yHook = lat + ry; % 计算或保存尾钩横向位置，单位m。
vxHook = vx - yawRate*ry; % 计算或保存由质心平动与偏航转动共同产生的尾钩纵向速度，单位m/s。
vyHook = vy + yawRate*rx; % 计算或保存尾钩横向速度，单位m/s。

[lL,lDotL,uLx,uLy] = branch(P.anchorX_m,P.leftAnchorY_m, ... % 计算单条索从尾钩指向导向点的单位方向、长度及长度变化率；按函数签名分别取回lL,lDotL,uLx,uLy，~表示忽略该项输出。
    xHook,yHook,vxHook,vyHook,P.geometryEpsilon_m); % 为上一行的单侧索几何函数补齐尾钩位置、速度和最小索长保护值，确保长度归一化时不除零。
[lR,lDotR,uRx,uRy] = branch(P.anchorX_m,P.rightAnchorY_m, ... % 计算单条索从尾钩指向导向点的单位方向、长度及长度变化率；按函数签名分别取回lR,lDotR,uRx,uRy，~表示忽略该项输出。
    xHook,yHook,vxHook,vyHook,P.geometryEpsilon_m); % 为上一行的单侧索几何函数补齐尾钩位置、速度和最小索长保护值，确保长度归一化时不除零。

y = [lL lR lDotL lDotR uLx uLy uRx uRy xHook yHook]; % 按固定10通道顺序输出左右索长m、长度变化率m/s、四个单位方向分量与尾钩位置m，必须与解包端口一致。
end % 结束当前把质心位置、速度与姿态换算为尾钩位置、左右索长、索长变化率及单位方向的语句块；返回上一层流程，不额外产生控制信号或数值状态。

function [len,lenRate,ux,uy] = branch(ax,ay,xh,yh,vxh,vyh,epsLen) % 计算单条索从尾钩指向导向点的单位方向、长度及长度变化率。
% Unit vector points from hook toward the fixed fairlead.
dx = ax-xh; % 计算或保存固定导向点减尾钩的纵向位移m。
dy = ay-yh; % 计算或保存固定导向点减尾钩的横向位移m。
len = max(hypot(dx,dy),epsLen); % 用勾股距离求索路长度m，并以epsLen作为最小值；这样后续计算单位方向和长度变化率时不会除以零。
ux = dx/len; % 计算或保存从尾钩指向导向点的索单位方向纵向分量。
uy = dy/len; % 计算或保存索单位方向横向分量。
% d|hook-anchor|/dt; anchors are stationary.
lenRate = ((xh-ax)*vxh + (yh-ay)*vyh)/len; % 计算或保存索长变化率，单位m/s；正值表示几何索路增长。
end % 结束当前计算单条索从尾钩指向导向点的单位方向、长度及长度变化率的语句块；返回上一层流程，不额外产生控制信号或数值状态。
