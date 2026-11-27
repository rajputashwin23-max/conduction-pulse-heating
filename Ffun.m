function F = Ffun(x, t, q0, k, alpha)
% Ffun  Constant-flux solution of a semi-infinite solid (excess temperature)
%
%   F(x,t) = (2*q0/k)*sqrt(alpha*t/pi)*exp(-x^2/(4*alpha*t))
%            - (q0*x/k)*erfc( x/(2*sqrt(alpha*t)) )          for t > 0
%   F(x,t) = 0                                               for t <= 0
%
% Inputs  x     : depth (m)       - scalar, vector or matrix
%         t     : time (s)        - scalar, or same size as x
%         q0    : surface heat flux (W/m^2)
%         k     : thermal conductivity (W/m.K)
%         alpha : thermal diffusivity (m^2/s)
% Output  F     : temperature rise above the initial temperature (K)
%
% This file is used by original_problem.m, modified_problem.m and compare_both.m.

    tpos = max(t, realmin);          % avoid division by zero when t <= 0
    F = (2*q0/k) .* sqrt(alpha*tpos/pi) .* exp(-x.^2 ./ (4*alpha*tpos)) ...
        - (q0*x/k) .* erfc(x ./ (2*sqrt(alpha*tpos)));
    F = F .* (t > 0);                % set F = 0 where t <= 0
end
