function mdl = trainClassifiers(cfg, Xtr, Ytr)
%TRAINCLASSIFIERS  Train SVM and KNN on fixed-length aggregated features.
%   Features are standardized inside each learner. For >2 keywords the SVM
%   uses a one-vs-one ECOC wrapper around binary SVM learners.
%   Requires Statistics and Machine Learning Toolbox.

% ---- SVM (multi-class via ECOC) ----------------------------------------
t = templateSVM('KernelFunction',cfg.svmKernel, ...
                'Standardize',true, ...
                'KernelScale','auto');
mdl.svm = fitcecoc(Xtr, Ytr, 'Learners',t, 'Coding','onevsone');

% ---- KNN -----------------------------------------------------------------
mdl.knn = fitcknn(Xtr, Ytr, ...
    'NumNeighbors',cfg.knnK, ...
    'Standardize',true, ...
    'Distance','euclidean');
end
