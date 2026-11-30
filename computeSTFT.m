function [S_db, F, T] = computeSTFT(cfg, x, doPlot)
%COMPUTESTFT  Short-Time Fourier Transform magnitude spectrogram (dB).
%   Frames the (non-stationary) speech into short overlapping windows so
%   temporal information is preserved -- unlike one whole-utterance FFT.
%   S_db: [nBins x numFrames] power spectrogram in dB. doPlot optional.

if nargin < 3, doPlot = false; end
overlap = cfg.frameLen - cfg.hopLen;

% spectrogram returns complex STFT; keep the power spectrum (Signal Proc. TB)
[~,F,T,S] = spectrogram(x, cfg.win, overlap, cfg.nfft, cfg.fsTarget);
S_db = 10*log10(abs(S).^2 + eps);

if doPlot
    figure('Visible','off');
    imagesc(T, F, S_db); axis xy; colormap jet;
    xlabel('Time (s)'); ylabel('Frequency (Hz)');
    title('STFT Spectrogram'); colorbar;
end
end
