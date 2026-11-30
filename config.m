function cfg = config()
%CONFIG  Central parameters for the keyword-spotting pipeline.
%   Compatible with MATLAB R2018b. Edit paths/parameters here only.

% ---- Data -------------------------------------------------------------
% Layout: <dataRoot>/<keyword>/<file>.wav  (one folder per keyword)
cfg.dataRoot   = 'data/speech_commands_subset';
cfg.keywords   = {'yes','no','up','down','left','right','stop','go'};
cfg.fsTarget   = 16000;    % Hz
cfg.maxDurSec  = 0.8;      % pad/trim every clip to this length

% ---- Framing / STFT ----------------------------------------------------
cfg.frameLenMs = 25;       % frame length (ms)
cfg.hopLenMs   = 10;       % hop size (ms)
cfg.frameLen   = round(cfg.frameLenMs/1000*cfg.fsTarget);  % samples
cfg.hopLen     = round(cfg.hopLenMs /1000*cfg.fsTarget);
cfg.win        = hamming(cfg.frameLen,'periodic');
cfg.nfft       = 2^nextpow2(cfg.frameLen);

% ---- MFCC (implemented manually -> no Audio Toolbox required) ----------
cfg.numCoeffs  = 13;       % cepstral coefficients to keep
cfg.numBands   = 40;       % mel filterbank bands
cfg.fMinHz     = 0;        % mel filterbank lower edge
cfg.fMaxHz     = cfg.fsTarget/2;   % upper edge (Nyquist)
cfg.preEmph    = 0.97;     % pre-emphasis coefficient (0 = off)

% ---- Classification ------------------------------------------------------
cfg.useDeltas    = true;   % append delta + delta-delta to MFCC
cfg.holdoutRatio = 0.2;    % train/test split (stratified)
cfg.svmKernel    = 'rbf';       % 'linear' or 'rbf' (try both in tuning)
cfg.knnK         = 7;
cfg.maxTemplatesPerClass = 40;     % DTW speed cap
cfg.svmBox       = 10;             % GSC Box tuning optimal

% ---- Output --------------------------------------------------------------
cfg.outDir = 'results';
if ~exist(cfg.outDir,'dir'), mkdir(cfg.outDir); end
end
