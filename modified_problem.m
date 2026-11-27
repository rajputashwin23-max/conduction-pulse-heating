%% MODIFIED PROBLEM : heat flux q0 applied for a finite time tp, then switched off
%  T(x,t) = Ti + F(x,t) - F(x,t-tp)*H(t-tp)
%  with F(x,t) the constant-flux solution (see Ffun.m) and H the Heaviside step.
%
%  Run original_problem.m first (or after), then this file, then compare_both.m

clear; clc; close all;

%% 1. Input data  (keep identical to original_problem.m)
k     = 50;          % thermal conductivity            [W/m.K]
alpha = 1.3e-5;      % thermal diffusivity             [m^2/s]
q0    = 5e5;         % surface heat flux during pulse  [W/m^2]
Ti    = 300;         % initial temperature             [K]
tp    = 0.5;         % pulse duration                  [s]   <-- new parameter

times = [0.1 0.25 0.5 1 2 5];          % times for T-vs-depth plot [s]
x     = linspace(0, 0.030, 600);       % depth grid                [m]
tt    = unique([linspace(0, 6, 3000), times]);   % time grid [s] (includes the plot times)
xd    = [0 0.001 0.002 0.005];         % depths for T-vs-time plot [m]

%% 2. Solution  T = Ti + F(x,t) - F(x,t-tp)   (Ffun returns 0 when t-tp <= 0)
T_mod = zeros(numel(times), numel(x));
for i = 1:numel(times)
    T_mod(i,:) = Ti + Ffun(x, times(i), q0, k, alpha) ...
                    - Ffun(x, times(i) - tp, q0, k, alpha);
end

Ts_mod = Ti + Ffun(0, tt, q0, k, alpha) - Ffun(0, tt - tp, q0, k, alpha);

Td_mod = zeros(numel(xd), numel(tt));
for j = 1:numel(xd)
    Td_mod(j,:) = Ti + Ffun(xd(j), tt, q0, k, alpha) ...
                     - Ffun(xd(j), tt - tp, q0, k, alpha);
end

%% 3. Plots
figure('Name','Modified: T vs depth');
hold on; grid on; box on;
for i = 1:numel(times)
    if times(i) <= tp, ls = '-'; else, ls = '--'; end
    plot(x*1e3, T_mod(i,:), ls, 'LineWidth', 1.8, ...
         'DisplayName', sprintf('t = %g s', times(i)));
end
xlabel('Depth, x (mm)'); ylabel('Temperature, T (K)');
title(sprintf('Modified problem (pulse t_p = %g s): T vs depth', tp));
legend('Location','northeast');
saveas(gcf, 'modified_T_vs_depth.png');

figure('Name','Modified: surface temperature');
plot(tt, Ts_mod, 'b', 'LineWidth', 2); hold on; grid on; box on;
xline(tp, ':k', 'pulse ends');
xlabel('Time, t (s)'); ylabel('Surface temperature, T(0,t) (K)');
title('Modified problem: surface temperature history');
saveas(gcf, 'modified_surface_vs_time.png');

figure('Name','Modified: T vs time at fixed depths');
hold on; grid on; box on;
for j = 1:numel(xd)
    plot(tt, Td_mod(j,:), 'LineWidth', 1.8, ...
         'DisplayName', sprintf('x = %g mm', xd(j)*1e3));
end
xline(tp, ':k');
xlabel('Time, t (s)'); ylabel('Temperature, T (K)');
title('Modified problem: temperature history at fixed depths');
legend('Location','northeast');
saveas(gcf, 'modified_T_vs_time.png');

%% 4. Print surface temperature rise  (check against the README table)
fprintf('\nMODIFIED PROBLEM - surface temperature rise (K), tp = %g s\n', tp);
fprintf('   t (s)    T(0,t)-Ti (K)\n');
for t = times
    fprintf('  %6.2f    %8.2f\n', t, ...
            Ffun(0, t, q0, k, alpha) - Ffun(0, t - tp, q0, k, alpha));
end

%% 5. Peak temperature below the surface (delayed maximum)
fprintf('\nPeak temperature rise at fixed depths (pulse case)\n');
for j = 2:numel(xd)
    [Tmax, idx] = max(Td_mod(j,:));
    fprintf('  x = %g mm : %.2f K at t = %.3f s\n', xd(j)*1e3, Tmax - Ti, tt(idx));
end

%% 6. Save results for compare_both.m
save('modified_results.mat', 'k','alpha','q0','Ti','tp','times','x','tt','xd', ...
     'T_mod','Ts_mod','Td_mod');
fprintf('\nSaved: modified_results.mat and 3 PNG figures.\n');
