function exp2_led_eqse()
% EXP2_LED_EQSE  Khao sat bo sung cua thi nghiem 2: penalty SNR do bang thong LED
% khi hai he thong co hieu suat pho gan bang nhau (DCO 4-QAM voi ACO 16-QAM,
% DCO 16-QAM voi ACO 256-QAM). Bias DCO co dinh o muc toi uu giai tich cho LED
% ly tuong. Cot f3dB_over_Nyquist la bang thong -3 dB thuc cua bo loc LED so voi fs/2.
cfg = init_sim();
scheme = {'dco','aco','dco','aco'};
M = [4 16 16 256];
betas = [Inf 1 0.5 0.3 0.2 0.1];
rows = [];
for k = 1:numel(M)
    o = default_opt(); o.M = M(k); o.verbose = false;
    o.beta = Inf; o.snrMode = 'elec'; o.maxBits = 1e7;
    o.minBER = 1e-4;
    bias = NaN;
    if strcmp(scheme{k},'dco')
        bias = optimum_bias(o,cfg.target); o.biasdB = bias;
    end
    for j = 1:numel(betas)
        o.beta = betas(j);
        [~,~,~,cutoff] = led_lowpass(o.beta,o.N);
        th = required_snr_theory(scheme{k},cfg.target,o);
        assert(isfinite(th),'No finite theoretical BER crossing');
        grid = floor(th)-3:0.5:ceil(th)+4;
        r = sim_link(scheme{k},grid,o);
        req = required_snr(grid,r.ber,cfg.target);
        assert(isfinite(req),'Simulated curve did not cross BER target');
        if j == 1, ref = req; end
        rows(end+1,:) = [ceil(k/2),strcmp(scheme{k},'dco'),M(k),r.se,bias,o.beta,cutoff,th,req,req-ref];
        fprintf('pair %d %s M=%d beta=%g required=%.2f penalty=%.2f dB\n',ceil(k/2),scheme{k},M(k),o.beta,req,req-ref);
    end
end
write_csv(fullfile(cfg.resDir,'exp2_led_eqse.csv'), ...
    {'pair','is_DCO','M','SE','bias_dB','beta','f3dB_over_Nyquist','req_th_dB','req_sim_dB','penalty_sim_dB'},rows);
end
