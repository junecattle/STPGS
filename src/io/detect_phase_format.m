function [fmt, bytes_per_pixel] = detect_phase_format(file, nrows, ncols)
info = dir(fullfile(file.folder, file.name));
if info.bytes == nrows * ncols * 8
    fmt = 'fcomplex';
    bytes_per_pixel = 8;
elseif info.bytes == nrows * ncols * 4
    fmt = 'float32';
    bytes_per_pixel = 4;
else
    error('Phase size mismatch for %s: %d bytes (expected %d or %d).', ...
        file.name, info.bytes, nrows*ncols*8, nrows*ncols*4);
end
end
