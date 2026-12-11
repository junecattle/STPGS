function Phi_norm = normalize_response(Phi)
v = Phi(isfinite(Phi));
Phi_norm = nan(size(Phi));
if isempty(v)
    return;
end
lo = prctile(v, 1);
hi = prctile(v, 99);
if hi > lo
    Phi_norm = (Phi - lo) / (hi - lo);
else
    Phi_norm(isfinite(Phi)) = 0;
end
Phi_norm = min(max(Phi_norm, 0), 1);
end
