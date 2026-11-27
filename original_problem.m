%% ORIGINAL PROBLEM : constant surface heat flux on a semi-infinite solid
%  T(x,t) = Ti + (2*q0/k)*sqrt(alpha*t/pi)*exp(-x^2/(4*alpha*t))
%              - (q0*x/k)*erfc( x/(2*sqrt(alpha*t)) )
%
%  The flux q0 is applied for all t > 0 (it is never switched off).
%  Run this file, then run modified_problem.m, then compare_both.m

clear; clc; close all;

%% 1. Input data  (keep identical to modified_problem.m)
k     = 50;          % thermal conductivity            [W/m.K]
alpha = 1.3e-5;      % thermal diffusivity             [m^2/s]
q0    = 5e5;         % surface heat flux               [W/m^2]
Ti    = 300;         % initial temperature             [K]

times = [0.1 0.25 0.5 1 2 5];          % times for T-vs-depth plot [s]
x     = linspace(0, 0.030, 600);       % depth grid                [m]
tt    = unique([linspace(0, 6, 3000), times]);   % time grid [s] (includes the plot times)
xd    = [0 0.001 0.002 0.005];         % depths for T-vs-time plot [m]

%% 2. Solution
T_orig = zeros(numel(times), numel(x));          % T(x) at each time
for i = 1:numel(times)
    T_orig(i,:) = Ti + Ffun(x, times(i), q0, k, alpha);
end

Ts_orig = Ti + Ffun(0, tt, q0, k, alpha);        % surface temperature vs time

Td_orig = zeros(numel(xd), numel(tt));           % T(t) at fixed depths
for j = 1:numel(xd)
    Td_orig(j,:) = Ti + Ffun(xd(j), tt, q0, k, alpha);
end

%% 3. Plots
figure('Name','Original: T vs depth');
hold on; grid on; box on;
for i = 1:numel(times)
    plot(x*1e3, T_orig(i,:), 'LineWidth', 1.8, ...
         'DisplayName', sprintf('t = %g s', times(i)));
end
xlabel('Depth, x (mm)'); ylabel('Temperature, T (K)');
title('Original problem (constant flux): T vs depth');
legend('Location','northeast');
saveas(gcf, 'original_T_vs_depth.png');

figure('Name','Original: surface temperature');
plot(tt, Ts_orig, 'r', 'LineWidth', 2); grid on; box on;
xlabel('Time, t (s)'); ylabel('Surface temperature, T(0,t) (K)');
title('Original problem: surface temperature history');
saveas(gcf, 'original_surface_vs_time.png');

figure('Name','Original: T vs time at fixed depths');
hold on; grid on; box on;
for j = 1:numel(xd)
    plot(tt, Td_orig(j,:), 'LineWidth', 1.8, ...
         'DisplayName', sprintf('x = %g mm', xd(j)*1e3));
end
xlabel('Time, t (s)'); ylabel('Temperature, T (K)');
title('Original problem: temperature history at fixed depths');
legend('Location','northwest');
saveas(gcf, 'original_T_vs_time.png');

%% 4. Print surface temperature rise  (check against the README table)
fprintf('\nORIGINAL PROBLEM - surface temperature rise (K)\n');
fprintf('   t (s)    T(0,t)-Ti (K)\n');
for t = times
    fprintf('  %6.2f    %8.2f\n', t, Ffun(0, t, q0, k, alpha));
end

%% 5. Save results for compare_both.m
save('original_results.mat', 'k','alpha','q0','Ti','times','x','tt','xd', ...
     'T_orig','Ts_orig','Td_orig');
fprintf('\nSaved: original_results.mat and 3 PNG figures.\n');
