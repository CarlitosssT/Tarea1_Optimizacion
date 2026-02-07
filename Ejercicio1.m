%Datos
x=[1;2;3;5;7;8;10];
y=[5/2;7/2;10;10;17;15;22];
n=numel(x);
%Variables [a;b;t], se escoge t como variable de decision
f=[0;0;1];
% Desigualdades: A*z <= bvec
A=[x,ones(n,1),-ones(n,1); %  ax + b - t <= y
    -x,-ones(n,1),-ones(n,1)];% -ax - b - t <= -y
bvec=[y;-y];
%Cotas
lb=[0;0;0];
ub=[inf;inf;inf];

[z]=linprog(f,A,bvec,[],[],lb,ub);
% Resultados
a = z(1)
b = z(2)
t = z(3)

figure; hold on; grid on;
plot(x, y, 'o');
xx = linspace(min(x), max(x), 200)';
yy = a*xx + b;
plot(xx, yy, '-');
plot(xx, yy + t, '--');
plot(xx, yy - t, '--');
xlabel('x'); ylabel('y');
title('Ajuste minimax (L_\infty) con linprog');
legend('Datos','Recta','Banda +t','Banda -t','Location','best');
