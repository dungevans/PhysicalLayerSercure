PLS/
│
├── config/                  # Cấu hình hệ thống & tham số mô phỏng
│   └── sim_config.m
│
├── channel/                 # Sinh kênh truyền Rayleigh (Bob, Eve, Radar)
│   ├── generate_channel.m
│   └── channel_stats.m
│
├── signal/                  # Sinh ký hiệu, nhiễu nhân tạo & phát sóng mang
│   ├── generate_symbols.m
│   ├── generate_artificial_noise.m
│   └── transmit_signal.m
│
├── receiver/                # Mô hình tín hiệu thu có nhiễu tại máy thu
│   ├── receive_bob.m
│   ├── receive_eve.m
│   └── receive_radar.m
│
├── metrics/                 # Chỉ số đánh giá hiệu năng (Lý thuyết & Mô phỏng)
│   ├── SINR_bob_theory.m
│   ├── SINR_bob_sim.m
│   ├── SINR_eve_theory.m
│   ├── SINR_eve_sim.m
│   ├── compute_crb.m
│   └── compute_eff_rank.m
│
├── beamforming/             # Thiết kế Beamforming tối ưu
│   └── solve_sdr.m
│
├── experiments/             # Kịch bản tái tạo hình vẽ & kiểm chứng bài báo
│   ├── exp_fig2a.m
│   ├── exp_fig2b.m
│   ├── exp_verify_sdr.m
│   ├── plot_paper_figures.m
│   └── run_all_experiments.m
│
└── main.m                   # Điểm chạy kiểm chứng nhanh 1 kênh (Entry point)
