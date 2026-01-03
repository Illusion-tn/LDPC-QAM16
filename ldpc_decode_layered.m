function d = ldpc_decode_layered(llr, row_cidx, row_shift, Z, Hfull)
    % Cấu hình giải mã
    maxiter = 15;
    alpha = 0.75;
    CHECK_INTERVAL = 5;

    nr = length(row_cidx);
    L = llr(:);
    R = zeros(nr, size(Hfull, 2)); % Ma trận R "dense" để truy cập nhanh
    
    for it = 1:maxiter
        for r = 1:nr
            % Lấy thông tin của Layer r
            cidx = row_cidx{r};
            shft = row_shift{r};
            nd = length(cidx);
            
            % Chuẩn bị bộ nhớ đệm
            Qs = zeros(Z, nd);
            rngs = cell(nd, 1);
            
            % 1. Căn chỉnh Q (Align)
            for k = 1:nd
                c = cidx(k);
                rng = (c-1)*Z+1 : c*Z;
                rngs{k} = rng;
                
                q = L(rng) - R(r, rng).'; 
                Qs(:,k) = circshift(q, -shft(k)); 
            end
            
            % 2. Tính toán Min-Sum
            aQ = abs(Qs);
            sQ = sign(Qs); sQ(sQ==0) = 1;
            
            [m1, im] = min(aQ, [], 2);
            
            % Trick tìm min2 nhanh
            aQ_temp = aQ;
            for i = 1:Z, aQ_temp(i, im(i)) = inf; end
            m2 = min(aQ_temp, [], 2);
            
            ps = prod(sQ, 2);
            
            % 3. Cập nhật R và L
            for k = 1:nd
                mk = (im == k);
                mg = m1.*(~mk) + m2.*mk;
                
                Rn = alpha * ps .* sQ(:,k) .* mg;
                Rn = circshift(Rn, shft(k)); % Shift ngược lại
                
                rng = rngs{k};
                Ro = R(r, rng).';
                
                L(rng) = L(rng) - Ro + Rn;
                R(r, rng) = Rn.';
            end
        end
        
        % 4. Kiểm tra Syndrome (Dừng sớm)
        if mod(it, CHECK_INTERVAL) == 0 || it == maxiter
            hd = double(L < 0);
            if nnz(mod(Hfull * hd, 2)) == 0
                d = hd;
                return;
            end
        end
    end
    d = double(L < 0);
end