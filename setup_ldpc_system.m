function [cfg, dec] = setup_ldpc_system()
    disp('--- Setting up QC-LDPC System ---');
    cfg.Z = 48;
    cfg.K = 384;
    cfg.N = 576;
    cfg.Rate = cfg.K / cfg.N;

    % Ma trận cơ sở Hb
    Hb_sys = -1 * ones(4, 8);
    Hb_sys(1,:) = [ 0, 1, 2, -1, 37, 32, -1, 29];
    Hb_sys(2,:) = [41, -1, 0, 3, 6, -1, 9, 12];
    Hb_sys(3,:) = [-1, 2, 1, 13, -1, 8, 46, -1];
    Hb_sys(4,:) = [ 3, 0, -1, 1, 2, 4, 6, 41];

    Hb_par = -1 * ones(4, 4);
    Hb_par(1,1)=0; Hb_par(2,2)=0; Hb_par(3,3)=0; Hb_par(4,4)=0;
    Hb_par(2,1)=23; Hb_par(3,1)=2; Hb_par(3,2)=12;
    Hb_par(4,1)=18; Hb_par(4,2)=2; Hb_par(4,3)=30;

    cfg.Hb = [Hb_sys, Hb_par];
    
    % Tạo ma trận thưa (Sparse Matrices)
    cfg.Hsys = make_sparse_H(Hb_sys, cfg.Z);
    cfg.Hfull = make_sparse_H(cfg.Hb, cfg.Z);

    % Pre-compute cấu trúc cho bộ giải mã (để chạy nhanh hơn)
    [nr, ~] = size(cfg.Hb);
    dec.row_cidx = cell(nr,1);
    dec.row_shift = cell(nr,1);
    for r = 1:nr
        cidx = find(cfg.Hb(r,:) >= 0);
        dec.row_cidx{r} = cidx;
        dec.row_shift{r} = cfg.Hb(r, cidx);
    end
    
    fprintf('Configured: N=%d, K=%d, Rate=%.2f\n', cfg.N, cfg.K, cfg.Rate);
end