function sinr_bob = SINR_bob_sim(Y_bob, H, w_opt, S, k_idx)
% SINR_BOB_SIM Tính SINR thực nghiệm (tuyến tính) tại Bob từ chuỗi mẫu thu Y_bob
%
% Đầu vào:
%   Y_bob : Tín hiệu thu có nhiễu tại Bob từ receive_bob (K x T)
%   H     : Ma trận kênh Bob (K x Nt), hàng k là h_k^H
%   w_opt : Ma trận vector beamforming (Nt x K)
%   S     : Ma trận ký hiệu phát (K x T)
%   k_idx : Chỉ số người dùng k cần tính (tùy chọn; bỏ trống trả về vector K x 1)

    K = size(H, 1);
    if nargin < 5 || isempty(k_idx)
        k_list = 1:K;
    else
        k_list = k_idx(:)';
    end

    sinr_bob = zeros(length(k_list), 1);
    for idx = 1:length(k_list)
        k = k_list(idx);
        % Thành phần tín hiệu mong muốn thực tế của Bob k trên T khe thời gian
        d_k = (H(k, :) * w_opt(:, k)) * S(k, :);
        % Thành phần nhiễu liên người dùng + nhiễu nhân tạo + nhiễu nhiệt máy thu
        u_k = Y_bob(k, :) - d_k;

        sig_pow = mean(abs(d_k).^2);
        in_pow  = mean(abs(u_k).^2);
        sinr_bob(idx) = sig_pow / in_pow;
    end
end
