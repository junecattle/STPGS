function x = unit_scale(x)
    lo = min(x); hi = max(x);
    if hi > lo, x = (x-lo)/(hi-lo); else, x(:) = 0; end
end
