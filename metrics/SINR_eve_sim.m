function sinr_eve = SINR_eve_sim(R_eve, F, w_opt, S, i_idx, k_idx)
% SINR_EVE_SIM Tính SINR thực nghiệm (tuyến tính) của Eve i nghe lén Bob k từ chuỗi mẫu R_eve
%
% Đầu vào:
%   R_eve : Tín hiệu thu có nhiễu tại Eve từ receive_eve (J x T)
%   F     : Ma trận kênh Eve (J x Nt), hàng i là f_i^H
%   w_opt : Ma trận vector beamforming (Nt x K)
%   S     : Ma trận ký hiệu phát của Bob (K x T)
%   i_idx : Chỉ số Eve i (tùy chọn; bỏ trống tính cho mọi i = 1..J)
%   k_idx : Chỉ số Bob k (tùy chọn; bỏ trống tính cho mọi k = 1..K)

    J = size(F, 1);
    K = size(S, 1);

    if nargin < 5 || isempty(i_idx), i_list = 1:J; else, i_list = i_idx(:)'; end
    if nargin < 6 || isempty(k_idx), k_list = 1:K; else, k_list = k_idx(:)'; end

    sinr_eve = zeros(length(i_list), length(k_list));

    for ii = 1:length(i_list)
        i   = i_list(ii);
        r_i = R_eve(i, :);
        for kk = 1:length(k_list)
            k = k_list(kk);
            % Tín hiệu của Bob k lọt sang Eve i
            d_ik = (F(i, :) * w_opt(:, k)) * S(k, :);
            % Tổng can nhiễu từ người dùng khác + nhiễu nhân tạo + nhiễu nhiệt tại Eve i
            u_ik = r_i - d_ik;

            sig_pow = mean(abs(d_ik).^2);
            in_pow  = mean(abs(u_ik).^2);
            sinr_eve(ii, kk) = sig_pow / in_pow;
        end
    end
end
