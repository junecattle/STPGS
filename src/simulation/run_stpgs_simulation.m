function run_stpgs_simulation(cfg)

if exist(cfg.sim_data_file, 'file') ~= 2
    error('Simulation file not found: %s', cfg.sim_data_file);
end
if exist(cfg.truth_file, 'file') ~= 2
    error('Truth file not found: %s', cfg.truth_file);
end

fprintf('\n=========================================================\n');
fprintf(' STPGS simulation experiment\n');
fprintf('=========================================================\n');

S = load(cfg.sim_data_file);
sim = S;
truth = load(cfg.truth_file);

nrows  = sim.meta.nrows;
ncols  = sim.meta.ncols;
n_ifgs = sim.meta.n_pairs;

fprintf('  Data          : %s\n', cfg.sim_data_file);
fprintf('  Grid          : %d x %d\n', nrows, ncols);
fprintf('  Interferograms: %d\n', n_ifgs);

read_noisy = @(k) double(sim.ifgrams_wrapped(:, :, k));
[Phi, diag] = stpgs_core(cfg, nrows, ncols, n_ifgs, read_noisy, true);

% Clean deformation-only reference for NRMSE.
read_clean = @(k) clean_phase_pair(sim.deformation_phase_ts, sim.meta.pair_list, k);
[Phi_clean, ~] = stpgs_core(cfg, nrows, ncols, n_ifgs, read_clean, false);

Phi_norm = normalize_response(Phi);

[truth, domain] = pgs_prepare_evaluation(truth, sim, cfg.eval.common_margin);
domain = domain & ~diag.low_obs;
opts = cfg.eval;
metrics = pgs_evaluate(Phi, truth, domain, opts);
metrics.NRMSE = pgs_paired_nrmse(Phi_clean, Phi, domain);

metrics_out = struct('CNR', metrics.CNR, 'NRMSE', metrics.NRMSE, ...
    'AP', metrics.AP, 'RecallAtFPR', metrics.RecallAtFPR);
T = table(metrics_out.CNR, metrics_out.NRMSE, metrics_out.AP, metrics_out.RecallAtFPR, ...
    'VariableNames', {'CNR','NRMSE','AP','RecallAtFPR'});

fprintf('\n  STPGS metrics\n');
fprintf('    CNR            : %.4f\n', metrics.CNR);
fprintf('    NRMSE          : %.4f\n', metrics.NRMSE);
fprintf('    AP             : %.4f\n', metrics.AP);
fprintf('    RecallAtFPR    : %.4f\n', metrics.RecallAtFPR);

out = cfg.output_dir;
if isempty(out), out = fullfile(cfg.base_dir, 'results', 'simulation'); end
if ~exist(out, 'dir'), mkdir(out); end

result = struct();
result.Phi = Phi;
result.Phi_norm = Phi_norm;
result.diagnostics = diag;
result.metrics = metrics_out;
result.truth = truth;
result.cfg = cfg;
result.n_ifgs = n_ifgs;
result.timestamp = datestr(now);

save(fullfile(out, 'STPGS_simulation.mat'), '-struct', 'result', '-v7.3');
writetable(T, fullfile(out, 'STPGS_simulation_metrics.csv'));

if cfg.output.show_simulation_truth_boundary
    boundary = truth.truth_boundary;
else
    boundary = [];
end
if cfg.output.save_raw_response
    clim = prctile(Phi(isfinite(Phi)), [1 99]);
    save_response_png(Phi, fullfile(out, 'STPGS_simulation_response.png'), ...
        'STPGS response (rad)', clim, []);
else
    delete_if_exists(fullfile(out, 'STPGS_simulation_response.png'));
end
save_response_png(Phi_norm, fullfile(out, 'STPGS_simulation_response_norm.png'), ...
    'STPGS normalized response', [0 1], boundary);
if cfg.output.save_diagnostics
    save_diag_png(diag, fullfile(out, 'STPGS_simulation_diagnostics.png'));
else
    delete_if_exists(fullfile(out, 'STPGS_simulation_diagnostics.png'));
end

fprintf('\n  Outputs written to: %s\n', out);
end

