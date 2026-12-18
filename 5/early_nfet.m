function R = early_nfet(archivo,ventana,out,grupo)
% Ajuste independiente por grupo. Corriente en microamperios, voltajes en V.
T = readtable(archivo,'Sheet','Data','VariableNamingRule','preserve');
S = readcell(archivo,'Sheet','Settings');
% El orden de los terminales de Settings cambia entre grupos.
[VB,VS] = nivelesTerminales(S);
assert(isscalar(VS) && isscalar(VB) && abs(VS-VB)<1e-6)
VG = T{:,1:5:end} - VS;
ID = T{:,4:5:end} * 1e6;
VD = T{:,5:5:end} - VS;
assert(isequal(size(VD),[25 13]) && all(diff(VD)>0,'all'))
assert(all(isfinite([VG ID VD]),'all') && all(abs(VG-VG(1,:))<1e-6,'all'))

% Comparar las mismas cuatro polarizaciones en ambos archivos.
objetivo = [0.90; 1.00; 1.10; 1.20];
tol = 1e-6;   % Excel guarda 0.65 V como 0.649999976... V.
valores = nan(numel(objetivo),15);
for j = 1:numel(objetivo)
    c = find(abs(VG(1,:)-objetivo(j))<tol);
    assert(isscalar(c),'No se encontro una unica curva para este VGS')
    v = VD(:,c);
    i = ID(:,c);
    dentro = v>=ventana(1)-tol & v<=ventana(2)+tol;
    x = v(dentro);
    y = i(dentro);
    assert(numel(x)>=3)
    % Ajustar ID = m*VDS + b. Un microamperio/voltio es un microsiemens.
    p = polyfit(x,y,1);
    m = p(1);
    b = p(2);
    pred = polyval(p,x);
    R2 = 1 - sum((y-pred).^2)/sum((y-mean(y)).^2);
    % En este modelo la recta debe cortar el eje a tension negativa.
    VA = NaN;
    lambda = NaN;
    if m>0 && b>0
        VA = b/m;
        lambda = 1/VA;
    end
    % Sensibilidad: repetir el ajuste omitiendo el primer punto de la ventana.
    q = polyfit(x(2:end),y(2:end),1);
    VA2 = NaN;
    if q(1)>0 && q(2)>0, VA2=q(2)/q(1); end
    punto = find(abs(v-1.0)<tol);
    assert(isscalar(punto))
    % Error estandar OLS condicional. No describe el error del instrumento.
    sm = sqrt(sum((y-pred).^2)/(numel(x)-2)/sum((x-mean(x)).^2));
    % Variar el inicio y conservar el signo del corte aun si es positivo.
    cortes = nan(1,3);
    iniciosVA = [.60 .70 .75];
    for h = 1:numel(iniciosVA)
        usar = v>=iniciosVA(h)-tol & v<=ventana(2)+tol;
        ajuste = polyfit(v(usar),i(usar),1);
        cortes(h) = -ajuste(2)/ajuste(1);
    end
    valores(j,:) = [VG(1,c),numel(x),m,b,R2,-b/m,VA,lambda,VA2, ...
        v(punto),i(punto),sm,cortes];
    X{j} = x;
    Y{j} = y;
end
R = array2table(valores,'VariableNames',{'VGS_V','N','m_uS','b_uA','R2', ...
    'corte_V','VA_V','lambda_invV','VA_sin_primero_V','VDS_punto_V','ID_punto_uA', ...
    'SE_m_uS','corte060_V','corte070_V','corte075_V'});
writetable(R,fullfile(out,['early_' grupo '.xlsx']))
trazar(X,Y,R,out,grupo)
end

function trazar(X,Y,R,out,grupo)
% Colores por tension. Los circulos son muestras y las lineas, ajustes.
paleta = [0.00 .38 .58; .77 .31 .08; .00 .48 .38; .43 .25 .65];
tinta = [.10 .18 .26];
f = figure('Color','w','Position',[60 60 1080 690]);
L = tiledlayout(f,2,2,'Padding','compact','TileSpacing','compact');
for j = 1:height(R)
    a = nexttile(L);
    x = X{j}; y = Y{j}; col = paleta(j,:);
    plot(a,x,R.m_uS(j)*x+R.b_uA(j),'-','Color',col,'LineWidth',2.4)
    hold(a,'on')
    plot(a,x,y,'o','MarkerSize',7,'LineWidth',1.9,'Color',col,'MarkerFaceColor','w')
    titulo = sprintf('V_{GS} = %.2f V    |    R^2 = %.3f',R.VGS_V(j),R.R2(j));
    title(a,titulo,'FontSize',15,'Color',tinta)
    xlim(a,[min(x)-.03 max(x)+.03]); xticks(a,0.7:0.1:1.2)
    margen = .20*(max(y)-min(y));
    ylim(a,[min(y)-margen,max(y)+margen])
    xlabel(a,'V_{DS} (V)'); ylabel(a,'I_D (\muA)')
    estilo(a,tinta)
end
title(L,[grupo '    |    Ajustes en saturación, V_{SB} = 0 V'], ...
    'Color',tinta,'FontSize',18)
guardar(f,out,['ajustes_' grupo])

f = figure('Color','w','Position',[60 60 1080 530]);
a = axes(f); hold(a,'on')
ok = find(isfinite(R.VA_V));
izq = -ceil(max(R.VA_V(ok)))-1;
xlim(a,[izq 2]); ylim(a,[-.7 15.2])
xline(a,0,'-','Color',[.50 .55 .60],'HandleVisibility','off')
yline(a,0,'-','Color',[.50 .55 .60],'HandleVisibility','off')
for j = ok.'
    col = paleta(j,:);
    x = X{j}; y = Y{j}; m = R.m_uS(j); b = R.b_uA(j);
    xx = [-R.VA_V(j) x(1)];
    etiqueta = sprintf('V_{GS} = %.2f V     V_A = %.2f V',R.VGS_V(j),R.VA_V(j));
    plot(a,xx,m*xx+b,'--','Color',col,'LineWidth',2.1,'DisplayName',etiqueta)
    plot(a,x,m*x+b,'-','Color',col,'LineWidth',3,'HandleVisibility','off')
    plot(a,x,y,'.','Color',col,'MarkerSize',10,'HandleVisibility','off')
    plot(a,-R.VA_V(j),0,'o','LineWidth',1.9,'MarkerSize',8, ...
        'MarkerFaceColor','w','Color',col,'HandleVisibility','off')
end
estilo(a,tinta)
title(a,[grupo '    |    Extrapolación al eje de drenador, V_{SB} = 0 V'], ...
    'FontSize',17,'Color',tinta)
xlabel(a,'V_{DS} (V)'); ylabel(a,'I_D (\muA)')
legend(a,'Location','northwest','Box','off','FontSize',14)
guardar(f,out,['early_' grupo])
end

function estilo(a,tinta)
set(a,'FontName','Arial','FontSize',14,'Box','off','TickDir','out', ...
    'XColor',tinta,'YColor',tinta,'GridAlpha',.14,'LineWidth',1)
grid(a,'on')
end

function guardar(f,out,nombre)
exportgraphics(f,fullfile(out,[nombre '.pdf']),'ContentType','vector','BackgroundColor','white')
exportgraphics(f,fullfile(out,[nombre '.png']),'Resolution',165,'BackgroundColor','white')
end
