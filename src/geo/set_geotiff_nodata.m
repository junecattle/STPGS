function set_geotiff_nodata(filename,nodata)
% Append TIFFTAG_GDAL_NODATA (42113, ASCII) without relying on libtiff's
% setTag support for private tags. Preserve all image/GeoTIFF entries and
% strip offsets; publish the replacement first IFD only after writing it.
% Handles classic TIFF and BigTIFF, either byte order; no external executable.
    f=fopen(filename,'r'); assert(f>=0,'Cannot open GeoTIFF.');
    order=char(fread(f,2,'*char')'); fclose(f);
    assert(ismember(order,{'II','MM'}),'Invalid TIFF byte order.');
    endian='ieee-le'; if strcmp(order,'MM'), endian='ieee-be'; end
    f=fopen(filename,'r+',endian); assert(f>=0,'Cannot update GeoTIFF.');
    cleanup=onCleanup(@()fclose(f)); %#ok<NASGU>
    fseek(f,2,'bof'); magic=fread(f,1,'uint16');
    if magic==42
        pointer_pos=4; offset_type='uint32'; count_type='uint16'; entry_size=12; inline_size=4;
    elseif magic==43
        assert(fread(f,1,'uint16')==8 && fread(f,1,'uint16')==0,'Unsupported BigTIFF header.');
        pointer_pos=8; offset_type='uint64'; count_type='uint64'; entry_size=20; inline_size=8;
    else
        error('Invalid TIFF version.');
    end
    fseek(f,pointer_pos,'bof'); first=fread(f,1,offset_type);
    fseek(f,first,'bof'); count=fread(f,1,count_type); entry_start=ftell(f);
    entries=fread(f,[entry_size,count],'*uint8'); next=fread(f,1,offset_type);
    tags=zeros(1,count);
    for k=1:count
        fseek(f,entry_start+(k-1)*entry_size,'bof'); tags(k)=fread(f,1,'uint16');
    end
    keep=tags~=42113; tags=tags(keep); entries=entries(:,keep);
    [~,ix]=sort([tags 42113]);
    text=[sprintf('%.9g',nodata) char(0)]; n=numel(text);
    fseek(f,0,'eof'); pos=ftell(f);
    if magic==42, assert(pos+n+(numel(tags)+1)*entry_size+32<2^32,'Classic TIFF offset overflow.'); end
    fwrite(f,zeros(1,mod(-pos,8),'uint8'),'uint8'); payload=ftell(f);
    if n>inline_size, fwrite(f,uint8(text),'uint8'); end
    pos=ftell(f); fwrite(f,zeros(1,mod(-pos,8),'uint8'),'uint8'); replacement=ftell(f);
    fwrite(f,numel(tags)+1,count_type);
    for k=ix
        if k<=numel(tags)
            fwrite(f,entries(:,k),'uint8');
        else
            fwrite(f,42113,'uint16'); fwrite(f,2,'uint16'); fwrite(f,n,offset_type);
            if n<=inline_size
                fwrite(f,[uint8(text) zeros(1,inline_size-n,'uint8')],'uint8');
            else
                fwrite(f,payload,offset_type);
            end
        end
    end
    fwrite(f,next,offset_type);
    assert(isempty(ferror(f)),'Failed writing GeoTIFF NoData directory.');
    fseek(f,pointer_pos,'bof'); fwrite(f,replacement,offset_type);
end
