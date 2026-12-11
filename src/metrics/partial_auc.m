function v = partial_auc(x, y, cap)
    assert(cap > 0 && cap < 1, 'max_fpr must be between 0 and 1.');
    k = find(x <= cap,1,'last');
    xx = x(1:k); yy = y(1:k);
    if xx(end) < cap
        yy(end+1) = y(k)+(y(k+1)-y(k))*(cap-x(k))/(x(k+1)-x(k));
        xx(end+1) = cap;
    end
    v = trapz(xx,yy)/cap; % area / FPR range, not chance-corrected
end
