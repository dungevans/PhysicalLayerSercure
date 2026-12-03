function [R, V] = receive_eve(cfg, X, F)
% RECEIVE_EVE Tín hiệu thu tại J kẻ nghe lén (Eve): R = F * X + V
    if isfield(cfg, 'sigma_J2')
        sigma2 = cfg.sigma_J2;
    else
        sigma2 = cfg.sigma_I2;
    end
    V = sqrt(sigma2 / 2) * (randn(cfg.J, cfg.T) + 1j * randn(cfg.J, cfg.T));
    R = F * X + V;
end
