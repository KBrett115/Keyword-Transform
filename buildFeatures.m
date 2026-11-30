function [featTbl, mfccSeqs] = buildFeatures(cfg, files, labels)
%BUILDFEATURES  Walk every file once and produce:
%   featTbl  : table [N x (D+1)] fixed-length feature vectors + Label
%              (per-coefficient mean & std over time) -> for SVM / KNN.
%   mfccSeqs : cell  {N x 1} of [numFrames x D] sequences -> for DTW.
%
% Why two representations? SVM/KNN need fixed-length input, so the MFCC
% sequence is collapsed by temporal statistics; DTW compares variable-
% length sequences directly and needs no aggregation.

n = numel(files);
mfccSeqs = cell(n,1);
Dper = cfg.numCoeffs;  if cfg.useDeltas, Dper = 3*Dper; end
aggRows  = zeros(n, 2*Dper);          % mean + std

for i = 1:n
    [x, fs] = audioread(files{i});
    x   = preprocessAudio(cfg, x, fs);
    seq = computeMFCC(cfg, x);        % [numFrames x D]
    mfccSeqs{i} = seq;
    aggRows(i,:) = [mean(seq,1), std(seq,0,1)];
end

featTbl = array2table(aggRows);
featTbl.Label = labels(:);
fprintf('Built features: %d samples, %d dims (fixed) + MFCC sequences.\n', n, size(aggRows,2));
end
