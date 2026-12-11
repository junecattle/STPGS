function par = read_gamma_mli_par(filename)
    par = struct();
    fid = fopen(filename, 'r');
    if fid < 0, error('Cannot open MLI par file: %s', filename); end

    while ~feof(fid)
        line = strtrim(fgets(fid));
        if isempty(line) || line(1) == '#' || line(1) == '%', continue; end
        parts = regexp(line, '^(\w+):\s*(.*)', 'tokens', 'once');
        if ~isempty(parts) && numel(parts) >= 2
            key = parts{1};
            num_str = regexp(strtrim(parts{2}), ...
                '^([-+]?\d*\.?\d+(?:[eE][-+]?\d+)?)', 'match', 'once');
            if ~isempty(num_str)
                val = str2double(num_str);
                if ~isnan(val), par.(key) = val; end
            end
        end
    end
    fclose(fid);

    % Canonical names
    if ~isfield(par, 'range_samples')
        if isfield(par, 'range_samp'), par.range_samples = par.range_samp;
        elseif isfield(par, 'width'),   par.range_samples = par.width; end
    end
    if ~isfield(par, 'azimuth_lines')
        if isfield(par, 'azimuth_samp'), par.azimuth_lines = par.azimuth_samp;
        elseif isfield(par, 'nlines'),    par.azimuth_lines = par.nlines; end
    end

    if ~isfield(par, 'range_samples') || ~isfield(par, 'azimuth_lines')
        error('Missing range_samples or azimuth_lines in: %s', filename);
    end
end
