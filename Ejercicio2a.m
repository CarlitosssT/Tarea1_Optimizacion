%% Región factible

clear; clc; close all;

% =======================
% Restricciones A x <= b
% =======================
A = [ 0  -1;
      2  -1;
     -2   1;
     -2  -1;
      2   1;
      0   1];

b = [5; 6; 2; 6; 2; 1];

labels = {
    'x2 >= -5'
    'x2 >= 2x1 - 6'
    'x2 <= 2 + 2x1'
    'x2 >= -6 - 2x1'
    'x2 <= 2 - 2x1'
    'x2 <= 1'
};

M = 12;


pg = polyshape([-M M M -M], [-M -M M M]);

for k = 1:size(A,1)

    % Semiplano k
    hk = halfplanePoly(A(k,:), b(k), M);

    % Region acumulada
    pg = intersect(pg, hk);

    % Nueva figura
    figure('Color','w');
    hold on; grid on; axis equal;
    xlim([-M M]); ylim([-M M]);

    xlabel('x1');
    ylabel('x2');

    % Dibujar todas las rectas hasta k
    for j = 1:k
        plotBoundaryLine(A(j,:), b(j), M);
    end

    % Dibujar region factible acumulada
    plot(pg, ...
        'FaceAlpha', 0.3, ...
        'EdgeColor','k', ...
        'LineWidth',1.5);

    title(['Paso ', num2str(k), ': Region factible con ', labels{k}]);
end


%% ==========================================================
%% FUNCIONES AUXILIARES
%% ==========================================================

function P = halfplanePoly(a, beta, M)
% Semiplano a*x <= beta recortado a [-M,M]^2

    boxPts = [-M -M;
               M -M;
               M  M;
              -M  M];
    pts = [];

    % Vertices de la caja que cumplen la desigualdad
    for i = 1:4
        if a*boxPts(i,:)' <= beta + 1e-9
            pts = [pts; boxPts(i,:)]; %#ok<AGROW>
        end
    end

    % Intersecciones con los bordes de la caja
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
        plot(x1, x2, 'k--','LineWidth',1.2);
    else
        x1 = beta/a(1);
        plot([x1 x1], [-M M], 'k--','LineWidth',1.2);
    end
end
