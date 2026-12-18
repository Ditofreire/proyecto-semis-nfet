%% Leer archivos de laboratorio (Grupo 1)
carpeta = g1;
archivos = {
    'VDS1 0.05.xls.xls'
    'VDS2 1.2.xls.xls'
    'BULK.xls'
    'GRUPO1.xls.xls'
};

for k =1:numel(archivos) %% numel se usa para sacar el numero de 
                        % elementos de un array. en caso de archivos son 4.
    archivo= fullfile(carpeta,archivos{k});
    datos{k} = readtable(archivo, 'Sheet', 'Data');
    ajustes{k} = readcell(archivo, 'Sheet', 'Settings');
end
