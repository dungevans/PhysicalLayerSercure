function sinr_bob = SINR_bob_theory(cfg, H, beamformer, W_AN, k_idx)
% SINR_BOB_THEORY Tính SINR lý thuyết (tuyến tính) tại Bob theo công thức bài báo
%
% Đầu vào:
%   cfg        : Struct cấu hình hệ thống
%   H          : Ma trận kênh Bob (K x Nt), hàng thứ k là h_k^H
%   beamformer : Vector beamforming w_opt (Nt x K) HOẶC hiệp phương sai W_opt (Nt x Nt x K)
%   W_AN       : Hiệp phương sai nhiễu nhân tạo W_{K+1} (Nt x Nt, tùy chọn)
%   k_idx      : Chỉ số người dùng k cần tính (tùy chọn; bỏ trống sẽ trả về vector K x 1)

    K  = size(H, 1);
    Nt = size(H, 2);

    if nargin < 4 || isempty(W_AN)
        if ndims(beamformer) == 3 && size(beamformer, 3) >= K + 1
            W_AN = beamformer(:, :, K + 1);
        else
            W_AN = zeros(Nt, Nt);
        end
    end

    if nargin < 5 || isempty(k_idx)
        k_list = 1:K;
    else
        k_list = k_idx(:)';
    end

    use_vec = ismatrix(beamformer) && isequal(size(beamformer), [Nt, K]);
    sinr_bob = zeros(length(k_list), 1);

    for idx = 1:length(k_list)
        k  = k_list(idx);
        hk = H(k, :)';

        if use_vec
            sig_pow = abs(hk' * beamformer(:, k))^2;
            int_pow = sum(abs(hk' * beamformer).^2) - sig_pow;
            an_pow  = real(hk' * W_AN * hk);
        else
            Hk = hk * hk';
            sig_pow = real(trace(beamformer(:, :, k) * Hk));
            int_pow = 0;
            for j = 1:K
                if j ~= k
                    int_pow = int_pow + real(trace(beamformer(:, :, j) * Hk));
                end
            end
            an_pow = real(trace(W_AN * Hk));
        end

        sinr_bob(idx) = sig_pow / (int_pow + an_pow + cfg.sigma_C2);
    end
end
