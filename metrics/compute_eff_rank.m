function [avg_eff_rank, eff_ranks] = compute_eff_rank(W_opt)
% COMPUTE_EFF_RANK Tính hạng hiệu dụng (Effective Rank) theo công thức (11) của bài báo
%   effrank({W_k}_{k=1}^K) = (1/K) * sum_{k=1}^K (tr(W_k) / lambda_1(W_k))

    K = size(W_opt, 3);
    eff_ranks = zeros(K, 1);

    for k = 1:K
        Wk = 0.5 * (W_opt(:, :, k) + W_opt(:, :, k)');
        eig_vals = max(real(eig(Wk)), 0);
        lambda_max = max(eig_vals);
        if lambda_max > 0
            eff_ranks(k) = sum(eig_vals) / lambda_max;
        else
            eff_ranks(k) = 0;
        end
    end

    avg_eff_rank = mean(eff_ranks);
end
