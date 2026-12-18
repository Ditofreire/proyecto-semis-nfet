function guardarFigura(fig, nombre, root)

    % Ruta fija de destino (hardcodeada)
    carpeta = fullfile(root, 'figuras');

    % Crear carpeta si no existe
    if ~exist(carpeta, 'dir')
        mkdir(carpeta);
    end

    % Exportar en PDF vectorial
    exportgraphics(fig, ...
        fullfile(carpeta, [nombre '.pdf']), ...
        'ContentType', 'vector');

    % Exportar en PNG
    exportgraphics(fig, ...
        fullfile(carpeta, [nombre '.png']), ...
        'Resolution', 300);

end
