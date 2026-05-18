% Define OFDM parameters 
N = 32;             % Number of subcarriers 
N_cp = 8;           % Length of cyclic prefix 
N_symbols = 3;      % Number of OFDM symbols 
M = 16;             % Modulation order (16-QAM) 
snr = 10;           % Signal-to-Noise Ratio (dB) 
SNR_range = 0:2:20; % Range of SNR values (dB) 
% Generate random data symbols 
data = randi([0 M-1], N_symbols, N);   % Random data symbols 
% Modulate using 16-QAM 
QAM_table = [-3-3i, -3-1i, -3+3i, -3+1i, ... 
             -1-3i, -1-1i, -1+3i, -1+1i, ... 
              3-3i,  3-1i,  3+3i,  3+1i, ... 
              1-3i,  1-1i,  1+3i,  1+1i];   % 16-QAM constellation points 
modulated_symbols = QAM_table(data + 1);    % Modulate using 16-QAM 
% OFDM Modulation 
% Serial to Parallel conversion 
parallel_data = reshape(modulated_symbols, N, []);  
% Perform IFFT on each parallel data stream 
time_domain_symbols = ifft(parallel_data, N); 
% Add Cyclic Prefix 
time_domain_cp = [time_domain_symbols(end-N_cp+1:end, :); time_domain_symbols];  
% Simulate AWGN channel (manually) 
noise_power = 10^(-snr/10);   % Calculate noise power based on SNR 
noise = sqrt(noise_power) * (randn(size(time_domain_cp)) + 1i * randn(size(time_domain_cp)));   % Generate complex Gaussian noise 
received_signal = time_domain_cp + noise;   % Add noise to the transmitted signal 
% Plot the time-domain waveform of the OFDM signal 
figure; 
plot(real(received_signal(:)));   % Plot real part of the received signal 
hold on; 
plot(imag(received_signal(:)));   % Plot imaginary part of the received signal 
title('Time-Domain Waveform of OFDM Signal'); 
xlabel('Time Index'); 
ylabel('Amplitude'); 
legend('Real Part', 'Imaginary Part'); 
grid on; 
% OFDM Demodulation 
% Parallel to Serial conversion 
received_symbols_serial = received_signal(:);   % Convert received signal to a column vector 
% Perform FFT 
parallel_data_received = fft(reshape(received_symbols_serial, N + N_cp, [])); 
% Remove Cyclic Prefix 
time_domain_symbols_received = parallel_data_received(N_cp + 1:end, :); 
% Perform FFT 
parallel_data_received = fft(time_domain_symbols_received, N); 
% Parallel to Serial conversion 
received_symbols = reshape(parallel_data_received, [], 1); 
% Plot the received constellation points 
figure; 
plot(received_symbols, 'bo'); 
title('Received Constellation Points'); 
xlabel('In-Phase'); 
ylabel('Quadrature'); 
grid on; 
% Demodulate symbols from 16-QAM constellation points (hard decision) 
demodulated_data = zeros(N_symbols, N);   % Preallocate demodulated data matrix 
for i = 1:N_symbols 
    for j = 1:N 
        % Find the closest constellation point 
        [~, idx] = min(abs(received_symbols((i-1)*N + j) - QAM_table)); 
        demodulated_data(i, j) = idx - 1;   % Adjust index to start from 0 
    end 
end 
% Flatten data matrices into column vectors 
data_flattened = data(:); 
demodulated_data_flattened = demodulated_data(:); 
% Calculate number of bit errors 
num_errors = sum(data_flattened ~= demodulated_data_flattened); 
% Calculate Bit Error Rate (BER) 
ber = num_errors / numel(data_flattened); 
% Display results 
fprintf('OFDM System Simulation Results:\n'); 
fprintf('----------------------------\n'); 
fprintf('Number of subcarriers (N): %d\n', N); 
fprintf('Cyclic Prefix length (N_cp): %d\n', N_cp); 
fprintf('Modulation Order (M): %d (16-QAM)\n', M); 
fprintf('SNR (dB): %d\n', snr); 
fprintf('Number of OFDM symbols: %d\n', N_symbols); 
fprintf('----------------------------\n'); 
fprintf('Bit Error Rate (BER): %.8f\n', ber); 
% BER vs. SNR simulation 
BER = zeros(length(SNR_range), 1);   % Initialize BER array 
for snr_idx = 1:length(SNR_range) 
    snr = SNR_range(snr_idx);  
    % Simulate AWGN channel 
    noise_power = 10^(-snr/10);   % Calculate noise power based on SNR 
    noise = sqrt(noise_power) * (randn(size(time_domain_cp)) + 1i * randn(size(time_domain_cp)));   % Generate complex Gaussian noise 
    received_signal = time_domain_cp + noise;   % Add noise to the transmitted signal 
    % OFDM Demodulation 
    % Remove Cyclic Prefix 
    received_signal_no_cp = received_signal(N_cp + 1:end, :); 
    % Perform FFT 
    received_symbols = fft(received_signal_no_cp, N); 
    % Extract data from the used subcarriers 
    received_data = received_symbols(1:N, :); 
    % Demodulate symbols from 16-QAM constellation points (hard decision) 
    demodulated_data = zeros(N_symbols, N);   % Preallocate demodulated data matrix 
    for i = 1:N_symbols 
        for j = 1:N 
            % Find the closest constellation point 
            [~, idx] = min(abs(received_data(j, i) - QAM_table)); 
            demodulated_data(i, j) = idx - 1;   % Adjust index to start from 0 
        end 
    end 
% Flatten data matrices into column vectors 
data_flattened = data(:); 
demodulated_data_flattened = demodulated_data(:); 
% Calculate number of bit errors 
num_errors = sum(data_flattened ~= demodulated_data_flattened); 
% Calculate Bit Error Rate (BER) 
BER(snr_idx) = num_errors / numel(data_flattened); 
end 
% Plot BER vs SNR 
figure; 
semilogy(SNR_range, BER, 'b-o', 'LineWidth', 2); 
title('BER vs SNR for 16-QAM OFDM System'); 
xlabel('SNR (dB)'); 
ylabel('Bit Error Rate (BER)'); 
grid on