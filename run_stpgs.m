function run_stpgs(mode)
%RUN_STPGS Run the STPGS simulation or real-data experiment.
%
%   run_stpgs          % simulation experiment (default)
%   run_stpgs('sim')   % simulation experiment
%   run_stpgs('real')  % real Sentinel-1 experiment
%
%   All source files live under src/; data are read from data/simulation
%   or data/real. Results are written to results/simulation or results/real.

if nargin < 1 || isempty(mode)
    mode = 'sim';
end
mode = lower(char(mode));

base_dir = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(base_dir, 'src')));

cfg = stpgs_config(base_dir);

switch mode
    case {'sim', 'simulation'}
        cfg.experiment_mode = 'sim';
        run_stpgs_simulation(cfg);

    case 'real'
        cfg.experiment_mode = 'real';
        run_stpgs_real(cfg);

    otherwise
        error('Unknown mode "%s". Use "sim" or "real".', mode);
end
end
