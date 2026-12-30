function [cmd,ref,z,delta]=contact_tick(t,q,v,obs,a,z)
% 状态来自对象积分器。归一化至20kg，以相同时间尺度作全程预测。
persistent lastKey prev
L=a(143)/.25; F=a(144)/.005;
sample=round(t/a(1)); period=round(a(153)/a(1));
if mod(sample,period)==0 && sample<2600
    nodes=obs(9:36);
    x=[q(:)./[L;L;1];v(:)./[L;L;1];obs(1:2);obs([3 6])/L;obs([4 7])/L;obs([5 8])/F;obs(37:38)/L;nodes([1:3 8:10 15:17 22:24])/L];
    cfg=[a(12)/L a(13) a(146)/L a(147)/F a(148)/L a(149) a(150)];
    budget=a(152);if sample==0,budget=a(151);end
    key=[sample;x;z(1:32);cfg(:);budget];
    if ~isequal(key,lastKey)
        tic0=tic;
        if cfg(7)>=1000000
            cfg(7)=cfg(7)-1000000;[u,stats]=contact_mpc(x,sample,z(1:32),cfg,budget);
        elseif cfg(7)==-101
            cfg(7)=99;[u,stats]=buffer_unlocked(x,sample,z(1:32),cfg,budget);
        elseif cfg(7)==-102
            cfg(7)=99;[u,stats]=buffer_gate(x,sample,z(1:32),cfg,budget);
        elseif cfg(7)<0
            cfg(7)=-cfg(7);[u,stats]=buffer_mean(x,sample,z(1:32),cfg,budget);
        else
            [u,stats]=buffer_mpc(x,sample,z(1:32),cfg,budget);
        end
        prev=[u;stats;toc(tic0)];lastKey=key;
    end
    z(1:45)=prev;
end
knots=[0 20 40 60 90 135 200 300 430 600 800 1050 1300 1650 2000 2600];
if a(150)<1000000,knots(2)=27;end
i=min(15,find(knots<=sample,1,'last'));f=min(1,(sample-knots(i))/(knots(i+1)-knots(i)));
cmd=F*((1-f)*z(2*i-1:2*i)+f*z(2*i+1:2*i+2));
ref=mean(cmd)/a(10);delta=(cmd(1)-cmd(2))/(2*a(10));
end
