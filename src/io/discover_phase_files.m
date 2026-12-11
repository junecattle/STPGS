function files = discover_phase_files(cfg)
files = dir(fullfile(cfg.phase_dir, cfg.phase_pattern));
files = files(~[files.isdir]);
if isempty(files), return; end
keys = cell(numel(files), 1);
for k = 1:numel(files)
    tok = regexp(files(k).name, '^(\d{8}_\d{8})', 'tokens', 'once');
    if isempty(tok), keys{k} = files(k).name; else, keys{k} = tok{1}; end
end
[~, ia] = unique(keys, 'stable');
files = files(ia);
end
