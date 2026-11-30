function main()
%MAIN  End-to-end keyword-spotting experiment (R2018b-compatible):
%   data -> preprocess -> STFT/MFCC -> {DTW, SVM, KNN} -> evaluation.
%   Run section by section (%%) while developing.

cfg = config();
rng(42);  % reproducible split

%% 1) Load dataset (folder-per-keyword)
[files, labels] = loadDataset(cfg);

%% 2) Features: fixed-length vectors (SVM/KNN) + MFCC sequences (DTW)
[featTbl, mfccSeqs] = buildFeatures(cfg, files, labels);
save(fullfile(cfg.outDir,'features.mat'),'featTbl','mfccSeqs');

%% 3) Stratified train/test split
cv = cvpartition(featTbl.Label,'HoldOut',cfg.holdoutRatio);
Xtr = featTbl{cv.training,1:end-1};  Ytr = featTbl.Label(cv.training);
Xte = featTbl{cv.test,    1:end-1};  Yte = featTbl.Label(cv.test);
seqTr = mfccSeqs(cv.training);       seqTe = mfccSeqs(cv.test);
labTr = Ytr;                         labTe = Yte;

%% 4) Classifiers ------------------------------------------------------------
% 4a) DTW template-matching baseline (uses MFCC *sequences*)
predDTW = dtwClassify(cfg, seqTr, labTr, seqTe);
evaluateModel(labTe, predDTW, 'DTW baseline', cfg);

% 4b) SVM and KNN on aggregated fixed-length features
mdl = trainClassifiers(cfg, Xtr, Ytr);
evaluateModel(labTe, predict(mdl.svm,Xte), ['SVM (' cfg.svmKernel ')'], cfg);
evaluateModel(labTe, predict(mdl.knn,Xte), ['KNN (k=' num2str(cfg.knnK) ')'], cfg);

%% 5) DSP justification: whole-utterance FFT vs STFT spectrogram
compareFFTvsSTFT(cfg, files);   % saves results/fft_vs_stft.png
end
