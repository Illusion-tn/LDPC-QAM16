%% 3. HÀM CHUẨN BỊ DỮ LIỆU ĐẦU VÀO (Updated)
function [bits_pad, nblk, original_length] = prepare_input_data(filename, K)
    fprintf('--- Reading Input File: %s ---\n', filename);
    
    if exist(filename, 'file')
        % --- [CODE CỦA BẠN] Đọc toàn bộ file ---
        fid = fopen(filename, 'rb');
        data = fread(fid, '*uint8');
        fclose(fid);
        
        % Chuyển đổi sang bit (Theo logic của bạn)
        % de2bi chuyển byte thành hàng ngang bit, transpose (') thành cột, (:) duỗi thẳng
        data_bits_original = de2bi(data, 8, 'left-msb')';
        data_bits_original = double(data_bits_original(:));
        
        original_length = length(data_bits_original);
        
        fprintf('File loaded successfully.\n');
        fprintf('File Size: %.2f MB\n', length(data)/1024/1024);
        fprintf('Total Bits: %d\n', original_length);
    else
        % Fallback: Nếu không tìm thấy file thì mới dùng random
        warning('File "%s" not found! Generating random dummy data.', filename);
        data = randi([0 255], 5000000, 1, 'uint8'); 
        data_bits_original = de2bi(data, 8, 'left-msb')';
        data_bits_original = double(data_bits_original(:));
        original_length = length(data_bits_original);
    end
    
    % Tính toán Padding (để chia hết cho K=384)
    nblk = ceil(original_length / K);
    total_len_needed = nblk * K;
    padding_len = total_len_needed - original_length;
    
    % Thêm bit 0 vào cuối
    bits_pad = [data_bits_original; zeros(padding_len, 1)];
    
    fprintf('Padding added: %d bits\n', padding_len);
    fprintf('Total Blocks to Simulate: %d\n', nblk);
end