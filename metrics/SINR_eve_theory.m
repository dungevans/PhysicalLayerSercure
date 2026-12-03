function sinr_eve = SINR_eve_theory(cfg, F, beamformer, W_AN, i_idx, k_idx)
% SINR_EVE_THEORY Tính SINR lý thuyết (tuyến tính) của Eve i khi nghe lén Bob k
%
% Đầu vào:
%   cfg        : Struct cấu hình hệ thống
%   F          : Ma trận kênh Eve (J x Nt), hàng thứ i là f_i^H
%   beamformer : Vector beamforming w_opt (Nt x K) HOẶC hiệp phương sai W_opt (Nt x Nt x K)
%   W_AN       : Hiệp phương sai nhiễu nhân tạo W_{K+1} (Nt x Nt, tùy chọn)
%   i_idx      : Chỉ số Eve i (tùy chọn; bỏ trống tính cho mọi i = 1..J)
%   k_idx      : Chỉ số Bob k (tùy chọn; bỏ trống tính cho mọi k = 1..K)
%
% Đầu ra:
%   sinr_eve   : Ma trận (J x K) nếu không truyền i_idx, k_idx; hoặc giá trị tương ứng

    J  = size(F, 1);
    Nt = size(F, 2);
    K  = cfg.K;

    if isfield(cfg, 'sigma_J2')
        sigmaJ2 = cfg.sigma_J2;
    else
        sigmaJ2 = cfg.sigma_I2;
    end

    if nargin < 4 || isempty(W_AN)
        if ndims(beamformer) == 3 && size(beamformer, 3) >= K + 1
            W_AN = beamformer(:, :, K + 1);
        else
            W_AN = zeros(Nt, Nt);
        end
    end

    if nargin < 5 || isempty(i_idx), i_list = 1:J; else, i_list = i_idx(:)'; end
    if nargin < 6 || isempty(k_idx), k_list = 1:K; else, k_list = k_idx(:)'; end

    use_vec = ismatrix(beamformer) && isequal(size(beamformer), [Nt, K]);
    sinr_eve = zeros(length(i_list), length(k_list));

    for ii = 1:length(i_list)
        i  = i_list(ii);
        fi = F(i, :)';

        if use_vec
            all_user_pow = abs(fi' * beamformer).^2; % 1 x K
            an_pow       = real(fi' * W_AN * fi);
            total_user   = sum(all_user_pow);
            for kk = 1:length(k_list)
                k = k_list(kk);
                sig_pow = all_user_pow(k);
                int_pow = total_user - sig_pow;
                sinr_eve(ii, kk) = sig_pow / (int_pow + an_pow + sigmaJ2);
            end
        else
            Fi = fi * fi';
            user_pow = zeros(1, K);
            for j = 1:K
                user_pow(j) = real(trace(beamformer(:, :, j) * Fi));
            end
            an_pow     = real(trace(W_AN * Fi));
            total_user = sum(user_pow);
            for kk = 1:length(k_list)
                k = k_list(kk);
                sig_pow = user_pow(k);
                int_pow = total_user - sig_pow;
                sinr_eve(ii, kk) = sig_pow / (int_pow + an_pow + sigmaJ2);
            end
        end
    end
end
