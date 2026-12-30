function cfg = fb_tcp_cfg()
cfg.host = '127.0.0.1';
cfg.port = 9002;
global fh;cfg.step = fh;
cfg.endTime = 1;
cfg.connectTimeoutMs = 10000;
cfg.readTimeoutMs = 60000; % Set to 0 for an unlimited pause
cfg.rxNames = {'in0', 'in1'};
cfg.rxWidths = [1 1];
cfg.txNames = {'out0', 'out1'};
cfg.txWidths = [1 1];
cfg.initialTx = zeros(1,sum(cfg.txWidths));
end
