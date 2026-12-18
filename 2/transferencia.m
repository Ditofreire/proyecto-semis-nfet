%% 2.1 Extraccion de las variables de transferencia

% Extraer los voltajes de compuerta
VG = [datos{1}.GateV, datos{2}.GateV];

% Extraer las corrientes de drenador
ID = [datos{1}.DrainI, datos{2}.DrainI];

% Leer las condiciones de polarizacion desde Settings
for j = 1:2

    VB(j) = str2double(string(ajustes{j}{19,2}));
    VS(j) = str2double(string(ajustes{j}{19,3}));
    VD(j) = str2double(string(ajustes{j}{19,5}));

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
disp('Extraccion de variables para seccion 2\n')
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
disp('Caracteristicas ID vs VGS \n')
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
disp('Transconductancia calculada\n')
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
disp('Transconductancia y VGS \n')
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
disp('transconductancia maxima generada \n')
%% 2.6 Determinacion del voltaje umbral VTH

for j = 1:2

    VTH(j) = VGS_max(j) - ID_gm_max(j)/gm_max(j);

end

disp('Voltajes umbral extraidos [V]')
disp(VTH)
disp('Voltaje de umbral conocido. Soy el exito!!!\n')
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
           sprintf('V_{TH} = %.4f V',VTH(j)), ...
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
disp('Graficas umbral \n')
%% 2.8 Tabla de resultados de transferencia

% Nombres de los parametros
Parametro = [
    "gm_max [uS]"
    "VGS [V]"
    "VTH [V]"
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
disp('tabla transferencia \n')
%% 2.9 Exportacion de la tabla de resultados

rutaTabla = fullfile(root,'Tabla3.xlsx');

writetable(Tabla3,rutaTabla);
disp('Resultados \n')
