function [Phi, diag] = stpgs_core(cfg, nrows, ncols, n_ifgs, read_phase, verbose)

if nargin < 6, verbose = true; end
if verbose
    fprintf('\n[STPGS] step=%d px, tensor window=%d px\n', ...
        cfg.step_size, cfg.tensor_window);
end

s = cfg.step_size;
accE = zeros(nrows, ncols);
accS = zeros(nrows, ncols);
count = zeros(nrows, ncols);

for k = 1:n_ifgs
    psi = read_phase(k);
    valid = isfinite(psi) & psi >= -pi & psi < pi;

    C = exp(1i * psi);
    dphi_E = zeros(nrows, ncols);
    ok_E = false(nrows, ncols);
    if ncols > 2*s
        dphi_E(:, 1+s:ncols-s) = angle(C(:, 1+2*s:ncols) .* conj(C(:, 1:ncols-2*s)));
        ok_E(:, 1+s:ncols-s) = valid(:, 1+2*s:ncols) & valid(:, 1:ncols-2*s);
    end

    dphi_S = zeros(nrows, ncols);
    ok_S = false(nrows, ncols);
    if nrows > 2*s
        dphi_S(1+s:nrows-s, :) = angle(C(1+2*s:nrows, :) .* conj(C(1:nrows-2*s, :)));
        ok_S(1+s:nrows-s, :) = valid(1+2*s:nrows, :) & valid(1:nrows-2*s, :);
    end

    pix_valid = ok_E & ok_S;
    if any(pix_valid(:))
        accE(pix_valid) = accE(pix_valid) + exp(1i * dphi_E(pix_valid));
        accS(pix_valid) = accS(pix_valid) + exp(1i * dphi_S(pix_valid));
        count(pix_valid) = count(pix_valid) + 1;
    end
end

E = angle(accE);
S = angle(accS);
E(count == 0) = NaN;
S(count == 0) = NaN;

min_obs = max(3, floor(n_ifgs * 0.1));
low_obs = count < min_obs;
E(low_obs) = NaN;
S(low_obs) = NaN;

% Median filter on the stacked gradients (zero-filled low-observation pixels).
tmpE = E; tmpE(low_obs) = 0;
tmpS = S; tmpS(low_obs) = 0;
E = medfilt2(tmpE, cfg.grad_medfilt_size);
S = medfilt2(tmpS, cfg.grad_medfilt_size);
E(low_obs) = NaN;
S(low_obs) = NaN;

% Structure tensor.
E0 = E; E0(low_obs) = 0;
S0 = S; S0(low_obs) = 0;
Jxx = E0.^2;
Jyy = S0.^2;
Jxy = E0 .* S0;
Jxx(low_obs) = 0; Jyy(low_obs) = 0; Jxy(low_obs) = 0;

stw = cfg.tensor_window;
h = fspecial('gaussian', [stw stw], stw/3);
Jxx_s = imfilter(Jxx, h, 'symmetric');
Jyy_s = imfilter(Jyy, h, 'symmetric');
Jxy_s = imfilter(Jxy, h, 'symmetric');

trace_half = (Jxx_s + Jyy_s) / 2;
diff_half  = (Jxx_s - Jyy_s) / 2;
disc = sqrt(max(diff_half.^2 + Jxy_s.^2, 0));
lambda1 = trace_half + disc;
lambda2 = trace_half - disc;
coherence = (lambda1 - lambda2).^2 ./ (lambda1 + lambda2 + eps).^2;
theta = 0.5 * atan2(2*Jxy_s, Jxx_s - Jyy_s);

local_mean = imfilter(lambda1, ones(3)/9, 'symmetric');
local_std  = stdfilt(lambda1, ones(3));
spatial_penalty = exp(-(local_std ./ (local_mean + eps)));

phi = sqrt(max(lambda1, 0) / 2);
if cfg.response_weights_enable
    if cfg.coherence_enable
        phi = phi .* (coherence .^ cfg.coherence_power);
    end
    if cfg.spatial_penalty_enable
        phi = phi .* spatial_penalty;
    end
end
if cfg.energy_gate_enable
    phi(lambda1 < mean(lambda1(isfinite(lambda1))) * cfg.energy_gate_threshold) = 0;
end
if cfg.post_medfilt_enable
    phi = medfilt2(phi, cfg.post_medfilt_size, 'symmetric');
end
phi(low_obs) = NaN;

Phi = phi;
diag = struct();
diag.E = E;
diag.S = S;
diag.Jxx = Jxx;
diag.Jyy = Jyy;
diag.Jxy = Jxy;
diag.Jxx_smooth = Jxx_s;
diag.Jyy_smooth = Jyy_s;
diag.Jxy_smooth = Jxy_s;
diag.lambda1 = lambda1;
diag.lambda2 = lambda2;
diag.coherence = coherence;
diag.theta = theta;
diag.spatial_penalty = spatial_penalty;
diag.low_obs = low_obs;
diag.count = count;

if verbose
    pv = Phi(isfinite(Phi));
    fprintf('  Valid observations: %.1f%% (min obs = %d)\n', ...
        100 * nnz(~low_obs) / numel(low_obs), min_obs);
    fprintf('  Phi range         : [%.4f, %.4f] rad\n', min(pv), max(pv));
end
end
