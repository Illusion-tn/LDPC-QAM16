function use_pos = check_encoder_orientation(cfg)
    % Thử mã hóa ngẫu nhiên để xem công thức shift dương hay âm là đúng
    ts = randi([0 1], cfg.K, 1);
    
    % Thử Positive Shift
    cw_pos = perform_encode(ts, cfg.Hsys, cfg.Z, true);
    syn_pos = nnz(mod(cfg.Hfull * cw_pos, 2));
    
    if syn_pos == 0
        use_pos = true;
        disp('Encoder Check: Positive Shifts [OK]');
    else
        % Nếu sai, thử Negative Shift (phòng trường hợp logic ma trận khác)
        cw_neg = perform_encode(ts, cfg.Hsys, cfg.Z, false);
        syn_neg = nnz(mod(cfg.Hfull * cw_neg, 2));
        if syn_neg == 0
            use_pos = false;
            disp('Encoder Check: Negative Shifts [OK]');
        else
            error('Encoder Logic Check Failed!');
        end
    end
end