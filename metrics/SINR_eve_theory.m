% function calculate SINR of eve in theory
function sinr = SINR_eve_theory(cfg, k, F, W, B)
    Fk = F(k, :)' * F(k, :);
    power_signal = real(trace(Fk * W(:, :, k)));

    interference = 0;
    for j = 1:cfg.K
        if j ~= k
            interference = interference + real(trace(Fk * W(:, :, j)));
        end
    end

    % optional artificial noise term if a dedicated noise beamformer is modeled
    if size(W, 3) >= cfg.K + 1
        noise_term = real(trace(Fk * W(:, :, cfg.K + 1)));
    else
        noise_term = 0;
    end

    sinr = power_signal / (interference + cfg.sigma_I2 + noise_term);
end

