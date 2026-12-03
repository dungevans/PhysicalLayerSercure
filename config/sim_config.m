% sim_config.m
function cfg = sim_config()
    % ===== System dimensions =====
    cfg.Nt = 30;        % transmit antennas at BS
    cfg.Nr = 20;        % radar receive antennas
    cfg.K  = 6;         % number of legitimate users (Bob)
    cfg.J  = 6;         % number of eavesdroppers (Eve)
    cfg.T  = 800;       % block length (symbols)

    % ===== Noise powers =====
    cfg.sigma_C2 = 1;           % Bob noise variance (sigma_C^2)
    cfg.sigma_J2 = 1;           % Eve noise variance (sigma_J^2 in paper)
    cfg.sigma_I2 = cfg.sigma_J2;% Alias giu tuong thich nguoc
    cfg.sigma_S2 = 1;           % Sensing noise variance (sigma_S^2)

    % ===== Performance targets =====
    cfg.gamma_dB = 10;      % Bob SINR target (dB)
    cfg.rho_dB   = -10;     % Eve SINR cap (dB)
    cfg.beta_dB  = -10;     % CRB target (dB)

    % ===== Derived linear thresholds =====
    cfg.gamma = 10^(cfg.gamma_dB / 10);
    cfg.rho   = 10^(cfg.rho_dB / 10);
    cfg.beta  = 10^(cfg.beta_dB / 10);

    % ===== Optimization =====
    cfg.alpha = 0.99;   % SDR weight parameter in (0, 1) ensuring rank-1

    % ===== Simulation & Environment =====
    cfg.num_realizations = 100;
    cfg.rng_seed = 42;
    cfg.cvx_startup = '/home/dung/Downloads/matlab_R2026a_Linux/cvx/cvx_startup.m';
end
