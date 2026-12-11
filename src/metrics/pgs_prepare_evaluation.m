function [truth, domain] = pgs_prepare_evaluation(truth, sim_data, margin)
% Shared input-only domain and method-independent landslide gradient truth.
% Supports old simulation files without changing the simulated observations.
    sz = size(sim_data.ifgrams_wrapped);
    assert(isequal(size(truth.truth_mask_all), sz(1:2)), 'Truth/data size mismatch.');
    domain = true(sz(1:2));
    for k = 1:size(sim_data.ifgrams_wrapped, 3)
        p = double(sim_data.ifgrams_wrapped(:,:,k));
        domain = domain & isfinite(p) & p >= -pi & p < pi;
    end
    margin = ceil(margin);
    assert(2*margin < min(sz(1:2)), 'Evaluation margin leaves no interior.');
    % Also exclude neighborhoods of invalid input pixels, identically for all methods.
    domain = imerode(domain, ones(2*margin+1));
    if margin > 0
        domain([1:margin end-margin+1:end],:) = false;
        domain(:,[1:margin end-margin+1:end]) = false;
    end
    if ~isfield(truth, 'landslide_gradient_map')
        if isfield(sim_data.meta, 'def_rate_map')
            rate = double(sim_data.meta.def_rate_map);
            if isfield(sim_data.meta, 'subsidence_map')
                rate = rate - double(sim_data.meta.subsidence_map);
            elseif isfield(truth, 'subsidence_mask') && any(truth.subsidence_mask(:))
                error('Need subsidence_map to derive landslide-only gradient truth.');
            end
            [gx, gy] = gradient(rate);
            truth.landslide_gradient_map = hypot(gx, gy);
            truth.gradient_truth_source = 'Euclidean central gradient of landslide-only rate (m/yr/pixel)';
        else
            error('Missing landslide gradient truth and meta.def_rate_map; regenerate simulation.');
        end
    end
    if ~isfield(truth, 'landslide_grad_mask')
        g = truth.landslide_gradient_map;
        active = g(logical(truth.truth_mask_all) & isfinite(g) & g > 0);
        truth.landslide_grad_mask = false(size(g));
        if ~isempty(active)
            % Predeclared truth-only threshold, never tuned to a detector output.
            truth.landslide_grad_mask = g >= prctile(active, 50) & g > 0;
        end
    end
end
