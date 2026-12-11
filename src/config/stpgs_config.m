function cfg = stpgs_config(base_dir)

cfg.experiment_mode = 'sim';           % 'sim' | 'real'

% --- simulation input -----------------------------------------------------
cfg.data_dir      = fullfile(base_dir, 'data');
cfg.sim_data_file = fullfile(cfg.data_dir, 'simulation', 'sim_interferograms.mat');
cfg.truth_file    = fullfile(cfg.data_dir, 'simulation', 'truth_reference.mat');

% --- real input -----------------------------------------------------------
cfg.real_data_dir = fullfile(base_dir, 'data', 'real');
cfg.phase_dir     = fullfile(cfg.real_data_dir, 'diff_dir2');
cfg.phase_pattern = '*.adf.diff';
cfg.mli_par_file  = fullfile(cfg.real_data_dir, 'MLI', '20220809.mli.par');
cfg.lt_fine_file  = fullfile(cfg.real_data_dir, 'DEM', '20220809.lt_fine');
cfg.dem_par_file  = fullfile(cfg.real_data_dir, 'DEM', 'seg_SRTM.dem.par');

% --- output ---------------------------------------------------------------
cfg.output_dir    = '';               % '' -> results/simulation or results/real
cfg.output_prefix = 'STPGS';
cfg.output.save_raw_response = false;       % keep only normalized result
cfg.output.save_diagnostics = false;        % do not write diagnostic panels
cfg.output.show_simulation_truth_boundary = false; % truth overlay off by default
cfg.real.coherence_mask_enable = false;    % off by default, as in the original script
cfg.real.coherence_threshold = 0.50;
cfg.real.coherence_min_obs = 5;
cfg.real.use_low_obs_mask = true;
cfg.base_dir = base_dir;

% --- STPGS parameters -----------------------------------------------------
cfg.step_size             = 3;        % symmetric +/-s pixels
cfg.grad_medfilt_size     = [3 3];    % median filter on stacked E/S gradients
cfg.tensor_window         = 5;        % Gaussian structure-tensor window
cfg.coherence_power       = 0.8;      % directional-coherence exponent
cfg.response_weights_enable = true;   % master switch for coherence + penalty
cfg.coherence_enable      = true;
cfg.spatial_penalty_enable = true;
cfg.energy_gate_enable    = false;
cfg.energy_gate_threshold = 0.5;
cfg.post_medfilt_enable   = true;
cfg.post_medfilt_size     = [3 3];

% --- evaluation (simulation only) ----------------------------------------
cfg.eval.max_fpr            = 0.01;
cfg.eval.target_recall      = 0.90;
cfg.eval.boundary_tolerance = 3;
cfg.eval.common_margin      = 20;
cfg.eval.extra_margin       = 0;

% --- export ---------------------------------------------------------------
cfg.nodata_value = -9999;
end
