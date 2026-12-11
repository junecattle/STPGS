function validate_gamma_size(file,width,nlines,bytes_per_pixel)
    info=dir(file);
    expected=double(width)*double(nlines)*bytes_per_pixel;
    assert(isscalar(info) && ~info.isdir,'GAMMA input missing: %s',file);
    assert(info.bytes==expected,'GAMMA size mismatch: %s has %d bytes; expected %d.',file,info.bytes,expected);
end
