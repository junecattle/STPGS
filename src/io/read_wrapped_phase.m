function phase = read_wrapped_phase(filename, width, nlines, fmt)
    bytes=4; if strcmpi(fmt,'fcomplex'),bytes=8;end
    validate_gamma_size(filename,width,nlines,bytes);
    switch lower(fmt)
        case 'fcomplex'
            % GAMMA fcomplex: interleaved real/imag float32 pairs
            fid = fopen(filename, 'r', 'ieee-be');
            if fid < 0, error('Cannot open: %s', filename); end
            data = fread(fid, [2, width * nlines], 'float32');
            fclose(fid);

            real_part = reshape(data(1, :), [width, nlines])';
            imag_part = reshape(data(2, :), [width, nlines])';
            phase = atan2(imag_part, real_part);
            phase((real_part==0 & imag_part==0) | ~isfinite(real_part) | ~isfinite(imag_part))=NaN;
            phase(phase==pi)=-pi;

        case 'float32'
            % Plain float32 — already real-valued phase
            fid = fopen(filename, 'r', 'ieee-be');
            if fid < 0, error('Cannot open: %s', filename); end
            phase = fread(fid, [width, nlines], 'float32')';
            fclose(fid);

        otherwise
            error('Unknown data format: %s. Use ''fcomplex'' or ''float32''.', fmt);
    end

    phase(phase==pi)=-pi;
    % Validate dimensions
    [nr, nc] = size(phase);
    if nr ~= nlines || nc ~= width
        warning('Expected %d×%d but got %d×%d in: %s', ...
            nlines, width, nr, nc, filename);
    end
end
