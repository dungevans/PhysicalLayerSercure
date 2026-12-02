function [w_opt, W_opt, W_AN, status] = solve_srd(H, F, gamma_lin, rho_lin, beta_lin, T, sigmaC2, sigmaJ2, sigmaS2, alpha)
% SDR_BEAMFORMING Giải bài toán (3) - Secure ISAC Beamforming bằng SDR (CVX)
%
% Đầu vào:
%   H         : Ma trận kênh Bob (K x Nt), hàng thứ k là h_k^H
%   F         : Ma trận kênh Eve (J x Nt), hàng thứ i là f_i^H
%   gamma_lin : Ngưỡng SINR của Bob (dạng tuyến tính, VD: 10^(10/10))
%   rho_lin   : Ngưỡng SINR tối đa của Eve (dạng tuyến tính, VD: 10^(-10/10))
%   beta_lin  : Ngưỡng CRB sensing (dạng tuyến tính, VD: 10^(-10/10))
%   T         : Độ dài khối (block length, VD: 800)
%   sigmaC2   : Công suất nhiễu tại Bob
%   sigmaJ2   : Công suất nhiễu tại Eve
%   sigmaS2   : Công suất nhiễu tại radar sensing
%   alpha     : Trọng số phạt cho W_{K+1}, chọn alpha = 0.99 để đảm bảo rank-1
%
% Đầu ra:
%   w_opt     : Ma trận vector beamforming của K Bob (Nt x K), cột k là w_k^*
%   W_opt     : Cell array hoặc mảng 3D (Nt x Nt x K) chứa W_1^*, ..., W_K^*
%   W_AN      : Ma trận hiệp phương sai nhiễu nhân tạo/radar W_{K+1}^* (Nt x Nt)
%   status    : Trạng thái nghiệm từ CVX ('Solved', 'Infeasible', ...)

    [K, Nt] = size(H);
    J = size(F, 1);

    % Hỗ trợ cả trường hợp gamma_lin, rho_lin là số vô hướng hoặc vector
    if isscalar(gamma_lin), gamma_lin = repmat(gamma_lin, K, 1); end
    if isscalar(rho_lin),   rho_lin   = repmat(rho_lin, J, 1);   end

    % Tính trước các ma trận kênh rank-1: H_k = h_k * h_k^H, F_i = f_i * f_i^H
    % Lưu ý: Trong bài báo, hàng k của H là h_k^H => h_k = H(k, :)'
    Hk = zeros(Nt, Nt, K);
    for k = 1:K
        hk = H(k, :)';
        Hk(:, :, k) = hk * hk';
    end

    Fi = zeros(Nt, Nt, J);
    for i = 1:J
        fi = F(i, :)';
        Fi(:, :, i) = fi * fi';
    end

    % Khởi tạo bài toán SDP trong CVX
    cvx_begin sdp quiet
        % Khai báo biến tối ưu Hermitian bán xác định dương (PSD)
        variable W(Nt, Nt, K+1) hermitian semidefinite
        variable Y(Nt, Nt) hermitian semidefinite

        % Tính tổng ma trận hiệp phương sai tín hiệu phát: sum_{k=1}^{K+1} W_k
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
            for k = 1:K
                % (1/gamma_k)*tr(W_k H_k) >= sum_{j != k} tr(W_j H_k) + sigmaC2
                % Viết gọn thành: (1 + 1/gamma_k)*tr(W_k H_k) >= tr(W_sum H_k) + sigmaC2
                (1 + 1/gamma_lin(k)) * real(trace(W(:, :, k) * Hk(:, :, k))) ...
                    >= real(trace(W_sum * Hk(:, :, k))) + sigmaC2;
            end

            % --- Ràng buộc (1c): Chống nghe lén (SINR) cho từng Eve i, Bob k ---
            for i = 1:J
                for k = 1:K
                    % (1/rho_i)*tr(W_k F_i) <= sum_{j != k} tr(W_j F_i) + sigmaJ2
                    % Viết gọn thành: (1 + 1/rho_i)*tr(W_k F_i) <= tr(W_sum F_i) + sigmaJ2
                    (1 + 1/rho_lin(i)) * real(trace(W(:, :, k) * Fi(:, :, i))) ...
                        <= real(trace(W_sum * Fi(:, :, i))) + sigmaJ2;
                end
            end

            % --- Ràng buộc (2): CRB Sensing thông qua Schur complement ---
            real(trace(Y)) <= beta_lin * T / sigmaS2;
            [Y, eye(Nt); eye(Nt), W_sum] >= 0;
    cvx_end

    status = cvx_status;
    W_opt = W(:, :, 1:K);
    W_AN  = W(:, :, K+1);
    w_opt = zeros(Nt, K);

    % --- Trích xuất vector beamforming w_k^* bằng phân rã trị riêng ---
    if strcmp(status, 'Solved') || strcmp(status, 'Inaccurate/Solved')
        for k = 1:K
            % Đảm bảo tính đối xứng Hermitian do sai số số học
            Wk = 0.5 * (W_opt(:, :, k) + W_opt(:, :, k)');
            [V, D] = eig(Wk);
            [lambda_max, idx] = max(real(diag(D)));
            if lambda_max > 0
                w_opt(:, k) = sqrt(lambda_max) * V(:, idx);
            end
        end
    end
end