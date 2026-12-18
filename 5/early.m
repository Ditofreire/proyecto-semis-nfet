%% 5. Grupo 1. Pendiente de salida, voltaje de Early y lambda
% Las tensiones se leen del archivo. La ventana incluye sus dos extremos.
ventana = [0.65 1.20];
G1 = early_nfet(fullfile(g1,'GRUPO1.xls.xls'),ventana,out,'G1');
disp(G1)

%% 5.1 Referencia descriptiva para las rodillas de la seccion 4.
% Primer punto al 95 % de la recta, incluso si esta solo describe la meseta.
% Una pendiente negativa sigue excluida de VA y lambda.
v95 = nan(height(G1),1);
for j=1:height(G1)
    c = find(abs(VGS_S-G1.VGS_V(j))<1e-6);
    v = VDS_S(:,c);
    nivel = G1.m_uS(j)*v + G1.b_uA(j);
    k = find(ID_S(:,c)*1e6 >= 0.95*nivel,1);
    if ~isempty(k), v95(j)=v(k); end
end
Rodillas = table(G1.VGS_V,G1.VGS_V-VTH(1),v95, ...
    'VariableNames',{'VGS_V','VOV_ref_V','V95_V'});
writetable(Rodillas,fullfile(root,'Rodillas95.xlsx'))
