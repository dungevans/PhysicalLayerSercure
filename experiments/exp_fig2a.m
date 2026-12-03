function results = exp_fig2a(num_mc, K_values, out_file)
% EXP_FIG2A Tái tạo Fig. 2(a) trong bài báo:
%   Average Effective Rank theo số người dùng hợp pháp K (cố định J = 6)
%   So sánh giữa alpha = 1 và alpha = 0.99.
%
% Cách dùng:
%   exp_fig2a()               % Chạy mặc định với K = 2:2:20 và vẽ đồ thị
%   exp_fig2a(20)             % Chạy với 20 lần sinh kênh (realizations)

    root_dir = fileparts(fileparts(mfilename('fullpath')));
    addpath(genpath(root_dir));

    cfg = sim_config();
    if nargin < 1 || isempty(num_mc)
        num_mc = 10;
    end
    if nargin < 2 || isempty(K_values)
        K_values = 2:2:20;
    end

    res_dir = fullfile(root_dir, 'experiments', 'results');
    if ~exist(res_dir, 'dir'), mkdir(res_dir); end
    if nargin < 3 || isempty(out_file)
        out_file = fullfile(res_dir, 'fig2a_data.mat');
        do_plot = true;
    else
        do_plot = false;
    end

    cfg.J = 6;
    num_K = length(K_values);
    eff_rank_a1  = nan(num_K, num_mc);
    eff_rank_a99 = nan(num_K, num_mc);

    K_max = max(20, max(K_values));
    for ik = 1:num_K
        cfg.K = K_values(ik);
        for mc = 1:num_mc
            % Sinh tập kênh lồng nhau theo mc để đường cong mượt và khớp với Fig. 2(b) tại K=J=6
            rng(1000 + mc);
            cfg_bank   = cfg;
            cfg_bank.K = K_max;
            cfg_bank.J = 20;
            [H_full, F_full, ~] = generate_channel(cfg_bank);
            H = H_full(1:cfg.K, :);
            F = F_full(1:cfg.J, :);

            % Trường hợp alpha = 1
            [~, W1, ~, st1] = solve_sdr(H, F, cfg.gamma, cfg.rho, cfg.beta, ...
                cfg.T, cfg.sigma_C2, cfg.sigma_J2, cfg.sigma_S2, 1.0);
            if strcmp(st1, 'Solved') || strcmp(st1, 'Inaccurate/Solved')
                eff_rank_a1(ik, mc) = compute_eff_rank(W1);
            end

            % Trường hợp alpha = 0.99
            [~, W99, ~, st99] = solve_sdr(H, F, cfg.gamma, cfg.rho, cfg.beta, ...
                cfg.T, cfg.sigma_C2, cfg.sigma_J2, cfg.sigma_S2, 0.99);
            if strcmp(st99, 'Solved') || strcmp(st99, 'Inaccurate/Solved')
                eff_rank_a99(ik, mc) = compute_eff_rank(W99);
            end

            fprintf('[Fig2a] K=%2d, mc=%2d/%2d | rank(a=1)=%.4f, rank(a=0.99)=%.6f\n', ...
                cfg.K, mc, num_mc, eff_rank_a1(ik, mc), eff_rank_a99(ik, mc));
        end
    end

    results.K_values         = K_values;
    results.J                = cfg.J;
    results.num_mc           = num_mc;
    results.eff_rank_a1      = eff_rank_a1;
    results.eff_rank_a99     = eff_rank_a99;
    results.avg_eff_rank_a1  = mean(eff_rank_a1, 2, 'omitnan');
    results.avg_eff_rank_a99 = mean(eff_rank_a99, 2, 'omitnan');

    save(out_file, 'results');

    if do_plot
        fig = figure('Visible', 'off', 'Position', [100, 100, 560, 440], 'Color', 'w');
        try theme(fig, 'light'); catch, end
        plot(K_values, results.avg_eff_rank_a1, '-dr', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', '\alpha = 1');
        hold on;
        plot(K_values, results.avg_eff_rank_a99, '-ob', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', '\alpha = 0.99');
        grid on; box on;
        set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.75 0.75 0.75], 'GridAlpha', 0.6);
        xlim([min(K_values), max(K_values)]);
        ylim([0, 5]);
        xticks([5, 10, 15, 20]);
        xlabel('Number of Legitimate Users (K)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        ylabel('Average Effective Rank', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        title(sprintf('Fig. 2(a): Effective Rank vs K (J = %d)', cfg.J), 'FontSize', 13, 'Color', 'k');
        lgd = legend('Location', 'northeast', 'FontSize', 11);
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);
        exportgraphics(fig, fullfile(res_dir, 'fig2a.png'), 'Resolution', 200, 'BackgroundColor', 'white');
        close(fig);
    end
end
