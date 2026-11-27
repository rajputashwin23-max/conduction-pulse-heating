%% COMPARE ORIGINAL (constant flux) AND MODIFIED (pulse) SOLUTIONS
%  Run original_problem.m and modified_problem.m first. They create
%  original_results.mat and modified_results.mat, which are loaded here.

clear; clc; close all;

if ~isfile('original_results.mat') || ~isfile('modified_results.mat')
    error(['Run original_problem.m and modified_problem.m first ' ...
           '(they create the .mat files needed here).']);
end
O = load('original_results.mat');
M = load('modified_results.mat');

if ~isequal(O.times, M.times) || ~isequal(O.x, M.x) || ~isequal(O.tt, M.tt) ...
        || O.q0 ~= M.q0 || O.k ~= M.k || O.alpha ~= M.alpha
    error('The two scripts must use identical input data (k, alpha, q0, grids).');
end

%% 1. Surface temperature history: original vs modified
figure('Name','Compare: surface temperature');
plot(O.tt, O.Ts_orig, 'r', 'LineWidth', 2, ...
     'DisplayName', 'Original (constant flux)'); hold on;
plot(M.tt, M.Ts_mod, 'b', 'LineWidth', 2, ...
     'DisplayName', sprintf('Modified (pulse, t_p = %g s)', M.tp));
xline(M.tp, ':k', 'pulse ends'); grid on; box on;
xlabel('Time, t (s)'); ylabel('Surface temperature, T(0,t) (K)');
title('Surface temperature: original vs modified');
legend('Location','northwest');
saveas(gcf, 'compare_surface_vs_time.png');

%% 2. Temperature vs depth at selected times (solid = original, dashed = modified)
sel = [3 4 5 6];                       % indices of times = 0.5, 1, 2, 5 s
col = lines(numel(sel));
figure('Name','Compare: T vs depth'); hold on; grid on; box on;
for n = 1:numel(sel)
    i = sel(n);
    plot(O.x*1e3, O.T_orig(i,:), '-',  'Color', col(n,:), 'LineWidth', 1.8, ...
         'DisplayName', sprintf('Original, t = %g s', O.times(i)));
    plot(M.x*1e3, M.T_mod(i,:),  '--', 'Color', col(n,:), 'LineWidth', 1.8, ...
         'DisplayName', sprintf('Modified, t = %g s', M.times(i)));
end
xlabel('Depth, x (mm)'); ylabel('Temperature, T (K)');
title('T vs depth: original (solid) vs modified (dashed)');
legend('Location','northeast','NumColumns',2);
saveas(gcf, 'compare_T_vs_depth.png');

%% 3. Temperature history at fixed depths
figure('Name','Compare: T vs time at depths'); hold on; grid on; box on;
col = lines(numel(O.xd));
for j = 1:numel(O.xd)
    plot(O.tt, O.Td_orig(j,:), '-',  'Color', col(j,:), 'LineWidth', 1.6, ...
         'DisplayName', sprintf('Original, x = %g mm', O.xd(j)*1e3));
    plot(M.tt, M.Td_mod(j,:),  '--', 'Color', col(j,:), 'LineWidth', 1.6, ...
         'DisplayName', sprintf('Modified, x = %g mm', M.xd(j)*1e3));
end
xline(M.tp, ':k');
xlabel('Time, t (s)'); ylabel('Temperature, T (K)');
title('T vs time at fixed depths: original (solid) vs modified (dashed)');
legend('Location','eastoutside');
saveas(gcf, 'compare_T_vs_time.png');

%% 4. Numerical comparison table (surface temperature rise)
fprintf('\nSURFACE TEMPERATURE RISE  T(0,t) - Ti   (K)\n');
fprintf('  t (s)   Original   Modified   Original/Modified\n');
for i = 1:numel(O.times)
    to = O.times(i);
    ro = interp1(O.tt, O.Ts_orig, to) - O.Ti;
    rm = interp1(M.tt, M.Ts_mod,  to) - M.Ti;
    fprintf('  %5.2f   %8.2f   %8.2f   %8.2f\n', to, ro, rm, ro/rm);
end

%% 5. Penetration depth (depth where the rise falls below 1 K)
fprintf('\nPENETRATION DEPTH (rise < 1 K), mm\n');
fprintf('  t (s)   Original   Modified\n');
for i = 1:numel(O.times)
    io = find(O.T_orig(i,:) - O.Ti < 1, 1, 'first');
    im = find(M.T_mod(i,:)  - M.Ti < 1, 1, 'first');
    if isempty(io), po = NaN; else, po = O.x(io)*1e3; end
    if isempty(im), pm = NaN; else, pm = M.x(im)*1e3; end
    fprintf('  %5.2f   %8.2f   %8.2f\n', O.times(i), po, pm);
end
fprintf(['\n(NaN means the 1 K depth lies beyond the plotted range of ' ...
         '%.0f mm.)\n'], O.x(end)*1e3);
