%% Ejecutar de principio a fin (MATLAB R2025a)
base = fileparts(mfilename('fullpath'));
raizProyecto = fileparts(base);

% Si la carpeta de código no está dentro de proyectoSemis, indica aquí
% la ruta de proyectoSemis. Ejemplo: raizProyecto = 'C:\carpeta\proyectoSemis';
g1 = fullfile(raizProyecto,'GRUPO1','GRUPO1','datos');
g2 = fullfile(raizProyecto,'Semis_Proyecto','GRUPO2');
assert(isfile(fullfile(g1,'GRUPO1.xls.xls')), ...
    'Indica la carpeta proyectoSemis en raizProyecto al inicio de ejecutar.m')

% Guardar resultados aparte para conservar los archivos del laboratorio.
root = fullfile(base,'resultados');
out = fullfile(root,'early_y_proceso');
if ~isfolder(out), mkdir(out); end
addpath(base,fullfile(base,'5'))
seleccionarRodillas = false; % true permite hacer clic o pulsar Enter por curva.
ejecutarAnexo = false;       % true usa el XLS del Grupo 2 solo para Early.

%% Leer las hojas Data y Settings
run(fullfile(base,'leer_datos.m'))

%% 2. Transferencia y umbral
run(fullfile(base,'2','transferencia.m'))

%% 3. Efecto de cuerpo
run(fullfile(base,'3','cuerpo.m'))

%% 4. Características de salida
run(fullfile(base,'4','salida.m'))

%% 5. Voltaje de Early
run(fullfile(base,'5','early.m'))

%% 6. Parámetro de proceso
run(fullfile(base,'6','proceso.m'))

%% Anexo opcional. Ejecutar después de las secciones anteriores
if ejecutarAnexo
    assert(isfile(fullfile(g2,'VDS_IDS_ULT@1.xls')), ...
        'El anexo requiere el archivo autorizado VDS_IDS_ULT@1.xls.')
    run(fullfile(base,'5','anexo_grupo2.m'))
end
