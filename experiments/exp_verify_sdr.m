function results = exp_verify_sdr(num_mc, gamma_dB_list, out_file)
% EXP_VERIFY_SDR Kiểm chứng toàn diện giải pháp SDR đề xuất (proposed) theo yêu cầu SINR gamma:
%   1) Tái tạo đường công suất phát của giải pháp đề xuất (proposed) trên Fig. 3
%      (J = K = 12, rho = -15 dB, beta = -20 dB, alpha = 0.99, gamma = 0:5:30 dB).
%   2) Kiểm chứng đồng thời các chỉ số Lý thuyết vs Mô phỏng sóng mang (T = 800):
%      - Min SINR của Bob so với ngưỡng yêu cầu gamma
%      - Max SINR của Eve so với trần cho phép rho
%      - CRB Sensing so với trần cho phép beta

    root_dir = fileparts(fileparts(mfilename('fullpath')));
    addpath(genpath(root_dir));

    cfg = sim_config();
    if nargin < 1 || isempty(num_mc)
        num_mc = 10;
    end
    if nargin < 2 || isempty(gamma_dB_list)
        gamma_dB_list = 0:5:30;
    end

    res_dir = fullfile(root_dir, 'experiments', 'results');
    if ~exist(res_dir, 'dir'), mkdir(res_dir); end
    if nargin < 3 || isempty(out_file)
        out_file = fullfile(res_dir, 'verify_sdr_data.mat');
        do_plot = true;
    else
        do_plot = false;
    end

    % Cấu hình của Fig. 3 trong bài báo
    cfg.K       = 12;
    cfg.J       = 12;
    cfg.rho_dB  = -15;
    cfg.rho     = 10^(cfg.rho_dB / 10);
    cfg.beta_dB = -20;
    cfg.beta    = 10^(cfg.beta_dB / 10);
    cfg.alpha   = 0.99;

    num_g = length(gamma_dB_list);
    pow_th_lin      = nan(num_g, num_mc);
    pow_sim_lin     = nan(num_g, num_mc);
    min_bob_th_dB   = nan(num_g, num_mc);
    min_bob_sim_dB  = nan(num_g, num_mc);
    max_eve_th_dB   = nan(num_g, num_mc);
    max_eve_sim_dB  = nan(num_g, num_mc);
    crb_th_dB       = nan(num_g, num_mc);
    crb_sim_dB      = nan(num_g, num_mc);
    eff_rank_mat    = nan(num_g, num_mc);

    for ig = 1:num_g
        cfg.gamma_dB = gamma_dB_list(ig);
        cfg.gamma    = 10^(cfg.gamma_dB / 10);

        for mc = 1:num_mc
            % Dùng cùng tập kênh trên mọi mức gamma để đường cong mượt và công bằng
            rng(5000 + mc);
            [H, F, ~] = generate_channel(cfg);

            [w_opt, W_opt, W_AN, st] = solve_sdr(H, F, cfg.gamma, cfg.rho, cfg.beta, ...
                cfg.T, cfg.sigma_C2, cfg.sigma_J2, cfg.sigma_S2, cfg.alpha);

            if strcmp(st, 'Solved') || strcmp(st, 'Inaccurate/Solved')
                % Mô phỏng phát và thu sóng mang trên T = 800 ký hiệu
                S     = generate_symbols(cfg);
                B     = generate_artificial_noise(cfg, W_AN);
                X     = transmit_signal(cfg, w_opt, S, B);
                Y_bob = receive_bob(cfg, X, H);
                R_eve = receive_eve(cfg, X, F);

                W_vec_sum = w_opt * w_opt' + W_AN;

                pow_th_lin(ig, mc)  = real(trace(W_vec_sum));
                pow_sim_lin(ig, mc) = mean(sum(abs(X).^2, 1));
                eff_rank_mat(ig, mc)= compute_eff_rank(W_opt);

                sb_th  = SINR_bob_theory(cfg, H, w_opt, W_AN);
                sb_sim = SINR_bob_sim(Y_bob, H, w_opt, S);
                min_bob_th_dB(ig, mc)  = 10 * log10(min(sb_th));
                min_bob_sim_dB(ig, mc) = 10 * log10(min(sb_sim));

                se_th  = SINR_eve_theory(cfg, F, w_opt, W_AN);
                se_sim = SINR_eve_sim(R_eve, F, w_opt, S);
                max_eve_th_dB(ig, mc)  = 10 * log10(max(se_th(:)));
                max_eve_sim_dB(ig, mc) = 10 * log10(max(se_sim(:)));

                [c_th, c_sim] = compute_crb(cfg, W_vec_sum, X);
                crb_th_dB(ig, mc)  = 10 * log10(c_th);
                crb_sim_dB(ig, mc) = 10 * log10(c_sim);
            end

            fprintf('[Fig3-Verify] gamma=%2d dB, mc=%2d/%2d | P=%.2f dB | rank=%.5f\n', ...
                cfg.gamma_dB, mc, num_mc, 10*log10(pow_th_lin(ig, mc)), eff_rank_mat(ig, mc));
        end
    end

    results.gamma_dB_list       = gamma_dB_list;
    results.K                   = cfg.K;
    results.J                   = cfg.J;
    results.rho_dB              = cfg.rho_dB;
    results.beta_dB             = cfg.beta_dB;
    results.num_mc              = num_mc;
    results.pow_th_lin          = pow_th_lin;
    results.pow_sim_lin         = pow_sim_lin;
    results.avg_pow_th_dB       = 10 * log10(mean(pow_th_lin, 2, 'omitnan'));
    results.avg_pow_sim_dB      = 10 * log10(mean(pow_sim_lin, 2, 'omitnan'));
    results.avg_min_bob_th_dB   = mean(min_bob_th_dB, 2, 'omitnan');
    results.avg_min_bob_sim_dB  = mean(min_bob_sim_dB, 2, 'omitnan');
    results.avg_max_eve_th_dB   = mean(max_eve_th_dB, 2, 'omitnan');
    results.avg_max_eve_sim_dB  = mean(max_eve_sim_dB, 2, 'omitnan');
    results.avg_crb_th_dB       = mean(crb_th_dB, 2, 'omitnan');
    results.avg_crb_sim_dB      = mean(crb_sim_dB, 2, 'omitnan');
    results.avg_eff_rank        = mean(eff_rank_mat, 2, 'omitnan');

    save(out_file, 'results');

    if do_plot
        plot_paper_figures();
    end
end
