function save_response_png(data, file, ttl, clim, boundary)
if nargin < 4 || isempty(clim)
    v = data(isfinite(data));
    if isempty(v), clim = [0 1]; else, clim = prctile(v, [1 99]); end
end
if clim(1) == clim(2), clim = clim + [-eps eps]; end
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 800]);
h = imagesc(data);
set(gca, 'Color', 'w', 'YDir', 'normal');   % row 1 is north; NaN background white
set(h, 'AlphaData', double(isfinite(data)));
axis image off;
colormap(jet(256));
caxis(clim);
cb = colorbar;
ylabel(cb, 'Response');
title(ttl, 'Interpreter', 'none');
if nargin >= 5 && ~isempty(boundary)
    hold on;
    if iscell(boundary)
        for j = 1:numel(boundary)
            b = boundary{j};
            if size(b, 2) >= 2
                plot(b(:,2), b(:,1), 'k-', 'LineWidth', 1);
            end
        end
    elseif size(boundary, 2) >= 2
        plot(boundary(:,2), boundary(:,1), 'k-', 'LineWidth', 1);
    end
end
exportgraphics(fig, file, 'Resolution', 300);
close(fig);
end
