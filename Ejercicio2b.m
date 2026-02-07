clear; clc; close all;

% Restricciones A x <= b
A = [ 0  -1;
      2  -1;
     -2   1;
     -2  -1;
      2   1;
      0   1];
b = [5; 6; 2; 6; 2; 1];

M = 12;

% Construir region factible
pg = polyshape([-M M M -M], [-M -M M M]);
for k = 1:size(A,1)
    hk = halfplanePoly(A(k,:), b(k), M);
    pg = intersect(pg, hk);
end

% Vertices y valores de la funcion objetivo
V  = pg.Vertices;
zV = -5*V(:,1) + 2*V(:,2);

% Optimo
[zmax, idx] = max(zV);
xopt = V(idx,1);
yopt = V(idx,2);

% Curvas de nivel
zmin = min(zV);
levels = linspace(zmin, zmax, 4);

% Grafico
figure('Color','w'); hold on; axis equal; grid on;
xlim([-M M]); ylim([-M M]);
xlabel('x1'); ylabel('x2');
title('Region factible y curvas de nivel de z = -5x1 + 2x2');

% Restricciones
for j = 1:size(A,1)
    plotBoundaryLine(A(j,:), b(j), M);
end

% Region factible
hRegion = plot(pg, 'FaceAlpha',0.25,'EdgeColor','k','LineWidth',1.6);

% Curvas de nivel
xx = linspace(-M, M, 600);
hLevels = gobjects(numel(levels),1);

for k = 1:numel(levels)
    c = levels(k);
    yy = (c + 5*xx)/2;
    hLevels(k) = plot(xx, yy, 'LineWidth',1.4);
end

% Punto optimo
hOpt = plot(xopt, yopt, 'p', 'MarkerSize',14, ...
            'MarkerFaceColor','k', 'MarkerEdgeColor','k');

legLabels = cell(numel(levels)+2,1);
legLabels{1} = 'Region factible';

for k = 1:numel(levels)
    legLabels{k+1} = sprintf('Curva de nivel: z = %.2f', levels(k));
end

legLabels{end} = 'Optimo';

legend([hRegion; hLevels; hOpt], legLabels, 'Location','best');


% FUNCIONES AUXILIARES
function P = halfplanePoly(a, beta, M)
% Semiplano a*x <= beta recortado a [-M,M]^2

    boxPts = [-M -M;
               M -M;
               M  M;
              -M  M];
    pts = [];

    for i = 1:4
        if a*boxPts(i,:)' <= beta + 1e-9
            pts = [pts; boxPts(i,:)]; %#ok<AGROW>
        end
    end

    edges = [1 2; 2 3; 3 4; 4 1];
    for e = 1:4
        p1 = boxPts(edges(e,1),:);
        p2 = boxPts(edges(e,2),:);
        d = p2 - p1;

        denom = a*d';
        if abs(denom) > 1e-12
            t = (beta - a*p1')/denom;
            if t >= 0 && t <= 1
                pts = [pts; p1 + t*d]; %#ok<AGROW>
            end
        end
    end

    if size(pts,1) < 3
        P = polyshape();
        return
    end

    K = convhull(pts(:,1), pts(:,2));
    P = polyshape(pts(K,1), pts(K,2));
end

function plotBoundaryLine(a, beta, M)
% Dibuja la recta a1*x1 + a2*x2 = beta
    if abs(a(2)) > 1e-12
        x1 = linspace(-M, M, 400);
        x2 = (beta - a(1)*x1)/a(2);
        plot(x1, x2, 'k--', 'LineWidth',1.0);
    else
        x1 = beta/a(1);
        plot([x1 x1], [-M M], 'k--', 'LineWidth',1.0);
    end
end

