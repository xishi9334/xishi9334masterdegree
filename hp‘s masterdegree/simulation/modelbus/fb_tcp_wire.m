function result = fb_tcp_wire(action, cfg, peer, index, values)
% The desktop speaks TEC2 in network byte order. Java streams read exactly
% one primitive even when TCP splits a frame across multiple packets.
magic = int32(hex2dec('54454332'));
global ticks traces syncRead
persistent saved
result = struct();
if strcmp(action,'open'),saved=[];end
if strcmp(action,'receive') && ~isempty(saved)
 result=saved;saved=[];return
end
switch action
    case 'open'
        socket = javaObject('java.net.Socket');
        try
            address = javaObject('java.net.InetSocketAddress', cfg.host, int32(cfg.port));
            for attempt=1:120
                try
                    socket = javaObject('java.net.Socket');
                    socket.connect(address, int32(500));break
                catch issue
                    socket.close();if attempt==120,rethrow(issue);end;pause(.1);
                end
            end
            socket.setTcpNoDelay(true);
            socket.setSoTimeout(int32(cfg.readTimeoutMs));
            result.socket = socket;
            result.tx = javaObject('java.io.DataOutputStream', ...
                javaObject('java.io.BufferedOutputStream', socket.getOutputStream()));
            result.rx = javaObject('java.io.DataInputStream', ...
                javaObject('java.io.BufferedInputStream', socket.getInputStream()));
        catch problem
            socket.close();
            error('Thmiuler:Connect','Cannot connect to %s:%d. %s', cfg.host, cfg.port, problem.message);
        end
    case 'send'
        if ~isnumeric(values) || ~isreal(values) || numel(values) ~= sum(cfg.txWidths)
            error('Thmiuler:Shape','Expected %d real outgoing values.', sum(cfg.txWidths));
        end
        tx = peer.tx;
        tx.writeInt(magic); tx.writeInt(int32(1)); tx.writeInt(int32(1));
        tx.writeInt(int32(numel(values))); tx.writeLong(int64(index));
        tx.writeDouble(max(0, index - 1) * cfg.step);
        tx.writeDouble(index * cfg.step);
        tx.writeDouble(cfg.step);
        for k = 1:numel(values)
            tx.writeDouble(double(values(k)));
        end
        ticks=tic;tx.flush();
        if syncRead && index>0
            saved=fb_tcp_wire('receive',cfg,peer,index,[]);
        end
    case 'receive'
        if index == 0
            % The other industrial clients may be started manually.
            peer.socket.setSoTimeout(int32(15000));
            restoreTimeout = onCleanup(@() peer.socket.setSoTimeout(int32(cfg.readTimeoutMs))); %#ok<NASGU>
        end
        rx = peer.rx;
        if rx.readInt() ~= magic || rx.readInt() ~= 1
            error('Thmiuler:Protocol','Invalid TEC2 response header.');
        end
        flags = uint32(rx.readInt());
        count = double(rx.readInt());
        frame = double(rx.readLong());
        t0 = rx.readDouble(); t1 = rx.readDouble(); dt = rx.readDouble();
        if bitand(flags, uint32(4))
            error('Thmiuler:RemoteStop','Thmiuler stopped the coupled simulation after an error.');
        end
        result.stopped = bitand(flags, uint32(2)) ~= 0;
        result.time = t1;
        result.values = [];
        if result.stopped
            if count ~= 0, error('Thmiuler:Protocol','Invalid stop frame.'); end
            return
        end
        if count ~= sum(cfg.rxWidths) || frame ~= index || ...
                ~all(isfinite([t0 t1 dt])) || dt < 0 || t1 < t0
            error('Thmiuler:Protocol','Unexpected response for frame %d.', index);
        end
        result.values = zeros(1, count);
        for k = 1:count
            result.values(k) = rx.readDouble();
        end
        traces(index+1,:)=[index t1 toc(ticks)*1e3 result.values];
    otherwise
        error('Thmiuler:Action','Unknown TCP action.');
end
end

