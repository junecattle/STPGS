function run_stpgs_real(cfg)

fprintf('\n=========================================================\n');
fprintf(' STPGS real-data experiment\n');
fprintf('=========================================================\n');

mli_par = read_gamma_mli_par(cfg.mli_par_file);
dem_par = read_gamma_dem_par(cfg.dem_par_file);
nrows = mli_par.azimuth_lines;
ncols = mli_par.range_samples;

files = discover_phase_files(cfg);
n_ifgs = numel(files);
if n_ifgs == 0
    error('No wrapped phase files found in %s (%s).', cfg.phase_dir, cfg.phase_pattern);
end

[fmt, bytes_per_pixel] = detect_phase_format(files(1), nrows, ncols);
cfg.data_format = fmt;

fprintf('  Phase dir     : %s\n', cfg.phase_dir);
fprintf('  Radar grid    : %d x %d\n', nrows, ncols);
fprintf('  Interferograms: %d (%s)\n', n_ifgs, fmt);

for k = 1:n_ifgs
    validate_gamma_size(fullfile(files(k).folder, files(k).name), ...
        ncols, nrows, bytes_per_pixel);
end

read_phase = @(k) read_wrapped_phase( ...
    fullfile(files(k).folder, files(k).name), ncols, nrows, fmt);
[Phi, diag] = stpgs_core(cfg, nrows, ncols, n_ifgs, read_phase, true);

% Coherence mask is applied to the response only, exactly as in the
% original script: it does not alter the phase input or the STPGS core.
if cfg.real.coherence_mask_enable
    [mean_coherence, coherence_mask] = read_mean_coherence( ...
        files, ncols, nrows, cfg.real.coherence_threshold, cfg.real.coherence_min_obs);
else
    mean_coherence = [];
    coherence_mask = true(nrows, ncols);
end

if cfg.real.use_low_obs_mask
    low_obs_mask = ~diag.low_obs;
else
    low_obs_mask = true(nrows, ncols);
end
combined_mask = low_obs_mask & coherence_mask;

Phi_norm = normalize_response(Phi);
Phi_masked = Phi;
Phi_norm_masked = Phi_norm;
Phi_masked(~combined_mask) = NaN;
Phi_norm_masked(~combined_mask) = NaN;

% Geocode with the GAMMA lookup table. Keep the full geographic frame;
% the original real-data product is not cropped to the radar footprint.
[range_lut, az_lut] = read_gamma_lut(cfg.lt_fine_file, dem_par.width, dem_par.nlines);
r_idx  = round(range_lut + 1);
az_idx = round(az_lut + 1);
valid_lut = isfinite(range_lut) & isfinite(az_lut) & ...
    ~(range_lut == 0 & az_lut == 0) & ...
    (r_idx >= 1) & (r_idx <= ncols) & ...
    (az_idx >= 1) & (az_idx <= nrows);
lin_idx = sub2ind([nrows, ncols], az_idx(valid_lut), r_idx(valid_lut));

geo_Phi = nan(dem_par.nlines, dem_par.width);
geo_Phi_rad = nan(dem_par.nlines, dem_par.width);
geo_Phi(valid_lut) = Phi_norm_masked(lin_idx);
geo_Phi_rad(valid_lut) = Phi_masked(lin_idx);

lat_north_edge = dem_par.corner_lat - dem_par.post_lat / 2;
lat_south_edge = dem_par.corner_lat + (dem_par.nlines - 0.5) * dem_par.post_lat;
lon_west_edge  = dem_par.corner_lon - dem_par.post_lon / 2;
lon_east_edge  = dem_par.corner_lon + (dem_par.width  - 0.5) * dem_par.post_lon;
lat_limits = [min(lat_south_edge, lat_north_edge), max(lat_south_edge, lat_north_edge)];
lon_limits = [min(lon_west_edge, lon_east_edge), max(lon_west_edge, lon_east_edge)];

out = cfg.output_dir;
if isempty(out), out = fullfile(cfg.base_dir, 'results', 'real'); end
if ~exist(out, 'dir'), mkdir(out); end

R = make_geo_rasterref(lat_limits, lon_limits, size(geo_Phi));
write_numeric_geotiff(fullfile(out, [cfg.output_prefix, '_normalized.tif']), ...
    geo_Phi, R, cfg.nodata_value, 'STPGS normalized response [0,1]');
if cfg.output.save_raw_response
    write_numeric_geotiff(fullfile(out, [cfg.output_prefix, '_rad.tif']), ...
        geo_Phi_rad, R, cfg.nodata_value, 'STPGS raw response (rad)');
end

save_geo_png(geo_Phi, fullfile(out, [cfg.output_prefix, '_response.png']), ...
    'STPGS normalized response', [0 1]);

result = struct();
result.Phi = Phi;
result.Phi_norm = Phi_norm;
result.geo_Phi = single(geo_Phi);
if cfg.output.save_raw_response
    result.geo_Phi_rad = single(geo_Phi_rad);
end
result.coherence_mask_enable = cfg.real.coherence_mask_enable;
result.coherence_threshold = cfg.real.coherence_threshold;
result.mean_coherence = single(mean_coherence);
result.coherence_mask = coherence_mask;
result.low_obs_mask_enable = cfg.real.use_low_obs_mask;
result.low_obs_mask = low_obs_mask;
result.valid_mask = combined_mask;
result.lat_limits = lat_limits;
result.lon_limits = lon_limits;
result.radar_rows = nrows;
result.radar_cols = ncols;
result.geo_rows = size(geo_Phi, 1);
result.geo_cols = size(geo_Phi, 2);
result.n_ifgs = n_ifgs;
result.cfg = cfg;
result.dem_par = dem_par;
result.mli_par = mli_par;
result.timestamp = datestr(now);

save(fullfile(out, [cfg.output_prefix, '_real.mat']), '-struct', 'result', '-v7.3');
if cfg.output.save_diagnostics
    save_diag_png(diag, fullfile(out, [cfg.output_prefix, '_diagnostics.png']));
else
    delete_if_exists(fullfile(out, [cfg.output_prefix, '_diagnostics.png']));
end

fprintf('  Coherence mask: %s (threshold %.2f, min obs %d)\n', ...
    string(cfg.real.coherence_mask_enable), cfg.real.coherence_threshold, cfg.real.coherence_min_obs);
fprintf('  Valid geocoded pixels: %.1f%%\n', ...
    100 * sum(isfinite(geo_Phi(:))) / numel(geo_Phi));
fprintf('  Outputs written to: %s\n', out);
end

