function X = transmit_signal(cfg, beamformer, S, B)
% TRANSMIT_SIGNAL Tổng hợp tín hiệu phát tại BS: X = sum_{k=1}^K w_k * s_k + B
%
% Đầu vào:
%   cfg        : Struct cấu hình hệ thống
%   beamformer : Ma trận vector beamforming w_opt (Nt x K), HOẶC
%                mảng 3D hiệp phương sai W_opt (Nt x Nt x K)
%   S          : Ma trận ký hiệu thông tin (K x T)
%   B          : Ma trận nhiễu nhân tạo / tín hiệu dò radar (Nt x T, tùy chọn)

    if nargin < 4 || isempty(B)
        B = zeros(cfg.Nt, cfg.T);
    end

    if ismatrix(beamformer) && isequal(size(beamformer), [cfg.Nt, cfg.K])
        w_mat = beamformer;
    else
        w_mat = zeros(cfg.Nt, cfg.K);
        for k = 1:cfg.K
            Wk = 0.5 * (beamformer(:, :, k) + beamformer(:, :, k)');
            [V, D] = eig(Wk);
            [lambda_max, idx] = max(real(diag(D)));
            if lambda_max > 0
                w_mat(:, k) = sqrt(lambda_max) * V(:, idx);
            end
        end
    end

    X = w_mat * S + B;
end
