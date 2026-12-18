%% 2.1 Extraccion de las variables de transferencia

% Extraer los voltajes de compuerta
VG = [datos{1}.GateV, datos{2}.GateV];

% Extraer las corrientes de drenador
ID = [datos{1}.DrainI, datos{2}.DrainI];

% Leer las condiciones de polarizacion desde Settings
for j = 1:2

    [VB(j),VS(j),VD(j)] = nivelesTerminales(ajustes{j});

end

% Calcular las diferencias de potencial
VGS = VG - VS;
VDS = VD - VS;
VSB = VS - VB;

% Numero de muestras por curva
N = size(VGS,1);

% Mostrar las condiciones de medicion
disp('Voltajes VDS [V]')
disp(VDS)

disp('Voltajes VSB [V]')
disp(VSB)

disp('Numero de muestras por curva')
disp(N)

% Comprobar que los datos sean validos
assert(all(isfinite(VGS(:))))
assert(all(isfinite(ID(:))))
assert(all(isfinite(VDS)))
assert(all(isfinite(VSB)))
assert(all(diff(VGS,1,1)>0,'all'))

% Mostrar los pasos registrados
disp('Pasos de VGS [V]')
disp(diff(VGS))
fprintf('Extraccion de variables para seccion 2\n')
%% 2.2 Caracteristicas de transferencia ID vs VGS

fig1 = figure('Color','w');

plot(VGS(:,1), ID(:,1)*1e6, 'o-', ...
    'LineWidth',1.5, ...
    'MarkerSize',5);

hold on

plot(VGS(:,2), ID(:,2)*1e6, 's-', ...
    'LineWidth',1.5, ...
    'MarkerSize',5);

grid on
box on

xlabel('V_{GS} [V]')
ylabel('I_D [\muA]')

title('Caracteristicas de transferencia del NFET')

legend(sprintf('V_{DS} = %.2f V',VDS(1)), ...
       sprintf('V_{DS} = %.2f V',VDS(2)), ...
       'Location','northwest');

set(gca,'FontSize',12)

hold off

% Guardar figura
guardarFigura(fig1,'ID_VGS',root);
fprintf('Caracteristicas ID vs VGS \n')
%% 2.3 Calculo de la transconductancia gm

% Crear una matriz para almacenar las derivadas
gm = zeros(size(ID));

% Recorrer los dos ensayos
for j = 1:2

    % Diferencia hacia adelante
    gm(1,j) = (ID(2,j)-ID(1,j)) / ...
              (VGS(2,j)-VGS(1,j));

    % Diferencias centrales
    for i = 2:N-1

        deltaID = ID(i+1,j)-ID(i-1,j);

        deltaVGS = VGS(i+1,j)-VGS(i-1,j);

        gm(i,j) = deltaID/deltaVGS;

    end

    % Diferencia hacia atras
    gm(N,j) = (ID(N,j)-ID(N-1,j)) / ...
              (VGS(N,j)-VGS(N-1,j));

end

% Mostrar la transconductancia en microsiemens
disp('Transconductancia gm [uS]')
disp(gm*1e6)
fprintf('Transconductancia calculada\n')
%% 2.4 Graficas de transconductancia gm vs VGS

fig2 = figure('Color','w');

plot(VGS(:,1),gm(:,1)*1e6,'o-', ...
    'LineWidth',1.5, ...
    'MarkerSize',5);

hold on

plot(VGS(:,2),gm(:,2)*1e6,'s-', ...
    'LineWidth',1.5, ...
    'MarkerSize',5);

grid on
box on

xlabel('V_{GS} [V]')
ylabel('g_m [\muS]')

title('Transconductancia del NFET')

legend(sprintf('V_{DS} = %.2f V',VDS(1)), ...
       sprintf('V_{DS} = %.2f V',VDS(2)), ...
       'Location','northwest');

set(gca,'FontSize',12)

hold off

% Guardar figura
guardarFigura(fig2,'gm_VGS',root);
fprintf('Transconductancia y VGS \n')
%% 2.5 Determinacion del maximo de transconductancia

for j = 1:2

    % Encontrar el valor maximo y su posicion
    [gm_max(j), indice(j)] = max(gm(:,j));

    % Obtener la posicion del maximo
    k = indice(j);

    % Voltaje correspondiente al maximo de gm
    VGS_max(j) = VGS(k,j);

    % Corriente correspondiente al maximo de gm
    ID_gm_max(j) = ID(k,j);

    % Comprobar si el maximo esta en un extremo
    if k == 1 || k == N

        fprintf(['Advertencia: el maximo de gm para ' ...
                 'VDS = %.2f V esta en un extremo.\n'], ...
                 VDS(j));

    end

end

disp('Transconductancia maxima [uS]')
disp(gm_max*1e6)

disp('Posicion del maximo')
disp(indice)

disp('Voltaje VGS correspondiente [V]')
disp(VGS_max)

disp('Corriente ID correspondiente [uA]')
disp(ID_gm_max*1e6)
fprintf('transconductancia maxima generada \n')
%% 2.6 Determinacion del voltaje umbral VTH

for j = 1:2

    VTH(j) = VGS_max(j) - ID_gm_max(j)/gm_max(j);

end

disp('Voltajes umbral extraidos [V]')
disp(VTH)
%% 2.7 Graficas de extraccion del VTH

fig3 = figure('Color','w', ...
              'Position',[100 100 1100 750]);

tiledlayout(2,2,'TileSpacing','compact', ...
                'Padding','compact');

for j = 1:2

    % ==============================================
    % Construccion de la recta tangente
    % ==============================================

    % Extremos de la recta
    x_tan = [VTH(j), VGS_max(j)];

    % Ecuacion punto-pendiente
    y_tan = ID_gm_max(j) + ...
            gm_max(j)*(x_tan-VGS_max(j));

    % ==============================================
    % Grafica superior: ID vs VGS
    % ==============================================

    nexttile(j)

    plot(VGS(:,j),ID(:,j)*1e6,'bo-', ...
        'LineWidth',1.5, ...
        'MarkerSize',4);

    hold on

    % Recta tangente
    plot(x_tan,y_tan*1e6,'r--', ...
        'LineWidth',2);

    % Punto de tangencia
    plot(VGS_max(j),ID_gm_max(j)*1e6,'ro', ...
        'MarkerSize',9, ...
        'MarkerFaceColor','r');

    % Interseccion con el eje horizontal
    plot(VTH(j),0,'kx', ...
        'MarkerSize',12, ...
        'LineWidth',2);

    % Eje de corriente cero
    yline(0,'k:','HandleVisibility','off');

    % Linea vertical que indica el VTH
    xline(VTH(j),'k--', ...
        'HandleVisibility','off');

    grid on
    box on

    xlabel('V_{GS} [V]')
    ylabel('I_D [\muA]')

    title(sprintf('V_{DS} = %.2f V',VDS(j)));

    legend('Datos experimentales', ...
           'Recta tangente', ...
           'Punto de tangencia', ...
           sprintf('Corte = %.4f V',VTH(j)), ...
           'Location','northwest');

    axis padded
    set(gca,'FontSize',11)

    hold off

    % ==============================================
    % Grafica inferior: gm vs VGS
    % ==============================================

    nexttile(j+2)

    plot(VGS(:,j),gm(:,j)*1e6,'bo-', ...
        'LineWidth',1.5, ...
        'MarkerSize',4);

    hold on

    % Valor maximo de transconductancia
    plot(VGS_max(j),gm_max(j)*1e6,'ro', ...
        'MarkerSize',9, ...
        'MarkerFaceColor','r');

    % Proyeccion del maximo sobre el eje VGS
    xline(VGS_max(j),'r--', ...
        'HandleVisibility','off');

    grid on
    box on

    xlabel('V_{GS} [V]')
    ylabel('g_m [\muS]')

    title('Transconductancia')

    legend('g_m experimental', ...
           sprintf('g_{m,max} = %.3f \\muS', ...
                   gm_max(j)*1e6), ...
           'Location','northwest');

    axis padded
    set(gca,'FontSize',11)

    hold off

end

% Guardar figura
guardarFigura(fig3,'transferencia',root);
fprintf('Graficas umbral \n')
%% 2.8 Tabla de resultados de transferencia

% Nombres de los parametros
Parametro = [
    "gm_max [uS]"
    "VGS [V]"
    "Corte de ID [V]"
];

% Resultados del primer ensayo
VDS_50mV = [
    gm_max(1)*1e6
    VGS_max(1)
    VTH(1)
];

% Resultados del segundo ensayo
VDS_1_2V = [
    gm_max(2)*1e6
    VGS_max(2)
    VTH(2)
];

% Crear tabla
Tabla3 = table(Parametro,VDS_50mV,VDS_1_2V);

% Mostrar tabla
disp('Tabla 3. Resultados de transferencia')
disp(Tabla3)
fprintf('tabla transferencia \n')
%% 2.9 Exportacion de la tabla de resultados

rutaTabla = fullfile(root,'Tabla3.xlsx');

writetable(Tabla3,rutaTabla);
fprintf('Resultados \n')

%% 2.10 Umbral efectivo en saturacion. Ajuste de sqrt(ID), sin recortar corrientes.
assert(all(abs(VDS-[0.05 1.20])<1e-6) && all(abs(VSB)<1e-6))
inicios = [0.85;0.90;0.95;1.00];
aj = zeros(numel(inicios),5);
for j = 1:numel(inicios)
    sel = VGS(:,2)>=inicios(j)-1e-6 & VGS(:,2)<=1.20+1e-6;
    x = VGS(sel,2);
    assert(numel(x)>=3 && all(ID(sel,2)>0))
    y = sqrt(ID(sel,2)*1e6);        % raiz de la corriente en microamperios
    p = polyfit(x,y,1);             % y = p(1)*x + p(2)
    assert(p(1)>0)
    R2 = 1-sum((y-polyval(p,x)).^2)/sum((y-mean(y)).^2);
    aj(j,:) = [numel(x),p,-p(2)/p(1),R2];
end
Umbrales = array2table([inicios aj],'VariableNames', ...
    {'Inicio_V','N','Pendiente','Ordenada','VTH_sat_V','R2'});
refSat = find(abs(inicios-0.90)<1e-6);
VTH_sat = aj(refSat,4);
writetable(Umbrales,fullfile(root,'Umbrales_saturacion.xlsx'))
disp(Umbrales)

% Distinguir la recta sobre el tramo medido de su prolongacion hasta cero.
figSat = figure('Color','w','Position',[80 80 1000 375]);
p = aj(refSat,2:3);
x = VGS(VGS(:,2)>=inicios(refSat)-1e-6,2);
xx = [VTH_sat x(1)];
plot(xx,polyval(p,xx),'--','LineWidth',2,'Color',[.74 .30 .10])
hold on
plot(x,polyval(p,x),'-','LineWidth',2.3,'Color',[0 .39 .55])
plot(x,sqrt(1e6*ID(end-numel(x)+1:end,2)),'o','MarkerSize',8, ...
    'LineWidth',1.6,'MarkerFaceColor','w','Color',[0 .39 .55])
plot(VTH_sat,0,'x','Color',[.74 .30 .10],'MarkerSize',10,'LineWidth',2)
xlabel('V_{GS} (V)'); ylabel('I_D^{1/2}  ((\muA)^{1/2})')
title(sprintf('Transferencia en saturacion    |    V_{DS} = %.2f V,  V_{SB} = 0 V',VDS(2)))
legend('Extrapolacion','Ajuste lineal','Mediciones', ...
    sprintf('Corte = %.4f V',VTH_sat),'Location','northwest','Box','off')
grid on; box off; xlim([.59 1.23]); ylim([-.15 4])
set(gca,'FontSize',14)
guardarFigura(figSat,'umbral_sat',root);
