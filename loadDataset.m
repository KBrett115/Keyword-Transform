function [files, labels] = loadDataset(cfg)
%LOADDATASET  Recursively scan cfg.dataRoot for keyword subfolders of .wav.
%   Returns files (cellstr of full paths) and labels (categorical).
%   Uses only DIR, so no Audio Toolbox is required (R2018b-friendly).

files  = {};
labels = {};
for k = 1:numel(cfg.keywords)
    kw = cfg.keywords{k};
    d  = dir(fullfile(cfg.dataRoot, kw, '*.wav'));
    for i = 1:numel(d)
        files{end+1,1}  = fullfile(d(i).folder, d(i).name);
        labels{end+1,1} = kw;
    end
end
if isempty(files)
    error('No .wav found under "%s" for the given keywords. Check cfg.dataRoot.', cfg.dataRoot);
end
labels = categorical(labels, cfg.keywords);   % fixed class order
fprintf('Loaded %d files across %d keywords.\n', numel(files), numel(cfg.keywords));
end
