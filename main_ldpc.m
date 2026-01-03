function main_ldpc
    clear; clc; close all;
    %% 1. CẤU HÌNH & KHỞI TẠO HỆ THỐNG
    % Thiết lập ma trận Hb, Z, và tạo các cấu trúc giải mã
    [sys_config, dec_struct] = setup_ldpc_system();
    
    % Kiểm tra hướng dịch chuyển (Encoder Orientation)
    use_pos_shift = check_encoder_orientation(sys_config);

       %% 2. CHUẨN BỊ DỮ LIỆU
    filename = 'Imagine Dragons - Demons.mp4';
    
    % Cập nhật dòng này: nhận thêm biến original_len (nếu cần dùng sau này)
    [bits_pad, n_blocks, original_len] = prepare_input_data(filename, sys_config.K);

    %% 3. CHẠY MÔ PHỎNG (SIMULATION CORE)
    % Quét SNR và tính BER (Sử dụng Parallel Computing)
    SNR_range = 0:1:12;
    BER_results = run_simulation(bits_pad, SNR_range, sys_config, dec_struct, use_pos_shift, n_blocks);

    %% 4. HIỂN THỊ KẾT QUẢ
    plot_results(SNR_range, BER_results);
end