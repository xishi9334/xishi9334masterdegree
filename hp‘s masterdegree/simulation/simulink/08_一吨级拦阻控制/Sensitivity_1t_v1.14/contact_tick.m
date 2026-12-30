function [cmd,ref,z,delta]=contact_tick(t,q,v,obs,a,z)
% 状态来自对象积分器。直接使用 1000 kg 对象的 SI 状态。
persistent lastKey prev
assert(a(143)==1 && a(144)==1);
sample=round(t/a(1)); period=round(a(153)/a(1));
if mod(sample,period)==0 && sample<2600
    nodes=obs(9:36);
    x=[q(:);v(:);obs(1:2);obs([3 6]);obs([4 7]);obs([5 8]);obs(37:38);nodes([1:3 8:10 15:17 22:24])];
    cfg=[a(12) a(13) a(146) a(147) a(148) a(149) a(150) a(3)];
    budget=a(152);if sample==0,budget=a(151);end
    key=[sample;x;z(1:32);cfg(:);budget];
    if ~isequal(key,lastKey)
        tic0=tic;
        [u,stats]=buffer_mpc(x,sample,z(1:32),cfg,budget);
        prev=[u;stats;toc(tic0)];lastKey=key;
    end
    z(1:45)=prev;
end
knots=[0 20 40 60 90 135 200 300 430 600 800 1050 1300 1650 2000 2600];
knots(2)=27;
i=min(15,find(knots<=sample,1,'last'));f=min(1,(sample-knots(i))/(knots(i+1)-knots(i)));
cmd=((1-f)*z(2*i-1:2*i)+f*z(2*i+1:2*i+2));
ref=mean(cmd)/a(10);delta=(cmd(1)-cmd(2))/(2*a(10));
end
