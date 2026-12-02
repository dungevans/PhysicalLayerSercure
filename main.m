%% MAIN.M - Test giải pháp Secure ISAC Beamforming (SDR)
clear; clc; close all;

% 1. Thêm toàn bộ thư mục con vào đường dẫn
addpath(genpath(pwd));

%% 2. Khởi tạo cấu hình và sinh kênh
cfg = sim_config();
rng(cfg.rng_seed); % Cố định seed từ cfg

% Sinh kênh từ cfg (chỉnh lại nếu generate_channel trả về struct hoặc ít biến hơn)
[H, F, G] = generate_channel(cfg);

%% 3. Giải bài toán tối ưu Beamforming bằng SDR
fprintf('Đang giải bài toán SDR với Nt=%d, K=%d, J=%d, alpha=%.2f...\n', ...
    cfg.Nt, cfg.K, cfg.J, cfg.alpha);

tic;
[w_opt, W_opt, W_AN, status] = solve_srd(...
    H, F, ...
    cfg.gamma, cfg.rho, cfg.beta, ...
    cfg.T, cfg.sigma_C2, cfg.sigma_I2, cfg.sigma_S2, cfg.alpha);
elapsed_time = toc;

fprintf('Trạng thái CVX : %s (Thời gian: %.2f giây)\n', status, elapsed_time);

if ~(strcmp(status, 'Solved') || strcmp(status, 'Inaccurate/Solved'))
    error('Bài toán không tìm được nghiệm khả thi (Infeasible/Failed).');
end

%% 4. Kiểm chứng kết quả nghiệm tối ưu
W_sum      = sum(W_opt, 3) + W_AN;
P_total    = real(trace(W_sum));
P_total_dB = 10 * log10(P_total);

% Hạng hiệu dụng trung bình (Effective Rank - Công thức 11)
eff_ranks = zeros(cfg.K, 1);
for k = 1:cfg.K
    Wk = 0.5 * (W_opt(:, :, k) + W_opt(:, :, k)');
    eig_vals = real(eig(Wk));
    eff_ranks(k) = sum(eig_vals) / max(eig_vals);
end
avg_eff_rank = mean(eff_ranks);

% SINR thực tế của Bob (dùng vector w_opt đã trích xuất)
SINR_bob_dB = zeros(cfg.K, 1);
for k = 1:cfg.K
    hk      = H(k, :)';
    sig_pow = abs(hk' * w_opt(:, k))^2;
    int_pow = sum(abs(hk' * w_opt).^2) - sig_pow;
    an_pow  = real(hk' * W_AN * hk);
    SINR_bob_dB(k) = 10 * log10(sig_pow / (int_pow + an_pow + cfg.sigma_C2));
end

% SINR thực tế của Eve (tất cả cặp Eve i nghe lén Bob k)
SINR_eve_dB = zeros(cfg.J, cfg.K);
for i = 1:cfg.J
    fi       = F(i, :)';
    an_pow_e = real(fi' * W_AN * fi);
    for k = 1:cfg.K
        sig_pow_e = abs(fi' * w_opt(:, k))^2;
        int_pow_e = sum(abs(fi' * w_opt).^2) - sig_pow_e;
        SINR_eve_dB(i, k) = 10 * log10(sig_pow_e / (int_pow_e + an_pow_e + cfg.sigma_I2));
    end
end

% CRB Sensing thực tế
CRB_actual_dB = 10 * log10((cfg.sigma_S2 / cfg.T) * real(trace(inv(W_sum))));

%% 5. In báo cáo kết quả
fprintf('\n================ KẾT QUẢ KIỂM CHỨNG ================\n');
fprintf('1. Tổng công suất phát      : %.4f (%.2f dB)\n', P_total, P_total_dB);
fprintf('2. Average Effective Rank   : %.6f (Kỳ vọng ~ 1.000000)\n', avg_eff_rank);
fprintf('3. SINR Bob nhỏ nhất        : %.2f dB (Yêu cầu >= %.2f dB)\n', min(SINR_bob_dB), cfg.gamma_dB);
fprintf('4. SINR Eve lớn nhất        : %.2f dB (Yêu cầu <= %.2f dB)\n', max(SINR_eve_dB(:)), cfg.rho_dB);
fprintf('5. CRB Sensing thực tế      : %.2f dB (Yêu cầu <= %.2f dB)\n', CRB_actual_dB, cfg.beta_dB);
fprintf('====================================================\n');