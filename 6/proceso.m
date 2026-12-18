%% 6.2 Parametro de proceso. Solo se usan datos del Grupo 1.
validas = isfinite(G1.VA_V);
VGS = G1.VGS_V(validas);
VDS = G1.VDS_punto_V(validas);
ID = G1.ID_punto_uA(validas);
lambda = G1.lambda_invV(validas);
VOV = VGS - VTH(1);       % Corte de transferencia a VDS = 50 mV.
WL = 1;                         % W/L de la guia
assert(all(VDS >= VOV & VOV > 0),'Revisar region de operacion')
Kn = 2*ID ./ (WL * VOV.^2 .* (1 + lambda.*VDS));
Proceso = table(VGS,VDS,VOV,ID,lambda,Kn,'VariableNames', ...
    {'VGS_V','VDS_V','VOV_V','ID_uA','lambda_invV','Kn_uA_V2'});
disp(Proceso)
writetable(Proceso,fullfile(out,'proceso_G1.xlsx'))
