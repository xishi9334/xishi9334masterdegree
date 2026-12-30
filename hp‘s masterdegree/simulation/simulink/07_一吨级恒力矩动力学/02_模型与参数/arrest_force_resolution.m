function y = arrest_force_resolution(u,P) % 将左右索张力投影为纵横向合力，并按尾钩力臂计算偏航力矩。
%ARREST_FORCE_RESOLUTION Resolve cable tensions at the hook into CG loads.
% u = [TL TR uLx uLy uRx uRy psi].
forceX = u(1)*u(3)+u(2)*u(5); % 将左右张力分别乘各自纵向单位方向分量并求和，得到带方向的纵向索力N。
forceY = u(1)*u(4)+u(2)*u(6); % 将左右张力分别乘各自横向单位方向分量并求和，得到横向索合力N。
rx = -P.hookBehindCG_m*cos(u(7)); % 计算或保存尾钩相对质心力臂的纵向分量，单位m；位于后方时为负。
ry = -P.hookBehindCG_m*sin(u(7)); % 计算或保存尾钩相对质心力臂的横向分量，单位m。
momentZ = rx*forceY-ry*forceX; % 用二维叉积Mz=rx×Fy−ry×Fx计算索合力在尾钩处关于质心的偏航力矩，单位N·m。
y = [forceX forceY momentZ hypot(forceX,forceY)]; % 按[纵向力N,横向力N,偏航力矩N·m,合力幅值N]打包输出，hypot计算二维合力长度。
end % 结束当前将左右索张力投影为纵横向合力，并按尾钩力臂计算偏航力矩的语句块；返回上一层流程，不额外产生控制信号或数值状态。
