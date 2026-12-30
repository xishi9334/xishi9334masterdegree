function beta=opposite_mix(a)
% 两个平滑过渡区，偏心 0.7 至 1.25 m、反向初始偏航 0 至 2°。
beta=max(0,min(1,(abs(a(12))-.7)/.55))*max(0,min(1,-sign(a(12))*rad2deg(a(13))/2));
end
