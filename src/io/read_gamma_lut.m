function [range_lut, az_lut] = read_gamma_lut(filename, w_geo, n_geo)
    validate_gamma_size(filename,w_geo,n_geo,8);
    fid = fopen(filename, 'r', 'ieee-be');
    if fid < 0, error('Cannot open LUT file: %s', filename); end
    total = w_geo * n_geo;
    data = fread(fid, [2, total], 'float32');
    fclose(fid);

    if size(data, 2) ~= total
        error('LUT size mismatch. Expected %d pixels, got %d.', total, size(data, 2));
    end
    range_lut = reshape(data(1, :), [w_geo, n_geo])';
    az_lut    = reshape(data(2, :), [w_geo, n_geo])';
    invalid=(range_lut==0 & az_lut==0) | ~isfinite(range_lut) | ~isfinite(az_lut);
    range_lut(invalid)=NaN; az_lut(invalid)=NaN;
end
