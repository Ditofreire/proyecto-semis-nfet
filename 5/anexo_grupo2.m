%% Anexo autorizado. El Grupo 2 se utiliza unicamente para el punto 5.
archivo2 = fullfile(g2,'VDS_IDS_ULT@1.xls');
if isfile(archivo2)
    G2 = early_nfet(archivo2,ventana,out,'G2');
    disp(G2)
end
