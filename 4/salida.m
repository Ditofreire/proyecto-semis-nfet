%% 4.1 Extraccion de datos de las caracteristicas de salida

% Recuperar la tabla del cuarto archivo
tablaSalidaCruda = datos{4};

% Recuperar las condiciones de polarizacion
settings_S = ajustes{4};

% Extraer los voltajes del cuerpo y la fuente
[VB_S,VS_S] = nivelesTerminales(settings_S);

% Calcular el voltaje fuente-cuerpo
VSB_S = VS_S - VB_S;

% Extraer las columnas de interes
VG_S = tablaSalidaCruda{:,1:5:end};

ID_S = tablaSalidaCruda{:,4:5:end};

VD_S = tablaSalidaCruda{:,5:5:end};

% Calcular diferencias de potencial
VGS_S = VG_S(1,:) - VS_S;

VDS_S = VD_S - VS_S;

% Numero de curvas experimentales
M_S = numel(VGS_S);

% Numero de mediciones por curva
N_S = size(ID_S,1);

% Mostrar resultados
disp('Voltajes VGS [V]')
disp(VGS_S)

disp('Voltaje VSB [V]')
disp(VSB_S)

disp('Numero de curvas')
disp(M_S)

disp('Numero de muestras por curva')
disp(N_S) 

%% 4.2 Familia de curvas ID vs VDS

fig8 = figure('Color','w', ...
              'Position',[100 100 1000 600]);

% Generar un color para cada curva
colores = parula(M_S);

hold on

for j = 1:M_S

    plot(VDS_S(:,j),ID_S(:,j)*1e6,'o-', ...
        'Color',colores(j,:), ...
        'LineWidth',1.5, ...
        'MarkerSize',4, ...
        'DisplayName', ...
        sprintf('V_{GS} = %.1f V',VGS_S(j)));

end

grid on
box on

xlabel('V_{DS} [V]')

ylabel('I_D [\muA]')

title('Caracteristicas de salida del NFET')

legend('Location','eastoutside')

set(gca,'FontSize',12)

axis padded

hold off

guardarFigura(fig8,'ID_VDS',root);

%% 4.3 Calculo del voltaje de sobreexcitacion VOV

% Recuperar el voltaje umbral de la seccion 2
VTH_S = VTH(1);

% Identificar las curvas por encima del umbral
activas = find(VGS_S > VTH_S);

% Seleccionar los voltajes de compuerta correspondientes
VGS_activas = VGS_S(activas);

% Calcular el voltaje de sobreexcitacion
VOV_S = VGS_activas - VTH_S;

% Mostrar resultados
disp('Voltaje umbral [V]')
disp(VTH_S)

disp('Posiciones de las curvas activas')
disp(activas)

disp('Voltajes de compuerta superiores al umbral [V]')
disp(VGS_activas)

disp('Voltajes de sobreexcitacion [V]')
disp(VOV_S)

%% 4.4 Limite teorico entre triodo y saturacion

% Condicion teorica de saturacion
VDS_sat_teo = VOV_S;

% Numero de curvas superiores al umbral
M_activas = numel(activas);

% Reservar memoria
ID_limite = zeros(1,M_activas);

% Localizar la frontera sobre cada curva experimental
for i = 1:M_activas

    % Posicion de la curva en las matrices originales
    j = activas(i);

    % Interpolacion lineal para ubicar el limite teorico
    ID_limite(i) = interp1( ...
        VDS_S(:,j), ...
        ID_S(:,j), ...
        VDS_sat_teo(i), ...
        'linear');

end

disp('Voltajes teoricos de saturacion [V]')
disp(VDS_sat_teo)

disp('Corrientes interpoladas en la frontera [uA]')
disp(ID_limite*1e6)

%% 4.5 Caracteristicas de salida y regiones de operacion

fig9 = figure('Color','w', ...
              'Position',[100 100 1100 650]);

hold on

% Graficar todas las curvas experimentales
for j = 1:M_S

    plot(VDS_S(:,j),ID_S(:,j)*1e6,'o-', ...
        'Color',colores(j,:), ...
        'LineWidth',1.5, ...
        'MarkerSize',4, ...
        'DisplayName', ...
        sprintf('V_{GS} = %.1f V',VGS_S(j)));

end

% Graficar la frontera teorica
fiables = VGS_activas>=.90-1e-6; % Se conserva el barrido de 0.80 V, sin marcar rodilla.
plot(VDS_sat_teo(fiables),ID_limite(fiables)*1e6,'k--o', ...
    'LineWidth',2, ...
    'MarkerSize',7, ...
    'MarkerFaceColor','w', ...
    'DisplayName','V_{DS,sat} = V_{OV}');

grid on
box on

xlabel('V_{DS} [V]')

ylabel('I_D [\muA]')

title('Regiones de operacion del NFET')

subtitle(sprintf('V_{SB} = %.2f V, Corte de referencia = %.4f V', ...
    VSB_S,VTH_S));

% Identificacion de las regiones
text(0.10,0.82,'Triodo', ...
    'Units','normalized', ...
    'FontSize',13, ...
    'FontWeight','bold');

text(0.68,0.80,'Saturacion', ...
    'Units','normalized', ...
    'FontSize',13, ...
    'FontWeight','bold');

text(0.70,0.09,'Corte ideal', ...
    'Units','normalized', ...
    'FontSize',11, ...
    'FontWeight','bold');

legend('Location','eastoutside')

set(gca,'FontSize',12)

axis padded

hold off

guardarFigura(fig9,'salida',root);

%% 4.6 Identificacion grafica del inicio de saturacion

% Reservar memoria
VDS_sat_exp = nan(1,M_activas);

ID_sat_exp = nan(1,M_activas);

if seleccionarRodillas
% Crear figura para la seleccion manual
fig10 = figure('Color','w', ...
               'Position',[100 100 900 550]);

for i = 1:M_activas

    j = activas(i);

    % Limpiar la figura antes de mostrar otra curva
    clf(fig10)

    % Graficar la curva experimental
    plot(VDS_S(:,j),ID_S(:,j)*1e6,'bo-', ...
        'LineWidth',1.5, ...
        'MarkerSize',6);

    grid on
    box on

    xlabel('V_{DS} [V]')

    ylabel('I_D [\muA]')

    title(sprintf('V_{GS} = %.2f V',VGS_S(j)))

    subtitle(['Seleccione la rodilla con un clic. ' ...
              'Presione Enter si no es identificable.'])

    set(gca,'FontSize',12)

    axis padded

    % Seleccionar un punto con el raton
    [x,~] = ginput(1);

    % Comprobar que se selecciono un punto
    if ~isempty(x)

        % Buscar la muestra experimental mas cercana
        [~,k] = min(abs(VDS_S(:,j)-x));

        % Guardar las coordenadas medidas
        VDS_sat_exp(i) = VDS_S(k,j);

        ID_sat_exp(i) = ID_S(k,j);

    end

end

disp('Voltajes experimentales de saturacion [V]')

disp(VDS_sat_exp)

%% 4.7 Comparacion entre saturacion teorica y experimental

% Recuperar la figura de las regiones de operacion
figure(fig9)

hold on

% Agregar los puntos experimentales seleccionados
plot(VDS_sat_exp,ID_sat_exp*1e6,'rx', ...
    'MarkerSize',12, ...
    'LineWidth',2, ...
    'DisplayName','Inicio experimental de saturacion');

legend('Location','eastoutside')

hold off

% Guardar figura actualizada
guardarFigura(fig9,'salida_comparacion',root);
end

%% 4.8 Tabla de resultados de las caracteristicas de salida

% Diferencia entre teoria y experimento
delta_Vsat = VDS_sat_exp - VDS_sat_teo;

% Construir tabla
TablaSalida = table( ...
    VGS_activas.', ...
    VOV_S.', ...
    VDS_sat_exp.', ...
    delta_Vsat.', ...
    'VariableNames', ...
    {'VGS_V','VOV_V','VDS_sat_exp_V','Delta_Vsat_V'});

disp('Resultados de las caracteristicas de salida')

disp(TablaSalida)

% Exportar tabla a Excel
rutaSalida = fullfile(root,'TablaSalida.xlsx');

writetable(TablaSalida,rutaSalida);

%% 4.9 Comprobar los puntos comunes sin interpolar entre barridos.
pares = zeros(2*M_S,4);
for j=1:M_S
    for t=1:2
        a = find(abs(VGS(:,t)-VGS_S(j))<1e-6);
        b = find(abs(VDS_S(:,j)-VDS(t))<1e-6);
        assert(isscalar(a) && isscalar(b))
        pares(2*j-2+t,:) = [VGS_S(j),VDS(t),1e6*ID(a,t),1e6*ID_S(b,j)];
    end
end
Cruce = array2table(pares,'VariableNames', ...
    {'VGS_V','VDS_V','ID_transferencia_uA','ID_salida_uA'});
writetable(Cruce,fullfile(root,'Cruce_barridos.xlsx'))
