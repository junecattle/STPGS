function r = pgs_evaluate(score, truth, domain, opts)
% Metrics on continuous scores; no display clipping, no invalid-as-negative.
% All thresholds here describe SAME-SCENE curves, not held-out deployment performance.
% opts: max_fpr, target_recall, boundary_tolerance (pixels).
    assert(isequal(size(score), size(domain), size(truth.truth_mask_all)), 'Metric size mismatch.');
    assert(all(isfinite(score(domain))), 'Nonfinite score in shared evaluation domain.');
    validateattributes(opts.target_recall, {'numeric'}, {'scalar','>',0,'<=',1});
    validateattributes(opts.boundary_tolerance, {'numeric'}, {'scalar','nonnegative'});
    y = logical(truth.truth_mask_all);
    s = double(score(domain)); labels = y(domain);
    c = ranking_curve(s, labels);
    r.AUC = c.auc; r.AUPR = c.aupr; r.AP = c.ap;
    r.ROC_X = c.fpr; r.ROC_Y = c.recall;
    r.PR_Recall = c.recall; r.PR_Precision = c.precision;
    r.NValid = nnz(domain); r.NPositive = nnz(labels);
    r.Prevalence = mean(labels); r.Coverage = nnz(domain)/numel(domain);
    f1 = 2*c.precision.*c.recall ./ max(c.precision+c.recall, eps);
    [r.F1, ib] = max(f1);
    r.OracleF1 = r.F1; r.BestThreshold = c.threshold(ib);
    r.Precision = c.precision(ib); r.Recall = c.recall(ib);
    r.FalseAlarm = c.fpr(ib);
    r.OracleIoU = r.F1 / (2-r.F1);
    r.pAUC = partial_auc(c.fpr, c.recall, opts.max_fpr);
    % Attainable thresholds only: tied scores are never split arbitrarily.
    ilow = find(c.fpr <= opts.max_fpr, 1, 'last');
    r.RecallAtFPR = c.recall(ilow); r.ActualFPR = c.fpr(ilow);
    r.ThresholdAtFPR = c.threshold(ilow);
    ir = find(c.recall >= opts.target_recall, 1, 'first');
    r.FARAtRecall = c.fpr(ir); r.ActualRecall = c.recall(ir);
    r.ThresholdAtRecall = c.threshold(ir);
    pred = domain & score >= r.ThresholdAtRecall;
    lowpred = domain & score >= r.ThresholdAtFPR;
    bg = domain & ~y; pos = domain & y;
    r.CNR = (mean(score(pos))-mean(score(bg))) / max(std(score(bg)), eps);
    r.GradAUC = NaN; r.GradAP = NaN; r.Corr = NaN; r.SSIM = NaN;
    if isfield(truth, 'landslide_grad_mask')
        gy = logical(truth.landslide_grad_mask(domain));
        if any(gy) && any(~gy)
            gc = ranking_curve(s, gy); r.GradAUC = gc.auc; r.GradAP = gc.ap;
        end
    end
    if isfield(truth, 'landslide_gradient_map')
        g = double(truth.landslide_gradient_map);
        vv = domain & isfinite(g);
        if nnz(vv) > 2 && std(score(vv)) > 0 && std(g(vv)) > 0
            cc = corrcoef(score(vv), g(vv)); r.Corr = cc(1,2);
        end
        % Secondary shape diagnostic only. Normalisation is restricted to SSIM.
        a = zeros(size(score)); b = a;
        a(vv) = unit_scale(double(score(vv))); b(vv) = unit_scale(g(vv));
        if exist('ssim', 'file') == 2
            [~, smap] = ssim(a, b, 'DynamicRange', 1, 'Radius', 1.5);
            interior = imerode(vv, ones(11));
            if any(interior(:)), r.SSIM = mean(smap(interior)); end
        end
    end
    % Every zone counts equally; large slides cannot dominate this summary.
    r.ZoneRecall = []; r.ZoneMacroRecallAtFPR = NaN; r.ZoneWorstRecallAtFPR = NaN;
    if isfield(truth, 'truth_mask_zone')
        zr = nan(numel(truth.truth_mask_zone),1);
        for k = 1:numel(zr)
            z = logical(truth.truth_mask_zone{k}) & domain;
            if any(z(:)), zr(k) = mean(lowpred(z)); end
        end
        r.ZoneRecall = zr;
        if any(isfinite(zr))
            r.ZoneMacroRecallAtFPR = mean(zr, 'omitnan');
            r.ZoneWorstRecallAtFPR = min(zr, [], 'omitnan');
        end
    end
    % Symmetric all-contour distance penalises spurious predicted components.
    % Remove contours induced by cropping the shared domain.
    contour_domain = imerode(domain, ones(3));
    bp = bwperim(pred,8) & contour_domain;
    bt = bwperim(y,8) & contour_domain;
    r.BoundaryDist = NaN; r.BoundaryF1AtRecall = NaN;
    if any(bt(:))
        if any(bp(:))
            dt = bwdist(bt); dp = bwdist(bp);
            r.BoundaryDist = (mean(dt(bp))+mean(dp(bt)))/2;
            pr = mean(dt(bp) <= opts.boundary_tolerance);
            re = mean(dp(bt) <= opts.boundary_tolerance);
            r.BoundaryF1AtRecall = 2*pr*re/max(pr+re,eps);
        else
            r.BoundaryDist = hypot(size(score,1),size(score,2));
            r.BoundaryF1AtRecall = 0;
        end
    end
end
