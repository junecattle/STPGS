function R = make_geo_rasterref(lat_lim, lon_lim, raster_size)
    try
        R = georefcells(lat_lim, lon_lim, raster_size, ...
            'ColumnsStartFrom', 'north', 'RowsStartFrom', 'west');
        return;
    catch
    end
    try
        R = georasterref('RasterSize', raster_size, ...
            'LatitudeLimits', lat_lim, 'LongitudeLimits', lon_lim, ...
            'ColumnsStartFrom', 'north', 'RowsStartFrom', 'west');
        return;
    catch
    end
    try
        R = map.rasterref.GeographicCellsReference(...
            'RasterSize', raster_size, ...
            'LatitudeLimits', lat_lim, 'LongitudeLimits', lon_lim, ...
            'ColumnsStartFrom', 'north', 'RowsStartFrom', 'west');
        return;
    catch
    end
    error('Cannot create geographic raster reference.');
end
