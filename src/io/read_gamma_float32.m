function cc = read_gamma_float32(filename, width, nlines)
validate_gamma_size(filename, width, nlines, 4);
fid = fopen(filename, 'r', 'ieee-be');
if fid < 0, error('Cannot open coherence file: %s', filename); end
cc = fread(fid, [width, nlines], 'float32')';
fclose(fid);
end
