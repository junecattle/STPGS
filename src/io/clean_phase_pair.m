function p = clean_phase_pair(ts, pair_list, k)
m = pair_list(k, 1);
s = pair_list(k, 2);
p = angle(exp(1i * (ts(:, :, s) - ts(:, :, m))));
p(~isfinite(p)) = NaN;
end
