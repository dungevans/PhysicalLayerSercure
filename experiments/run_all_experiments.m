% run_all_experiments.m
% Script tổng hợp chạy lần lượt toàn bộ thí nghiệm tái tạo đồ thị bài báo:
%   - Fig. 2(a): Average Effective Rank vs K (J = 6)
%   - Fig. 2(b): Average Effective Rank vs J (K = 6)
%   - Fig. 3 (proposed) & Kiểm chứng 3 ràng buộc SINR Bob, SINR Eve, CRB Sensing

clear; clc; close all;
root_dir = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root_dir));

num_mc_fig2 = 10; % Tăng lên 100 nếu muốn chạy full Monte Carlo như bài báo
num_mc_fig3 = 10;

fprintf('=== 1/3: Đang chạy thí nghiệm Fig. 2(a) (N_mc = %d) ===\n', num_mc_fig2);
exp_fig2a(num_mc_fig2);

fprintf('\n=== 2/3: Đang chạy thí nghiệm Fig. 2(b) (N_mc = %d) ===\n', num_mc_fig2);
exp_fig2b(num_mc_fig2);

fprintf('\n=== 3/3: Đang chạy thí nghiệm Fig. 3 (proposed) & Kiểm chứng ràng buộc (N_mc = %d) ===\n', num_mc_fig3);
exp_verify_sdr(num_mc_fig3);

fprintf('\n=== Đang tổng hợp và xuất các file ảnh đồ thị ===\n');
plot_paper_figures();
fprintf('Hoàn tất! Xem kết quả tại: experiments/results/\n');
