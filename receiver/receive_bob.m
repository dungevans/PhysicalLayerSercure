function [Y, V] = receive_bob(cfg, X, H)
% RECEIVE_BOB Tín hiệu thu tại K người dùng hợp pháp (Bob): Y = H * X + V
    V = sqrt(cfg.sigma_C2 / 2) * (randn(cfg.K, cfg.T) + 1j * randn(cfg.K, cfg.T));
    Y = H * X + V;
end
