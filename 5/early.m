%% 5. Grupo 1. Pendiente de salida, voltaje de Early y lambda
% Las tensiones se leen del archivo. La ventana incluye sus dos extremos.
ventana = [0.65 1.20];
G1 = early_nfet(fullfile(g1,'GRUPO1.xls.xls'),ventana,out,'G1');
disp(G1)
