% channel_stats.m
% Kiểm tra phân phối thống kê của ma trận kênh sinh bởi generate_channel.m
addpath('config', 'channel');
cfg = sim_config();
[H, F, G] = generate_channel(cfg);

fprintf('MEAN OF H (~0): %.4f + %.4fj (|mean| = %.4f)\n', ...
    real(mean(H(:))), imag(mean(H(:))), abs(mean(H(:))));
fprintf('VAR  OF H (~1): %.4f\n', var(H(:)));
fprintf('RANK OF H (~%d): %d\n', min(cfg.K, cfg.Nt), rank(H));
