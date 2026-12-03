function [crb_theory, crb_sim] = compute_crb(cfg, W_sum, X)
% COMPUTE_CRB Tính giới hạn Cramér-Rao (CRB) cho ước lượng ma trận phản xạ radar G
%
% Đầu vào:
%   cfg   : Struct cấu hình hệ thống
%   W_sum : Tổng ma trận hiệp phương sai phát R_X = sum_{k=1}^{K+1} W_k (Nt x Nt)
%   X     : Ma trận tín hiệu phát thực tế (Nt x T, tùy chọn để tính CRB mẫu)
%
% Đầu ra:
%   crb_theory : CRB lý thuyết (tuyến tính) = (sigma_S^2 / T) * tr(W_sum^{-1})
%   crb_sim    : CRB thực nghiệm trên khối T ký hiệu = sigma_S^2 * tr((X * X^H)^{-1})

    W_sum = 0.5 * (W_sum + W_sum');
    crb_theory = (cfg.sigma_S2 / cfg.T) * real(trace(W_sum \ eye(cfg.Nt)));

    if nargout > 1
        if nargin >= 3 && ~isempty(X)
            R_sample = X * X';
            R_sample = 0.5 * (R_sample + R_sample');
            crb_sim  = cfg.sigma_S2 * real(trace(R_sample \ eye(cfg.Nt)));
        else
            crb_sim = NaN;
        end
    end
end
