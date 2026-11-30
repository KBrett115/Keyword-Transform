function coeffs = computeMFCC(cfg, x)
%COMPUTEMFCC  Mel-Frequency Cepstral Coefficients, implemented manually.
%   Pipeline: pre-emphasis -> framing -> window -> FFT power spectrum ->
%             mel filterbank -> log -> DCT -> keep first numCoeffs.
%   coeffs: [numFrames x D]; D = numCoeffs, or 3*numCoeffs if useDeltas.
%   No Audio Toolbox required (uses only base FFT/DCT/BUFFER).

% ---- 1) Pre-emphasis (boost high frequencies) ---------------------------
if cfg.preEmph > 0
    x = filter([1 -cfg.preEmph], 1, x);
end

% ---- 2) Framing + windowing ----------------------------------------------
overlap = cfg.frameLen - cfg.hopLen;
frames  = buffer(x, cfg.frameLen, overlap, 'nodelay');   % [frameLen x nFrames]
frames  = bsxfun(@times, frames, cfg.win);

% ---- 3) Power spectrum (positive frequencies) -----------------------------
S = abs(fft(frames, cfg.nfft, 1)).^2;                    % [nfft x nFrames]
S = S(1:cfg.nfft/2+1, :);                                % [nBins x nFrames]

% ---- 4) Mel filterbank ------------------------------------------------------
H = melFilterbank(cfg);                                  % [numBands x nBins]
E = H * S;                                               % [numBands x nFrames]

% ---- 5) Log + DCT ------------------------------------------------------------
logE = log(E + eps);
C    = dct(logE);                                        % [numBands x nFrames]
C    = C(1:cfg.numCoeffs, :).';                          % [nFrames x numCoeffs]

% ---- 6) Optional delta + delta-delta ------------------------------------------
if cfg.useDeltas
    D  = localDelta(C);
    DD = localDelta(D);
    coeffs = [C, D, DD];
else
    coeffs = C;
end
end

% =========================================================================
function H = melFilterbank(cfg)
%MELFILTERBANK  Triangular mel-spaced filterbank matrix [numBands x nBins].
nBins = cfg.nfft/2 + 1;
hz2mel = @(f) 2595*log10(1 + f/700);
mel2hz = @(m) 700*(10.^(m/2595) - 1);

mPts  = linspace(hz2mel(cfg.fMinHz), hz2mel(cfg.fMaxHz), cfg.numBands+2);
hzPts = mel2hz(mPts);
bins  = floor(hzPts / cfg.fsTarget * cfg.nfft) + 1;   % 1-based FFT bins
bins  = max(min(bins, nBins), 1);

H = zeros(cfg.numBands, nBins);
for m = 1:cfg.numBands
    fL = bins(m);  fC = bins(m+1);  fR = bins(m+2);
    if fC <= fL, fC = fL + 1; end
    if fR <= fC, fR = fC + 1; end
    for b = fL:fC
        H(m,b) = (b - fL) / (fC - fL);                       % rising slope
    end
    for b = fC:fR
        H(m,b) = max(H(m,b), (fR - b) / (fR - fC));          % falling slope
    end
end
end

% =========================================================================
function d = localDelta(c)
%LOCALDELTA  Temporal derivative of a [nFrames x nDim] feature matrix.
[N, ~] = size(c);
pad = 2;
ce = [repmat(c(1,:),pad,1); c; repmat(c(end,:),pad,1)];   % replicate-pad in time
d  = zeros(size(c));
den = 0; for n = 1:pad, den = den + 2*n^2; end
for t = 1:N
    num = 0;
    for n = 1:pad
        num = num + n * (ce(t+pad+n,:) - ce(t+pad-n,:));
    end
    d(t,:) = num / den;
end
end
