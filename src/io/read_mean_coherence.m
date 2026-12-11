function [mean_coh, coh_mask] = read_mean_coherence(files, width, nlines, threshold, min_obs)
% Reproduce the original script's Step 8 mean-coherence mask.
cc_info = dir(fullfile(files(1).folder, '*.adf.cc'));
if isempty(cc_info)
    warning('No *.adf.cc files found in %s. Coherence mask disabled.', files(1).folder);
    mean_coh = ones(nlines, width);
    coh_mask = true(nlines, width);
    return;
end

cc_map = containers.Map('KeyType', 'char', 'ValueType', 'char');
for k = 1:numel(cc_info)
    [~, raw] = fileparts(cc_info(k).name);
    cc_map(raw) = fullfile(cc_info(k).folder, cc_info(k).name);
end

coh_stack = zeros(nlines, width);
coh_count = zeros(nlines, width);
n_matched = 0;
n_missed = 0;

for k = 1:numel(files)
    [~, ph_name] = fileparts(files(k).name);
    tok = regexp(ph_name, '^(\d{8}_\d{8})', 'tokens', 'once');
    if isempty(tok)
        n_missed = n_missed + 1;
        continue;
    end
    pair_key = [tok{1}, '.adf'];
    if ~cc_map.isKey(pair_key)
        n_missed = n_missed + 1;
        continue;
    end
    try
        cc_data = read_gamma_float32(cc_map(pair_key), width, nlines);
    catch
        n_missed = n_missed + 1;
        continue;
    end
    valid_cc = isfinite(cc_data) & (cc_data > 0) & (cc_data <= 1);
    coh_stack(valid_cc) = coh_stack(valid_cc) + cc_data(valid_cc);
    coh_count(valid_cc) = coh_count(valid_cc) + 1;
    n_matched = n_matched + 1;
end

if n_matched < min_obs
    warning('Only %d .cc files matched (min required: %d). Coherence mask disabled.', ...
        n_matched, min_obs);
    mean_coh = ones(nlines, width);
    coh_mask = true(nlines, width);
    return;
end

coh_count(coh_count == 0) = 1;
mean_coh = coh_stack ./ coh_count;
coh_mask = mean_coh >= threshold;
end
