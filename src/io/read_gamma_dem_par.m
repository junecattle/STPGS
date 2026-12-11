function par = read_gamma_dem_par(filename)
    par = struct();
    fid = fopen(filename, 'r');
    if fid < 0, error('Cannot open DEM par file: %s', filename); end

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

    required = {'width', 'nlines', 'corner_lat', 'corner_lon', ...
                'post_lat', 'post_lon'};
    for i = 1:length(required)
        if ~isfield(par, required{i})
            error('Missing field "%s" in: %s', required{i}, filename);
        end
    end
end
