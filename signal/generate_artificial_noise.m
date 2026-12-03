function B = generate_artificial_noise(cfg, W_AN)
% GENERATE_ARTIFICIAL_NOISE Sinh tín hiệu nhiễu nhân tạo/radar b_t ~ CN(0, W_AN)
%   Hỗ trợ cả trường hợp W_AN bán xác định dương (PSD, suy biến hạng) từ SDR,
%   khắc phục lỗi của chol() khi W_AN không xác định dương nghiêm ngặt.

    W_AN = 0.5 * (W_AN + W_AN');
    [V, D] = eig(W_AN);
    eig_vals = max(real(diag(D)), 0);
    L = V * diag(sqrt(eig_vals));

    Z = (randn(cfg.Nt, cfg.T) + 1j * randn(cfg.Nt, cfg.T)) / sqrt(2);
    B = L * Z;
end
