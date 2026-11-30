function acc = evaluateModel(Ytrue, Ypred, tag, cfg)
%EVALUATEMODEL  Recognition accuracy + confusion matrix (saved to results/).

Ytrue = categorical(Ytrue);
Ypred = categorical(Ypred, categories(Ytrue));
acc = mean(Ytrue == Ypred);
fprintf('[%s]  accuracy = %.2f%%  (%d/%d)\n', tag, 100*acc, nnz(Ytrue==Ypred), numel(Ytrue));

fig = figure('Visible','off');
confusionchart(Ytrue, Ypred, 'Title', sprintf('%s  (acc = %.1f%%)', tag, 100*acc));
saveas(fig, fullfile(cfg.outDir, ['confusion_' matlab.lang.makeValidName(tag) '.png']));
close(fig);
end
