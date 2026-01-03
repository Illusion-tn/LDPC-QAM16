function codeword = perform_encode(info, Hsys, Z, use_pos)
    A = mod(Hsys * info, 2);
    p1 = A(1:Z);
    
    if use_pos
        % Positive Shifts
        p2 = mod(A(Z+1:2*Z) + circshift(p1,23), 2);
        p3 = mod(A(2*Z+1:3*Z) + circshift(p1,2) + circshift(p2,12), 2);
        p4 = mod(A(3*Z+1:end) + circshift(p1,18) + circshift(p2,2) + circshift(p3,30), 2);
    else
        % Negative Shifts (Fallback)
        p2 = mod(A(Z+1:2*Z) + circshift(p1,-23), 2);
        p3 = mod(A(2*Z+1:3*Z) + circshift(p1,-2) + circshift(p2,-12), 2);
        p4 = mod(A(3*Z+1:end) + circshift(p1,-18) + circshift(p2,-2) + circshift(p3,-30), 2);
    end
    
    codeword = [info; p1; p2; p3; p4];
end