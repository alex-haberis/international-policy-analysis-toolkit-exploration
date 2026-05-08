function [residual, g1] = static_resid_g1(T, y, x, params, T_flag)
% function [residual, g1] = static_resid_g1(T, y, x, params, T_flag)
%
% Wrapper function automatically created by Dynare
%

    if T_flag
        T = FRBUS_mcap.static_g1_tt(T, y, x, params);
    end
    residual = FRBUS_mcap.static_resid(T, y, x, params, false);
    g1       = FRBUS_mcap.static_g1(T, y, x, params, false);

end
