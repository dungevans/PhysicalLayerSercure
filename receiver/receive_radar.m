function [Z, V] = receive_radar(cfg, X, G)
% RECEIVE_RADAR Tín hiệu phản xạ thu tại mảng anten radar của BS: Z = G * X + V
    V = sqrt(cfg.sigma_S2 / 2) * (randn(cfg.Nr, cfg.T) + 1j * randn(cfg.Nr, cfg.T));
    Z = G * X + V;
end
