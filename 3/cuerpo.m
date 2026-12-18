%% 3.1 Lectura de datos del efecto de cuerpo

% Archivo correspondiente al ensayo de cuerpo
archivo_B = fullfile(carpeta,archivos{3});

% Hojas que contienen las mediciones
hojas_B = {
    'Data'
    'Append1'
    'Append2'
    'Append3'
    'Append4'
};

% Numero de ensayos
M_B = numel(hojas_B);

% Leer todas las hojas experimentales
for j = 1:M_B

    datos_B{j} = readtable(archivo_B, ...
                           'Sheet',hojas_B{j});

end

% Mostrar las primeras cinco mediciones de cada ensayo
for j = 1:M_B

    disp(hojas_B{j})

    disp(datos_B{j}(1:5,:))

end


%% 3.2 Extraccion de las condiciones de polarizacion

% Recuperar la hoja Settings
settings_B = ajustes{3};

% Buscar las filas que contienen Start/Level
filas_B = find(strcmp(settings_B(:,1),'Start/Level'));

% Invertir el orden para comenzar por Data
filas_B = flipud(filas_B);

% Verificar que existe una configuracion por ensayo
assert(numel(filas_B)==M_B, ...
    'Revisar las configuraciones de BULK.xls');

% Reservar memoria
VB_B = zeros(M_B,1);
VS_B = zeros(M_B,1);
VD_B = zeros(M_B,1);

% Extraer los voltajes de cada terminal
for j = 1:M_B

    fila = filas_B(j);

    [VB_B(j),VS_B(j),VD_B(j)] = nivelesTerminales(settings_B,fila);

end

% Calcular las diferencias de potencial
VSB_B = VS_B - VB_B;

VDS_B = VD_B - VS_B;

% Verificar que se leyeron correctamente los voltajes
assert(all(isfinite(VSB_B)))
assert(all(isfinite(VDS_B)))

% Construir tabla de condiciones experimentales
Condiciones_B = table(hojas_B,VB_B,VS_B,VD_B,VSB_B,VDS_B);

disp('Condiciones experimentales del efecto de cuerpo')

disp(Condiciones_B)

%% 3.3 Extraccion de ID y VGS para todos los ensayos

% Numero de muestras por ensayo
N_B = height(datos_B{1});

% Reservar memoria
VGS_B = zeros(N_B,M_B);

ID_B = zeros(N_B,M_B);

% Extraer las mediciones
for j = 1:M_B

    % Comprobar que todas las hojas tengan igual longitud
    assert(height(datos_B{j})==N_B)

    % Voltaje compuerta-fuente
    VGS_B(:,j) = datos_B{j}.GateV - VS_B(j);

    % Corriente de drenador
    ID_B(:,j) = datos_B{j}.DrainI;

end

% Comprobar los valores registrados
assert(all(isfinite(VGS_B(:))))
assert(all(isfinite(ID_B(:))))

% Comprobar que el barrido sea creciente
assert(all(diff(VGS_B,1,1)>0,'all'))

disp('Dimensiones de la matriz VGS')

disp(size(VGS_B))

disp('Dimensiones de la matriz ID')

disp(size(ID_B))

%% 3.4 Graficas de todas las mediciones de BULK

fig4 = figure('Color','w');

hold on

for j = 1:M_B

    plot(VGS_B(:,j),ID_B(:,j)*1e6,'o-', ...
        'LineWidth',1.5, ...
        'MarkerSize',4, ...
        'DisplayName', ...
        sprintf('V_{SB} = %.2f V, V_{DS} = %.2f V', ...
        VSB_B(j),VDS_B(j)));

end

grid on
box on

xlabel('V_{GS} [V]')

ylabel('I_D [\muA]')

title('Caracteristicas de transferencia registradas en BULK')

legend('Location','northwest')

set(gca,'FontSize',12)

hold off

guardarFigura(fig4,'BULK_completo',root);

%% 3.5 Seleccion de ensayos con VDS constante

% Voltaje especificado por la guia
VDS_ref = 0.05;

% Tolerancia numerica para comparar voltajes
tol = 1e-6;

% Encontrar las mediciones con VDS = 50 mV
seleccion_B = find(abs(VDS_B-VDS_ref)<tol);

% Numero de ensayos comparables
M_cuerpo = numel(seleccion_B);

% Extraer las columnas correspondientes
VGS_cuerpo = VGS_B(:,seleccion_B);

ID_cuerpo = ID_B(:,seleccion_B);

VSB_cuerpo = VSB_B(seleccion_B);

VDS_cuerpo = VDS_B(seleccion_B);

% Comprobar que existan dos o mas valores distintos de VSB
assert(numel(unique(VSB_cuerpo))>=2, ...
    'No hay suficientes condiciones de cuerpo comparables');

% Mostrar ensayos seleccionados
disp('Ensayos con VDS constante')

disp(Condiciones_B(seleccion_B,:))

%% 3.6 Calculo de la transconductancia del efecto de cuerpo

% Reservar memoria
gm_cuerpo = zeros(size(ID_cuerpo));

for j = 1:M_cuerpo

    % Diferencia hacia adelante
    gm_cuerpo(1,j) = ...
        (ID_cuerpo(2,j)-ID_cuerpo(1,j)) / ...
        (VGS_cuerpo(2,j)-VGS_cuerpo(1,j));

    % Diferencias centrales
    for i = 2:N_B-1

        deltaID_B = ID_cuerpo(i+1,j) ...
                  - ID_cuerpo(i-1,j);

        deltaVGS_B = VGS_cuerpo(i+1,j) ...
                   - VGS_cuerpo(i-1,j);

        gm_cuerpo(i,j) = deltaID_B/deltaVGS_B;

    end

    % Diferencia hacia atras
    gm_cuerpo(N_B,j) = ...
        (ID_cuerpo(N_B,j)-ID_cuerpo(N_B-1,j)) / ...
        (VGS_cuerpo(N_B,j)-VGS_cuerpo(N_B-1,j));

end

disp('Transconductancias del efecto de cuerpo [uS]')

disp(gm_cuerpo*1e6)

%% 3.6.1 Comprobacion mediante gradient

gm_verificacion = zeros(size(gm_cuerpo));

for j = 1:M_cuerpo

    gm_verificacion(:,j) = gradient( ...
        ID_cuerpo(:,j),VGS_cuerpo(:,j));

end

error_gm = abs(gm_cuerpo-gm_verificacion);

disp('Diferencia maxima entre ambos metodos [S]')

disp(max(error_gm,[],'all'))

%% 3.7 Graficas de ID y gm para el efecto de cuerpo

fig5 = figure('Color','w', ...
              'Position',[100 100 1100 450]);

tiledlayout(1,2,'TileSpacing','compact', ...
                'Padding','compact');

% ==========================================
% Primera grafica: ID vs VGS
% ==========================================

nexttile(1)

hold on

for j = 1:M_cuerpo

    plot(VGS_cuerpo(:,j),ID_cuerpo(:,j)*1e6, ...
        'o-', ...
        'LineWidth',1.5, ...
        'MarkerSize',5, ...
        'DisplayName', ...
        sprintf('V_{SB} = %.2f V',VSB_cuerpo(j)));

end

grid on
box on

xlabel('V_{GS} [V]')

ylabel('I_D [\muA]')

title('Caracteristicas de transferencia')

legend('Location','northwest')

set(gca,'FontSize',11)

hold off

% ==========================================
% Segunda grafica: gm vs VGS
% ==========================================

nexttile(2)

hold on

for j = 1:M_cuerpo

    plot(VGS_cuerpo(:,j),gm_cuerpo(:,j)*1e6, ...
        'o-', ...
        'LineWidth',1.5, ...
        'MarkerSize',5, ...
        'DisplayName', ...
        sprintf('V_{SB} = %.2f V',VSB_cuerpo(j)));

end

grid on
box on

xlabel('V_{GS} [V]')

ylabel('g_m [\muS]')

title('Transconductancia')

legend('Location','northwest')

set(gca,'FontSize',11)

hold off

% Titulo general
sgtitle('Efecto de cuerpo con V_{DS} = 50 mV')

% Guardar figura
guardarFigura(fig5,'cuerpo',root);

%% 3.8 Extraccion del VTH para cada VSB

% Reservar memoria
gm_max_B = zeros(M_cuerpo,1);

indice_B = zeros(M_cuerpo,1);

VGS_max_B = zeros(M_cuerpo,1);

ID_gm_max_B = zeros(M_cuerpo,1);

VTH_B = zeros(M_cuerpo,1);

for j = 1:M_cuerpo

    % Encontrar la transconductancia maxima
    [gm_max_B(j),indice_B(j)] = max(gm_cuerpo(:,j));

    % Guardar posicion del maximo
    k = indice_B(j);

    % Obtener coordenadas del punto de tangencia
    VGS_max_B(j) = VGS_cuerpo(k,j);

    ID_gm_max_B(j) = ID_cuerpo(k,j);

    % Calcular voltaje umbral
    VTH_B(j) = VGS_max_B(j) ...
             - ID_gm_max_B(j)/gm_max_B(j);

    % Comprobar si el maximo esta en un extremo
    if k == 1 || k == N_B

        fprintf(['Advertencia: maximo de gm en un ' ...
                 'extremo para VSB = %.2f V\n'], ...
                 VSB_cuerpo(j));

    end

end

disp('Voltajes umbral en funcion de VSB [V]')

disp(VTH_B)

disp('Transconductancias maximas [uS]')

disp(gm_max_B*1e6)

%% 3.9 Rectas tangentes del efecto de cuerpo

fig6 = figure('Color','w', ...
              'Position',[100 100 1100 450]);

tiledlayout(1,M_cuerpo, ...
    'TileSpacing','compact', ...
    'Padding','compact');

for j = 1:M_cuerpo

    nexttile(j)

    % Construccion de la recta tangente
    x_tan_B = [VTH_B(j),VGS_max_B(j)];

    y_tan_B = ID_gm_max_B(j) + ...
        gm_max_B(j)*(x_tan_B-VGS_max_B(j));

    % Curva experimental
    plot(VGS_cuerpo(:,j),ID_cuerpo(:,j)*1e6, ...
        'bo-', ...
        'LineWidth',1.5, ...
        'MarkerSize',4);

    hold on

    % Recta tangente
    plot(x_tan_B,y_tan_B*1e6,'r--', ...
        'LineWidth',2);

    % Punto de tangencia
    plot(VGS_max_B(j),ID_gm_max_B(j)*1e6, ...
        'ro', ...
        'MarkerSize',9, ...
        'MarkerFaceColor','r');

    % Voltaje umbral
    plot(VTH_B(j),0,'kx', ...
        'MarkerSize',12, ...
        'LineWidth',2);

    xline(VTH_B(j),'k--', ...
        'HandleVisibility','off');

    yline(0,'k:', ...
        'HandleVisibility','off');

    grid on
    box on

    xlabel('V_{GS} [V]')

    ylabel('I_D [\muA]')

    title(sprintf('V_{SB} = %.2f V',VSB_cuerpo(j)))

    legend('Datos experimentales', ...
           'Recta tangente', ...
           'Punto de tangencia', ...
           sprintf('V_{TH} = %.4f V',VTH_B(j)), ...
           'Location','northwest');

    axis padded

    set(gca,'FontSize',11)

    hold off

end

sgtitle('Extraccion del voltaje umbral para distintos V_{SB}')

guardarFigura(fig6,'VTH_cuerpo',root);

%% 3.10 Voltaje umbral en funcion de VSB

fig7 = figure('Color','w');

plot(VSB_cuerpo,VTH_B,'bo', ...
    'MarkerSize',9, ...
    'MarkerFaceColor','b', ...
    'LineWidth',1.5);

hold on

% Etiquetar los puntos experimentales
for j = 1:M_cuerpo

    text(VSB_cuerpo(j),VTH_B(j), ...
        sprintf('  %.4f V',VTH_B(j)), ...
        'FontSize',11, ...
        'VerticalAlignment','bottom');

end

grid on
box on

xlabel('V_{SB} [V]')

ylabel('V_{TH}^{ext} [V]')

title('Variacion del voltaje umbral con V_{SB}')

xticks(sort(VSB_cuerpo))

axis padded

set(gca,'FontSize',12)

hold off

guardarFigura(fig7,'VTH_VSB',root);

%% 3.11 Tabla de resultados del efecto de cuerpo

Tabla5 = table(VSB_cuerpo,VTH_B,gm_max_B*1e6, ...
    'VariableNames', ...
    {'VSB_V','VTH_V','gm_max_uS'});

disp('Tabla 5. Caracterizacion del efecto de cuerpo')

disp(Tabla5)

% Exportar tabla a Excel
rutaTabla5 = fullfile(root,'Tabla5.xlsx');

writetable(Tabla5,rutaTabla5);

%% 3.12 Exportacion de las condiciones experimentales

rutaCondiciones = fullfile(root, ...
    'Condiciones_BULK.xlsx');

writetable(Condiciones_B,rutaCondiciones);

%% 3.13 Comparar los cortes con el mismo criterio en ambos barridos.
assert(numel(seleccion_B)==2 && all(abs(VSB_cuerpo(:)-[0;-.05])<1e-6))
cortesB = zeros(5,2);
for j=1:2
    v = VGS_cuerpo(:,j);
    i = ID_cuerpo(:,j);
    idx = abs(v-.95)<1e-6 | abs(v-1)<1e-6;
    tramo = v>=.85-1e-6 & v<=1.05+1e-6;
    recta = polyfit(v(tramo),i(tramo),1);
    vtEquipo = datos_B{seleccion_B(j)}.VT(1);
    cortesB(:,j) = [VTH_B(j); v(idx)-i(idx)./gm_cuerpo(idx,j); ...
                    -recta(2)/recta(1); vtEquipo];
end
metodo = ["gm maximo";"Tangente 0.95 V";"Tangente 1.00 V";"Recta 0.85 a 1.05 V";"VT instrumento"];
CuerpoMetodos = table(metodo,cortesB(:,1),cortesB(:,2),1000*diff(cortesB,1,2), ...
    'VariableNames',{'Metodo','VT0_V','VT_directa_V','Cambio_mV'});
writetable(CuerpoMetodos,fullfile(root,'Sensibilidad_cuerpo.xlsx'))
disp(CuerpoMetodos)
