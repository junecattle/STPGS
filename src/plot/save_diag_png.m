function save_diag_png(diag, file)
names = {'E','S','Jxx','Jyy','Jxy','coherence'};
titles = {'E gradient (rad)','S gradient (rad)','Jxx','Jyy','Jxy','Coherence'};
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [50 50 1500 900]);
for i = 1:numel(names)
    subplot(2, 3, i);
    data = diag.(names{i});
    imagesc(data);
    set(gca, 'YDir', 'normal');   % row 1 is north
    axis image off;
    if strcmp(names{i}, 'Jxy')
        colormap(gca, blue_white_red(256));
        v = data(isfinite(data));
        lim = max(abs(prctile(v, [1 99])));
        caxis([-lim lim]);
    elseif strcmp(names{i}, 'coherence')
        colormap(gca, jet(256));
        caxis([0 1]);
    else
        colormap(gca, jet(256));
        v = data(isfinite(data));
        caxis([0 prctile(v, 99)]);
    end
    colorbar;
    title(titles{i});
end
exportgraphics(fig, file, 'Resolution', 250);
close(fig);
end
