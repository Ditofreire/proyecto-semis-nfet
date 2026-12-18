%% 6.2 Parametro de proceso. Solo se usan datos del Grupo 1.
validas = isfinite(G1.VA_V);
VGS = G1.VGS_V(validas);
VDS = G1.VDS_punto_V(validas);
ID = G1.ID_punto_uA(validas);
lambda = G1.lambda_invV(validas);
WL = 1; % W/L especificado en la guia
% Cada columna mantiene I_D y lambda y cambia unicamente el umbral.
umbralesK = [VTH_sat, VTH(1), Umbrales.VTH_sat_V.'];
VOV = VGS - umbralesK;
assert(all(VDS >= VOV & VOV > 0,'all'),'Revisar region de operacion')
Kn = 2*ID ./ (WL * VOV.^2 .* (1 + lambda.*VDS));
Proceso = table(VGS,VDS,VOV(:,1),ID,lambda,Kn(:,1),VOV(:,2),Kn(:,2), ...
    'VariableNames',{'VGS_V','VDS_V','VOV_sat_V','ID_uA','lambda_invV', ...
    'Kn_sat_uA_V2','VOV_ref_V','Kn_ref_uA_V2'});
disp(Proceso)
writetable(Proceso,fullfile(out,'proceso_G1.xlsx'))
dispersion = 100*(max(Kn,[],1)./min(Kn,[],1)-1);
Umbrales.Rango_porcentaje = dispersion(3:end).';
writetable(Umbrales,fullfile(out,'Ventanas_K.xlsx'))

%% 6.3 Control con parametros medios. La curva de 1 V no entra en los promedios.
Kmedio = mean(Kn(:,1));
lambdaMedia = mean(lambda);
prueba = [];
for j=1:height(G1)
    c = find(abs(VGS_S-G1.VGS_V(j))<1e-6);
    uso = VDS_S(:,c)>=ventana(1)-1e-6 & VDS_S(:,c)<=ventana(2)+1e-6;
    v = VDS_S(uso,c);
    med = ID_S(uso,c)*1e6;
    est = 0.5*Kmedio*WL*(G1.VGS_V(j)-VTH_sat)^2*(1+lambdaMedia*v);
    prueba = [prueba; repmat(G1.VGS_V(j),size(v)),v,med,est,100*(est-med)./med];
end
Control = array2table(prueba,'VariableNames', ...
    {'VGS_V','VDS_V','Medida_uA','Modelo_uA','Error_rel_pct'});
writetable(Control,fullfile(out,'Control_modelo_G1.xlsx'))
disp(Control(abs(Control.VDS_V-1)<1e-6,:))
