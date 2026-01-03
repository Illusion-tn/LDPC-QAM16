function BER = run_simulation(bits_pad, SNR_range, cfg, dec, use_pos, nblk)
    % Setup Parallel Pool
    pool = gcp('nocreate');
    if isempty(pool), pool = parpool; end
    NW = pool.NumWorkers;
    fprintf('\nStarting Parallel Simulation on %d workers...\n', NW);
    
    BER = zeros(size(SNR_range));
    
    fprintf('SNR | Errors |   BER    | Time\n');
    fprintf('----------------------------------\n');
    
    % Unpack variables for broadcast efficiency
    K = cfg.K; Z = cfg.Z; Rate = cfg.Rate;
    Hsys = cfg.Hsys; Hfull = cfg.Hfull;
    rc = dec.row_cidx; rs = dec.row_shift;
    
    for si = 1:length(SNR_range)
        snr_db = SNR_range(si);
        
        % Tính noise cho 16-QAM
        eb = 10^(snr_db/10);
        es = eb * 4 * Rate; 
        nvar = 1 / es;
        sig = sqrt(nvar/2);
        
        bpw = ceil(nblk/NW);
        Errs = zeros(NW,1);
        Bits = zeros(NW,1);
        
        t0 = tic;
        
        parfor w = 1:NW
            b1 = (w-1)*bpw + 1;
            b2 = min(w*bpw, nblk);
            if b1 > nblk, continue; end
            
            rng(w*1000 + si); % Independent RNG
            
            nerr = 0;
            nbit = 0;
            
            for bi = b1:b2
                info = bits_pad((bi-1)*K+1 : bi*K);
                
                % A. ENCODE
                coded = perform_encode(info, Hsys, Z, use_pos);
                
                % B. MODULATION (Fixed for R2024a)
                tx = qammod(coded, 16, 'gray', 'InputType','bit', 'UnitAveragePower', true);
                
                % C. CHANNEL
                noise = sig * (randn(length(tx),1) + 1i*randn(length(tx),1));
                rx = tx + noise;
                
                % D. DEMODULATION (Fixed for R2024a)
                lmat = qamdemod(rx, 16, 'gray', 'OutputType','approxllr', ...
                    'UnitAveragePower', true, 'NoiseVariance', nvar);
                llr = max(min(lmat, 30), -30);
                
                % E. DECODE
                decoded_cw = ldpc_decode_layered(llr, rc, rs, Z, Hfull);
                
                nerr = nerr + sum(info ~= decoded_cw(1:K));
                nbit = nbit + K;
            end
            Errs(w) = nerr;
            Bits(w) = nbit;
        end
        
        dt = toc(t0);
        te = sum(Errs);
        tb = sum(Bits);
        ber = te / tb;
        BER(si) = ber;
        
        fprintf('%3.0f | %6d | %1.2e | %.1fs\n', snr_db, te, ber, dt);
        
        if ber < 1e-6 && si > 4
            BER(si+1:end) = NaN;
            break;
        end
    end
end

