function [w_opt, W_opt, W_AN, status] = solve_sdr(H, F, gamma_lin, rho_lin, beta_lin, T, sigmaC2, sigmaJ2, sigmaS2, alpha)
% SOLVE_SDR Giải bài toán (3) - Secure ISAC Beamforming bằng SDR (CVX)
%
% Đầu vào:
%   H         : Ma trận kênh Bob (K x Nt), hàng thứ k là h_k^H
%   F         : Ma trận kênh Eve (J x Nt), hàng thứ i là f_i^H
%   gamma_lin : Ngưỡng SINR tối thiểu của Bob (tuyến tính, vô hướng hoặc K x 1)
%   rho_lin   : Ngưỡng SINR tối đa của Eve (tuyến tính, vô hướng hoặc J x 1)
%   beta_lin  : Ngưỡng CRB sensing tối đa (tuyến tính)
%   T         : Độ dài khối ký hiệu (block length, VD: 800)
%   sigmaC2   : Phương sai nhiễu tại Bob (sigma_C^2)
%   sigmaJ2   : Phương sai nhiễu tại Eve (sigma_J^2)
%   sigmaS2   : Phương sai nhiễu tại radar sensing (sigma_S^2)
%   alpha     : Trọng số cho W_{K+1}, chọn alpha in (0, 1) (VD: 0.99) để đảm bảo rank-1
%
% Đầu ra:
%   w_opt     : Ma trận vector beamforming tối ưu của K Bob (Nt x K), cột k là w_k^*
%   W_opt     : Mảng 3D (Nt x Nt x K) chứa W_1^*, ..., W_K^*
%   W_AN      : Ma trận hiệp phương sai nhiễu nhân tạo/radar W_{K+1}^* (Nt x Nt)
%   status    : Trạng thái nghiệm từ CVX ('Solved', 'Inaccurate/Solved', ...)

    % Tự động nạp CVX nếu chưa có trong MATLAB path
    if ~exist('cvx_begin', 'file')
        default_cvx = '/home/dung/Downloads/matlab_R2026a_Linux/cvx/cvx_startup.m';
        if isfile(default_cvx)
            run(default_cvx);
        else
            error('Không tìm thấy CVX trong đường dẫn MATLAB. Vui lòng chạy cvx_setup trước.');
        end
    end

    [K, Nt] = size(H);
    J = size(F, 1);

    % Hỗ trợ cả trường hợp gamma_lin, rho_lin là số vô hướng hoặc vector
    if isscalar(gamma_lin), gamma_lin = repmat(gamma_lin, K, 1); end
    if isscalar(rho_lin),   rho_lin   = repmat(rho_lin, J, 1);   end

    % Khởi tạo bài toán SDP trong CVX
    cvx_begin sdp quiet
        variable W(Nt, Nt, K+1) hermitian semidefinite
        variable Y(Nt, Nt) hermitian

        W_sum = sum(W, 3);

        % --- Hàm mục tiêu (3a) ---
        obj = 0;
        for k = 1:K
            obj = obj + real(trace(W(:, :, k)));
        end
        obj = obj + alpha * real(trace(W(:, :, K+1)));
        minimize(obj)

        subject to
            % --- Ràng buộc (1b): QoS (SINR) cho từng Bob k = 1..K ---
            % Lưu ý: tr(W_k * H_k) = h_k^H * W_k * h_k
            for k = 1:K
                hk = H(k, :)';
                (1 + 1/gamma_lin(k)) * real(hk' * W(:, :, k) * hk) ...
                    >= real(hk' * W_sum * hk) + sigmaC2;
            end

            % --- Ràng buộc (1c): Chống nghe lén (SINR) cho từng cặp Eve i, Bob k ---
            % Lưu ý: tr(W_k * F_i) = f_i^H * W_k * f_i
            for i = 1:J
                fi = F(i, :)';
                rhs_eve_i = real(fi' * W_sum * fi) + sigmaJ2;
                for k = 1:K
                    (1 + 1/rho_lin(i)) * real(fi' * W(:, :, k) * fi) <= rhs_eve_i;
                end
            end

            % --- Ràng buộc (2): CRB Sensing thông qua Schur complement ---
            real(trace(Y)) <= beta_lin * T / sigmaS2;
            [Y, eye(Nt); eye(Nt), W_sum] >= 0;
    cvx_end

    status = cvx_status;
    W_opt = zeros(Nt, Nt, K);
    W_AN  = zeros(Nt, Nt);
    w_opt = zeros(Nt, K);

    % --- Trích xuất nghiệm và chuẩn hóa đối xứng Hermitian ---
    if strcmp(status, 'Solved') || strcmp(status, 'Inaccurate/Solved')
        W_AN = 0.5 * (W(:, :, K+1) + W(:, :, K+1)');
        for k = 1:K
            Wk = 0.5 * (W(:, :, k) + W(:, :, k)');
            W_opt(:, :, k) = Wk;
            [V, D] = eig(Wk);
            [lambda_max, idx] = max(real(diag(D)));
            if lambda_max > 0
                w_opt(:, k) = sqrt(lambda_max) * V(:, idx);
            end
        end
    end
end
