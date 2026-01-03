function H = make_sparse_H(Hb, Z)
    [nr, nc] = size(Hb);
    H = sparse(nr*Z, nc*Z);
    I = speye(Z);
    for r = 1:nr
        for c = 1:nc
            if Hb(r,c) >= 0
                H((r-1)*Z+1:r*Z, (c-1)*Z+1:c*Z) = circshift(I, [0, Hb(r,c)]);
            end
        end
    end
end