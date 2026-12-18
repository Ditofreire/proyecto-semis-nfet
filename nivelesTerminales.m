function [VB,VS,VD] = nivelesTerminales(S,fila)
% Localizar el bloque de Settings y leer por nombre, incluso si cambia el orden.
if nargin < 2
    fila = find(strcmp(S(:,1),'Start/Level'));
end
assert(isscalar(fila),'Seleccione una sola fila de Start/Level')
cab = find(strcmp(S(1:fila,1),'Device Terminal'),1,'last');
assert(~isempty(cab),'Falta Device Terminal')
nombres = string(S(cab,2:end));
niveles = str2double(string(S(fila,2:end)));
VB = niveles(nombres=="Bulk");
VS = niveles(nombres=="Source");
VD = niveles(nombres=="Drain");
assert(isscalar(VB) && isscalar(VS) && isscalar(VD) && all(isfinite([VB VS VD])))
end
