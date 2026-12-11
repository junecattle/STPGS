function delete_if_exists(filename)
if exist(filename, 'file') == 2
    delete(filename);
end
end
