function plot_paper_figures()
% PLOT_PAPER_FIGURES Đọc dữ liệu thực nghiệm đã lưu trong experiments/results/
%   và xuất các hình đồ thị nền sáng chuẩn bài báo khoa học:
%   1) fig2_rank_tightness.png : Ghép Fig. 2(a) và Fig. 2(b) giống bài báo
%   2) fig3_and_constraints_verification.png :
%      - Đường công suất phát 'proposed' của Fig. 3 (Lý thuyết vs Mô phỏng sóng mang)
%      - Kiểm chứng cả 3 ràng buộc SINR Bob, SINR Eve và CRB Sensing

    res_dir = fullfile(fileparts(mfilename('fullpath')), 'results');

    %% 1. Vẽ Fig. 2(a) & Fig. 2(b)
    f2a_path = fullfile(res_dir, 'fig2a_data.mat');
    f2b_path = fullfile(res_dir, 'fig2b_data.mat');

    if isfile(f2a_path) && isfile(f2b_path)
        d2a = load(f2a_path); r2a = d2a.results;
        d2b = load(f2b_path); r2b = d2b.results;

        fig2 = figure('Visible', 'off', 'Position', [80, 80, 1100, 450], 'Color', 'w');
        try theme(fig2, 'light'); catch, end
        tiledlayout(fig2, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

        % --- Subplot (a): J = 6 ---
        ax = nexttile;
        plot(r2a.K_values, r2a.avg_eff_rank_a1, '-dr', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', '\alpha = 1');
        hold on;
        plot(r2a.K_values, r2a.avg_eff_rank_a99, '-ob', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', '\alpha = 0.99');
        style_light_axes(ax);
        xlim([min(r2a.K_values), max(r2a.K_values)]);
        ylim([0, 5]);
        xticks([5, 10, 15, 20]);
        xlabel('Number of Legitimate Users (K)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        ylabel('Average Effective Rank', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        title(sprintf('(a) J = %d', r2a.J), 'FontSize', 13, 'FontWeight', 'bold', 'Color', 'k');
        lgd = legend('Location', 'northeast', 'FontSize', 11);
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);

        % --- Subplot (b): K = 6 ---
        ax = nexttile;
        plot(r2b.J_values, r2b.avg_eff_rank_a1, '-dr', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', '\alpha = 1');
        hold on;
        plot(r2b.J_values, r2b.avg_eff_rank_a99, '-ob', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', '\alpha = 0.99');
        style_light_axes(ax);
        xlim([min(r2b.J_values), max(r2b.J_values)]);
        ylim([0, 5]);
        xticks([5, 10, 15, 20]);
        xlabel('Number of Eavesdroppers (J)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        ylabel('Average Effective Rank', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        title(sprintf('(b) K = %d', r2b.K), 'FontSize', 13, 'FontWeight', 'bold', 'Color', 'k');
        lgd = legend('Location', 'northeast', 'FontSize', 11);
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);

        exportgraphics(fig2, fullfile(res_dir, 'fig2_rank_tightness.png'), ...
            'Resolution', 220, 'BackgroundColor', 'white');
        close(fig2);
        fprintf('Đã lưu đồ thị Fig. 2 tại: %s\n', fullfile(res_dir, 'fig2_rank_tightness.png'));
    end

    %% 2. Vẽ Fig. 3 (Proposed Power) & Kiểm chứng toàn diện 3 ràng buộc
    fv_path = fullfile(res_dir, 'verify_sdr_data.mat');
    if isfile(fv_path)
        dv = load(fv_path); rv = dv.results;
        g  = rv.gamma_dB_list(:);

        fig3 = figure('Visible', 'off', 'Position', [80, 80, 1160, 840], 'Color', 'w');
        try theme(fig3, 'light'); catch, end
        tiledlayout(fig3, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

        % --- Tile 1: Fig. 3 Proposed Transmit Power vs SINR target ---
        ax = nexttile;
        plot(g, rv.avg_pow_th_dB, '-+r', 'LineWidth', 2.0, 'MarkerSize', 8, ...
            'DisplayName', 'Proposed SDR (Theory)');
        hold on;
        plot(g, rv.avg_pow_sim_dB, '--ok', 'LineWidth', 1.5, 'MarkerSize', 6, ...
            'DisplayName', 'Proposed SDR (Waveform Sim, T=800)');
        style_light_axes(ax);
        xlim([min(g), max(g)]);
        ylim([0, 40]);
        xlabel('Target Bob SINR \gamma (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        ylabel('Power Consumption (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        title(sprintf('(a) Fig. 3 Proposed Power vs \\gamma (K=J=%d, \\rho=%d dB, \\beta=%d dB)', ...
            rv.K, rv.rho_dB, rv.beta_dB), 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        lgd = legend('Location', 'northwest', 'FontSize', 10);
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);

        % --- Tile 2: Kiểm chứng QoS SINR Bob >= gamma ---
        ax = nexttile;
        plot(g, g, ':k', 'LineWidth', 1.8, 'DisplayName', 'Target Threshold \gamma');
        hold on;
        plot(g, rv.avg_min_bob_th_dB, '-sb', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', 'Min Bob SINR (Theory)');
        plot(g, rv.avg_min_bob_sim_dB, '--^', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.5, 'MarkerSize', 6, ...
            'DisplayName', 'Min Bob SINR (Waveform Sim)');
        style_light_axes(ax);
        xlim([min(g), max(g)]);
        ylim([-2, 33]);
        xlabel('Target Bob SINR \gamma (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        ylabel('Achieved Min Bob SINR (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        title('(b) Communication QoS Constraint Check (1b)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        lgd = legend('Location', 'northwest', 'FontSize', 10);
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);

        % --- Tile 3: Kiểm chứng bảo mật Max SINR Eve <= rho ---
        ax = nexttile;
        yline(rv.rho_dB, '--r', 'LineWidth', 1.8, 'DisplayName', sprintf('Secrecy Cap \\rho = %d dB', rv.rho_dB));
        hold on;
        plot(g, rv.avg_max_eve_th_dB, '-sb', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', 'Max Eve SINR (Theory)');
        plot(g, rv.avg_max_eve_sim_dB, '--^', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.5, 'MarkerSize', 6, ...
            'DisplayName', 'Max Eve SINR (Waveform Sim)');
        style_light_axes(ax);
        xlim([min(g), max(g)]);
        ylim([rv.rho_dB - 3, rv.rho_dB + 2]);
        xlabel('Target Bob SINR \gamma (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        ylabel('Max Eve SINR across all (i,k) (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        title('(c) Physical-Layer Security Constraint Check (1c)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        lgd = legend('Location', 'southwest', 'FontSize', 10);
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);

        % --- Tile 4: Kiểm chứng Radar CRB <= beta ---
        ax = nexttile;
        yline(rv.beta_dB, '--r', 'LineWidth', 1.8, 'DisplayName', sprintf('Sensing Cap \\beta = %d dB', rv.beta_dB));
        hold on;
        plot(g, rv.avg_crb_th_dB, '-sb', 'LineWidth', 1.8, 'MarkerSize', 7, ...
            'DisplayName', 'Radar CRB (Theory)');
        plot(g, rv.avg_crb_sim_dB, '--^', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.5, 'MarkerSize', 6, ...
            'DisplayName', 'Radar Sample CRB (Waveform Sim)');
        style_light_axes(ax);
        xlim([min(g), max(g)]);
        ylim([rv.beta_dB - 3, rv.beta_dB + 2]);
        xlabel('Target Bob SINR \gamma (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        ylabel('Cramér-Rao Bound (dB)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
        title('(d) Radar Sensing CRB Constraint Check (1d)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
        lgd = legend('Location', 'southwest', 'FontSize', 10);
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);

        exportgraphics(fig3, fullfile(res_dir, 'fig3_and_constraints_verification.png'), ...
            'Resolution', 220, 'BackgroundColor', 'white');
        close(fig3);
        fprintf('Đã lưu đồ thị Fig. 3 & Kiểm chứng tại: %s\n', ...
            fullfile(res_dir, 'fig3_and_constraints_verification.png'));
    end
end

function style_light_axes(ax)
    grid(ax, 'on');
    box(ax, 'on');
    set(ax, 'Color', 'w', ...
            'XColor', 'k', ...
            'YColor', 'k', ...
            'GridColor', [0.75 0.75 0.75], ...
            'GridAlpha', 0.6, ...
            'LineWidth', 1.0, ...
            'FontSize', 11);
end
