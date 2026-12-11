function value = pgs_paired_nrmse(reference,observed,domain)
% Shared definition across all three experiments. No display normalization.
% Reject missing values on the prescribed domain; never silently change it.
    value=NaN;r=double(reference(domain));o=double(observed(domain));
    if numel(r)<2 || any(~isfinite(r)) || any(~isfinite(o)),return;end
    denom=std(r,0);
    if denom>eps,value=sqrt(mean((o-r).^2))/denom;end
end
