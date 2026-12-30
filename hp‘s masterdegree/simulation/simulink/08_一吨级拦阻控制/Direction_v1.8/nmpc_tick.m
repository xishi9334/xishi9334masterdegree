function [cmd,ref,z,delta]=nmpc_tick(t,q,v,T,a,z)
% 每 40 ms 用当前状态重求剩余时域的转矩序列。每 2 ms 更新一次执行指令。
% z 前 176 项按左右交错存储 88 个转矩节点，后六项为下一预测节点的卷筒状态。
n=round(.040/a(1));sample=round(t/a(1));k=floor(sample/n);j=2*k+1;
if mod(sample,n)==0 && k<87
    drum=z(177:182);
    if k>0
        % 利用当前力传感器和预测角速度校正放索量。松索时保留预测值。
        [l,u,r,w]=hook_paths(q,v,[5;1.8;a(12);a(13)]);
        qhat=[l;r]-(T-250*([u;w]-.1*drum(3:4)))/40000;
        mask=T>0;drum(maskIndex(mask))=qhat(mask);
    end
    x=[q(1);v(1);q(2);v(2);q(3);v(3);drum];
    geom=[a(12:13) a(3) 2*a(10)*a(11)];
    cfg=a(126:139);
    % 温和工况提高回中权重。保持大偏心时的转矩和横向载荷余量。
    mild=max(0,min(1,(2.25-abs(a(12)+.2*rad2deg(a(13))))/.55));
    cfg(1)=cfg(1)*(1+3*mild);
    z=updatePlan(k,x,z(1:176),geom,cfg,a(2)==6);
end
if k>=87
    cmd=z(175:176); % 已过预测终点仍有纵速时，保持末端指令
else
    f=mod(sample,n)/n;cmd=(1-f)*z(j:j+1)+f*z(j+2:j+3);
end
% 以下为转矩折算的静态张力，仅用于记录。实际两侧张力由 Simulink 动力学计算。
ref=mean(cmd)/a(10);delta=(cmd(1)-cmd(2))/(2*a(10));
end
function idx=maskIndex(mask)
idx=find(mask);
end
function z=updatePlan(k,x,plan,geom,cfg,soft)
% Outputs 与 Update 在同一采样点重复请求，只对完全相同的输入复用计算。
persistent lastKey saved
key=[soft;k;x;plan;geom(:);cfg(:)];
if ~isequal(lastKey,key)
    if soft
        cfg(13)=min(25,cfg(13));
        [u,drum,~]=soft_mpc(k,x,plan,geom,cfg);
    else
        [u,drum,~]=stop_mpc(k,x,plan,geom,cfg);
    end
    saved=[u;drum];lastKey=key;
end
z=saved;
end
