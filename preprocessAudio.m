function x = preprocessAudio(cfg, x, fs)
%PREPROCESSAUDIO  Mono -> resample -> normalize -> fixed length.
%   x: input audio (vector or NxC), fs: its sample rate. Returns column vector.

if size(x,2) > 1, x = mean(x,2); end          % downmix to mono
if fs ~= cfg.fsTarget
    x = resample(x, cfg.fsTarget, fs);        % uniform rate (Signal Proc. TB)
end
x = x(:);

% Peak normalize (simple and robust for clean keyword datasets)
m = max(abs(x));
if m > 0, x = x/m; end

% Pad with zeros or trim to exactly maxDurSec seconds
N = round(cfg.maxDurSec*cfg.fsTarget);
if numel(x) < N
    x = [x; zeros(N-numel(x),1)];
else
    x = x(1:N);
end
end
