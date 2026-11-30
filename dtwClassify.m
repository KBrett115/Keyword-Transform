function pred = dtwClassify(cfg, seqTr, labTr, seqTe)
%DTWCLASSIFY  Template matching with Dynamic Time Warping on MFCC sequences.
%   Each test sequence is compared (multivariate DTW) against training
%   templates; the label of the nearest template is assigned.
%   Requires Signal Processing Toolbox (dtw).
%   O(Nte*Ntr) -> capped templates per class for speed (cfg.maxTemplatesPerClass).

cats = categories(labTr);

% ---- Subsample templates per class ---------------------------------------
keepIdx = false(numel(seqTr),1);
for c = 1:numel(cats)
    idx = find(labTr == cats{c});
    keepIdx(idx(1:min(cfg.maxTemplatesPerClass,end))) = true;
end
seqTrK = seqTr(keepIdx);  labTrK = labTr(keepIdx);

% ---- Classify by nearest-DTW template -------------------------------------
nte  = numel(seqTe);
pred = cell(nte,1);
for i = 1:nte
    best = inf;  bestLab = labTrK(1);
    for j = 1:numel(seqTrK)
        d = dtw(seqTe{i}, seqTrK{j});   % multivariate DTW distance
        if d < best
            best = d;  bestLab = labTrK(j);
        end
    end
    pred{i} = char(bestLab);
end
pred = categorical(pred, cats);
end
