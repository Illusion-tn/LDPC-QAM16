function plot_results(SNR, BER)
    figure('Name', 'QC-LDPC Performance', 'Color', 'w');
    semilogy(SNR, BER, 'ro-', 'LineWidth', 2, 'MarkerFaceColor', 'r');
    grid on;
    xlabel('Eb/N0 (dB)'); ylabel('Bit Error Rate (BER)');
    title('QC-LDPC + 16-QAM (Gray) Performance');
    legend('Layered Min-Sum');
    axis([0 16 1e-6 1]);
    disp('Plot generated.');
end