function compareFFTvsSTFT(cfg, files)
%COMPAREFFTVSSTFT  Justify short-time analysis.
%   A single whole-utterance FFT collapses time: two keywords with similar
%   spectral envelope but different temporal order look alike. The STFT
%   spectrogram keeps the time axis and separates them. Produces one figure
%   used in the report to motivate STFT/MFCC over a plain FFT.

[x, fs] = audioread(files{1});           % take one example clip
x = preprocessAudio(cfg, x, fs);

% ---- Whole-utterance FFT magnitude ---------------------------------------
Xf  = abs(fft(x));
fAx = (0:numel(x)-1)*(cfg.fsTarget/numel(x));
half = 1:floor(numel(x)/2);

% ---- STFT spectrogram ------------------------------------------------------
[S_db, F, T] = computeSTFT(cfg, x, false);

% ---- Plot side by side ------------------------------------------------------
fig = figure('Visible','off','Position',[100 100 1000 380]);
subplot(1,2,1);
plot(fAx(half), 20*log10(Xf(half)+eps)); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Whole-utterance FFT (time lost)');

subplot(1,2,2);
imagesc(T, F, S_db); axis xy; colormap jet;
xlabel('Time (s)'); ylabel('Frequency (Hz)');
title('STFT Spectrogram (time kept)'); colorbar;

sgtitle('Why short-time analysis? FFT vs STFT');
saveas(fig, fullfile(cfg.outDir,'fft_vs_stft.png'));
close(fig);
fprintf('Saved %s\n', fullfile(cfg.outDir,'fft_vs_stft.png'));
end
