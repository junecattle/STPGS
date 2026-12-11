function c = ranking_curve(s, y)
    s = s(:); y = y(:);
    np = nnz(y); nn = nnz(~y);
    assert(np > 0 && nn > 0, 'Evaluation requires positive and negative pixels.');
    [s, order] = sort(s, 'descend'); y = y(order);
    ends = [find(diff(s) ~= 0); numel(s)];
    tp = cumsum(double(y)); fp = cumsum(double(~y));
    c.recall = [0; tp(ends)/np]; c.fpr = [0; fp(ends)/nn];
    c.precision = [1; tp(ends)./(tp(ends)+fp(ends))];
    c.threshold = [Inf; s(ends)];
    c.auc = trapz(c.fpr,c.recall);
    c.aupr = trapz(c.recall,c.precision); % compatibility; AP is the primary PR summary
    c.ap = sum(diff(c.recall).*c.precision(2:end));
end
