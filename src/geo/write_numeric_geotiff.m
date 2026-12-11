function write_numeric_geotiff(filename,data,R,nodata,description,compress)
% Numeric float32, explicit CRS + NoData. No display stretch or rank matching.
    data=single(data); nd=single(nodata);
    assert(isfinite(nd),'NoData must be a finite float32 value.');
    assert(~any(data(isfinite(data))==nd),'NoData collides with valid values; change cfg.nodata_value.');
    data(~isfinite(data))=nd;
    tiff_type='classic';
    if numel(data)*4>2^31, tiff_type='bigtiff'; end
    tags=struct('ImageDescription',description);
    if nargin>=6 && compress, tags.Compression=5; end % LZW, lossless
    geotiffwrite(filename,data,R,'CoordRefSysCode',4326,'TiffType',tiff_type,'TiffTags',tags);
    set_geotiff_nodata(filename,nd);
end
