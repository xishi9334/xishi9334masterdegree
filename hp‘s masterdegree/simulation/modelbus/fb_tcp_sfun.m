function fb_tcp_sfun(block)
cfg = fb_tcp_cfg();
block.NumDialogPrms = 0;
block.NumInputPorts = numel(cfg.txWidths);
block.NumOutputPorts = numel(cfg.rxWidths);
for k = 1:block.NumInputPorts
    block.InputPort(k).Dimensions = cfg.txWidths(k);
    block.InputPort(k).DatatypeID = 0;
    block.InputPort(k).Complexity = 'Real';
    block.InputPort(k).DirectFeedthrough = false;
end
for k = 1:block.NumOutputPorts
    block.OutputPort(k).Dimensions = cfg.rxWidths(k);
    block.OutputPort(k).DatatypeID = 0;
    block.OutputPort(k).Complexity = 'Real';
end
block.SampleTimes = [cfg.step 0];
block.SimStateCompliance = 'DisallowSimState';
block.RegBlockMethod('PostPropagationSetup', @workWidths);
block.RegBlockMethod('Start', @startBlock);
block.RegBlockMethod('Outputs', @outputs);
block.RegBlockMethod('Update', @update);
block.RegBlockMethod('Terminate', @terminate);
end

function workWidths(b)
b.NumDworks = 1;
b.Dwork(1).Name = 'nextFrame';
b.Dwork(1).Dimensions = 1;
b.Dwork(1).DatatypeID = 0;
b.Dwork(1).Complexity = 'Real';
b.Dwork(1).UsedAsDiscState = true;
end

function startBlock(b)
cfg = fb_tcp_cfg();
p = fb_tcp_wire('open', cfg);
fb_tcp_wire('send', cfg, p, 0, cfg.initialTx);
b.Dwork(1).Data = 1;
s = struct('peer',p,'cfg',cfg,'sentAt',0,'pending',true,'stopped',false, ...
    'values',zeros(1,sum(cfg.rxWidths)));
session(b.BlockHandle, 'set', s);
end

function outputs(b)
s = session(b.BlockHandle, 'get');
% All Start callbacks announce their initial values before Outputs waits.
if s.pending && (b.CurrentTime > s.sentAt || b.CurrentTime == 0)
    reply = fb_tcp_wire('receive', s.cfg, s.peer, b.Dwork(1).Data-1);
    s.pending = false;
    if reply.stopped
        s.stopped = true;
        set_param(bdroot(b.BlockHandle), 'SimulationCommand', 'stop');
    else
        s.values = reply.values;
        if reply.time >= s.cfg.endTime - max(1e-12, abs(s.cfg.endTime)*1e-12)
            s.stopped = true;
            set_param(bdroot(b.BlockHandle), 'SimulationCommand', 'stop');
        end
    end
    session(b.BlockHandle, 'set', s);
end
first = 1;
for k = 1:b.NumOutputPorts
    width = s.cfg.rxWidths(k);
    b.OutputPort(k).Data = reshape(s.values(first:first+width-1),[],1);
    first = first + width;
end
end

function update(b)
s = session(b.BlockHandle, 'get');
if s.stopped || s.pending || b.CurrentTime <= s.sentAt, return; end
tx = zeros(1,sum(s.cfg.txWidths));
first = 1;
for k = 1:b.NumInputPorts
    width = s.cfg.txWidths(k);
    tx(first:first+width-1) = reshape(b.InputPort(k).Data,1,[]);
    first = first + width;
end
frame = b.Dwork(1).Data;
fb_tcp_wire('send', s.cfg, s.peer, frame, tx);
b.Dwork(1).Data = frame + 1;
s.sentAt = b.CurrentTime;
s.pending = true;
session(b.BlockHandle, 'set', s);
end

function terminate(b)
s = session(b.BlockHandle, 'remove');
if ~isempty(s)
    cleanup = onCleanup(@() s.peer.socket.close()); %#ok<NASGU>
    frame = b.Dwork(1).Data - 1;
    tolerance = 8 * eps(s.cfg.endTime);
    if s.pending && ~s.stopped && frame * s.cfg.step >= s.cfg.endTime - tolerance
        fb_tcp_wire('receive', s.cfg, s.peer, frame);
    end
end
end

function value = session(handle, action, value)
persistent active
if isempty(active), active = containers.Map('KeyType','double','ValueType','any'); end
switch action
    case 'set'
        active(handle) = value;
    case 'get'
        value = active(handle);
    case 'remove'
        value = [];
        if isKey(active,handle)
            value = active(handle);
            remove(active,handle);
        end
end
end

