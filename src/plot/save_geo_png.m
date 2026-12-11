function save_geo_png(data, file, ~, clim)
% Native-resolution geographic PNG: full DEM frame, NaN background white.
if nargin < 4 || isempty(clim)
    v = data(isfinite(data));
    if isempty(v), clim = [0 1]; else, clim = prctile(v, [1 99]); end
end
if clim(1) == clim(2), clim = clim + [-eps eps]; end
cmap = jet(256);
h = size(data, 1);
w = size(data, 2);
idx = floor((double(data) - clim(1)) / (clim(2) - clim(1)) * 255) + 1;
idx = min(max(idx, 1), 256);
idx(~isfinite(data)) = 1;
rgb = zeros(h, w, 3, 'uint8');
for c = 1:3
    cc = cmap(:, c);
    ch = uint8(reshape(cc(idx), h, w) * 255);
    ch(~isfinite(data)) = 255;
    rgb(:, :, c) = ch;
end
imwrite(rgb, file, 'PNG');
end

