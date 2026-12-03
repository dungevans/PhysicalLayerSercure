%% MAIN.M - Kiểm chứng toàn luồng giải pháp Secure ISAC Beamforming (SDR)
clear; clc; close all;

% 1. Thêm toàn bộ thư mục con vào đường dẫn
addpath(genpath(pwd));

%% 2. Khởi tạo cấu hình và sinh kênh
cfg = sim_config();
rng(cfg.rng_seed);

[H, F, G] = generate_channel(cfg);

%% 3. Giải bài toán tối ưu Beamforming bằng SDR
fprintf('Đang giải bài toán SDR với Nt=%d, Nr=%d, K=%d, J=%d, T=%d, alpha=%.2f...\n', ...
    cfg.Nt, cfg.Nr, cfg.K, cfg.J, cfg.T, cfg.alpha);

tic;
[w_opt, W_opt, W_AN, status] = solve_sdr(...
    H, F, ...
    cfg.gamma, cfg.rho, cfg.beta, ...
    cfg.T, cfg.sigma_C2, cfg.sigma_J2, cfg.sigma_S2, cfg.alpha);
elapsed_time = toc;

fprintf('Trạng thái CVX : %s (Thời gian: %.2f giây)\n', status, elapsed_time);

if ~(strcmp(status, 'Solved') || strcmp(status, 'Inaccurate/Solved'))
    error('Bài toán không tìm được nghiệm khả thi (Infeasible/Failed).');
end

%% 4. Mô phỏng truyền dẫn sóng mang gốc trên khối T ký hiệu
S     = generate_symbols(cfg);
B     = generate_artificial_noise(cfg, W_AN);
X     = transmit_signal(cfg, w_opt, S, B);

Y_bob = receive_bob(cfg, X, H);
R_eve = receive_eve(cfg, X, F);
Z_rad = receive_radar(cfg, X, G); %#ok<NASGU>

%% 5. Tính toán các chỉ số Lý thuyết & Mô phỏng
% Tổng ma trận hiệp phương sai thực tế sau trích xuất vector rank-1 w_opt
W_vec_sum = w_opt * w_opt' + W_AN;

P_th_dB   = 10 * log10(real(trace(W_vec_sum)));
P_sim_dB  = 10 * log10(mean(sum(abs(X).^2, 1)));

avg_eff_rank = compute_eff_rank(W_opt);

% SINR của Bob (dB)
SINR_bob_th_dB  = 10 * log10(SINR_bob_theory(cfg, H, w_opt, W_AN));
SINR_bob_sim_dB = 10 * log10(SINR_bob_sim(Y_bob, H, w_opt, S));

% SINR của Eve (ma trận J x K, tính theo dB)
SINR_eve_th_dB  = 10 * log10(SINR_eve_theory(cfg, F, w_opt, W_AN));
SINR_eve_sim_dB = 10 * log10(SINR_eve_sim(R_eve, F, w_opt, S));

% CRB Sensing (dB)
[crb_th, crb_sim] = compute_crb(cfg, W_vec_sum, X);
CRB_th_dB  = 10 * log10(crb_th);
CRB_sim_dB = 10 * log10(crb_sim);

%% 6. In báo cáo kết quả
fprintf('\n======================== KẾT QUẢ KIỂM CHỨNG ========================\n');
fprintf('1. Average Effective Rank   : %.6f (Kỳ vọng ~ 1.000000)\n', avg_eff_rank);
fprintf('2. Tổng công suất phát      : Lý thuyết = %6.2f dB | Mô phỏng (T=%d) = %6.2f dB\n', ...
    P_th_dB, cfg.T, P_sim_dB);
fprintf('3. SINR Bob nhỏ nhất        : Lý thuyết = %6.2f dB | Mô phỏng (T=%d) = %6.2f dB (Yêu cầu >= %6.2f dB)\n', ...
    min(SINR_bob_th_dB), cfg.T, min(SINR_bob_sim_dB), cfg.gamma_dB);
fprintf('4. SINR Eve lớn nhất        : Lý thuyết = %6.2f dB | Mô phỏng (T=%d) = %6.2f dB (Yêu cầu <= %6.2f dB)\n', ...
    max(SINR_eve_th_dB(:)), cfg.T, max(SINR_eve_sim_dB(:)), cfg.rho_dB);
fprintf('5. CRB Sensing              : Lý thuyết = %6.2f dB | Mô phỏng (T=%d) = %6.2f dB (Yêu cầu <= %6.2f dB)\n', ...
    CRB_th_dB, cfg.T, CRB_sim_dB, cfg.beta_dB);
fprintf('====================================================================\n');
