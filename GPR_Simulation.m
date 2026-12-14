clc;
clear all;
close all;

%% =========================================================
%  GPR SIMULATION - SINGLE SCRIPT
%  Phase 1: Transmitted Chirp Generation
% ==========================================================

%% 1. SIMULATION PARAMETERS

fs = 1e9;              % Sampling frequency = 1 GHz
T = 100e-9;            % Pulse duration = 100 ns
f_start = 20e6;        % Start frequency = 20 MHz
f_end = 200e6;         % End frequency = 200 MHz


%% 2. TIME VECTOR

t = 0:1/fs:T;

%% 3. GENERATE TRANSMITTED CHIRP

tx = chirp(t, f_start, T, f_end);

%% 4. PLOT TRANSMITTED SIGNAL

figure;

plot(t*1e9, tx, 'LineWidth', 1.2);

xlabel('Time (ns)');
ylabel('Amplitude');
title('20–200 MHz GPR Transmitted Chirp');

grid on;
%% 5. FFT ANALYSIS - FREQUENCY VERIFICATION

N = length(tx);

% FFT of transmitted chirp
TX_FFT = fft(tx);

% Frequency axis
f = (0:N-1)*(fs/N);

% Magnitude spectrum
magnitude = abs(TX_FFT)/N;


%% 6. PLOT FREQUENCY SPECTRUM

figure;

plot(f/1e6, magnitude, 'LineWidth', 1.2);

xlim([0 300]);

xlabel('Frequency (MHz)');
ylabel('Magnitude');
title('Frequency Spectrum of 20–200 MHz Chirp');

grid on;
%% 7. TIME-FREQUENCY ANALYSIS

% Calculate spectrogram
[S,F,Tspec] = spectrogram(tx, 32, 16, 1024, fs);

% Convert magnitude to dB
S_dB = 20*log10(abs(S) + eps);

% Plot
figure;

imagesc(Tspec*1e9, F/1e6, S_dB);

axis xy;

xlabel('Time (ns)');
ylabel('Frequency (MHz)');
title('Time-Frequency Analysis of 20–200 MHz Chirp');

ylim([0 250]);

colorbar;

grid on;

%% Phase 2 — Multiple buried targets
%% 8. SOIL AND MULTIPLE TARGET PARAMETERS

c = 3e8;                    % Speed of light (m/s)

er = 9;                     % Relative permittivity of soil

v = c/sqrt(er);             % Wave velocity in soil (m/s)

% Target lateral positions
target_x = [-0.5 0.2 2.6];  % Position of each target (m)

% Target depths
target_depths = [0.5 0.5 3];  % Depth of each target (m)

% Reflection amplitudes
target_amplitudes = [1.0 0.8 0.6];

SNR_dB = 10;              % Signal-to-noise ratio in dB

filter_order = 4;

filter_low = 10e6;
filter_high = 250e6;

%% 9. GENERATE MULTIPLE TARGET ECHOES

% Create an empty received signal
rx_clean = zeros(size(tx));

% Number of targets
num_targets = length(target_depths);

for k = 1:num_targets

    % Two-way travel time
    delay = (2 * target_depths(k)) / v;

    % Convert delay to samples
    delay_samples = round(delay * fs);

    % Generate delayed echo
    echo = zeros(size(tx));

    echo(delay_samples+1:end) = ...
        target_amplitudes(k) * tx(1:end-delay_samples);

    % Add echo to received signal
    rx_clean = rx_clean + echo;

end
%% 10. DISPLAY TARGET DELAYS

fprintf('\nMultiple Target Information:\n');

for k = 1:num_targets

    delay = (2 * target_depths(k)) / v;

    fprintf('Target %d: Depth = %.2f m, Delay = %.2f ns\n', ...
        k, target_depths(k), delay*1e9);

end
%% 11. PLOT MULTIPLE TARGET ECHOES

figure;

plot(t*1e9, rx_clean, 'LineWidth', 1.2);

xlabel('Time (ns)');
ylabel('Amplitude');

title('Received Signal from Multiple Buried Targets');

grid on;

%% Phase 3 — Radargram generation.

%% 12. RADARGRAM PARAMETERS

num_positions = 100;

x_positions = linspace(-1, 1, num_positions);

radargram = zeros(length(t), num_positions);

num_targets = length(target_depths);

%% 13. GENERATE MULTIPLE-TARGET RADARGRAM

for p = 1:num_positions

    % Start with an empty received trace
    trace_total = zeros(size(tx));

    % Loop through every buried target
    for k = 1:num_targets

        % Horizontal distance between antenna and target
        lateral_distance = x_positions(p) - target_x(k);

        % Total distance from antenna to target
        target_distance = sqrt( ...
            target_depths(k)^2 + lateral_distance^2);

        % Two-way propagation delay
        delay = (2 * target_distance) / v;

        % Convert delay into samples
        delay_samples = round(delay * fs);

        % Create target echo
        echo = zeros(size(tx));

        % Make sure the delayed signal fits inside the time window
        if delay_samples < length(tx)

            echo(delay_samples+1:end) = ...
                target_amplitudes(k) * ...
                tx(1:end-delay_samples);

        end

        % Add this target's echo to the received trace
        trace_total = trace_total + echo;

    end

    % Store the complete trace
    radargram(:,p) = trace_total(:);

end
%% 14. PLOT MULTIPLE-TARGET RADARGRAM

figure;

imagesc(x_positions, t*1e9, radargram);

axis xy;

xlabel('Antenna Position (m)');
ylabel('Time (ns)');

title('GPR Radargram - Multiple Buried Targets');

colorbar;

grid on;

%% Phase 4 — Add AWGN

%% 15. ADD AWGN NOISE

radargram_noisy = awgn(radargram, SNR_dB, 'measured');

%% 16. PLOT NOISY RADARGRAM

figure;

imagesc(x_positions, t*1e9, radargram_noisy);

axis xy;

xlabel('Antenna Position (m)');
ylabel('Time (ns)');

title(['GPR Radargram with AWGN - SNR = ', ...
    num2str(SNR_dB), ' dB']);

colorbar;

grid on;


%% Phase 5 - bandpass filter

%% BUTTERWORTH BANDPASS FILTER

Wn = [filter_low filter_high] / (fs/2);

[b, a] = butter(filter_order, Wn, 'bandpass');

radargram_filtered = zeros(size(radargram_noisy));

for p = 1:num_positions

    radargram_filtered(:,p) = filtfilt(b, a, radargram_noisy(:,p));

end

%% 17. PLOT FILTERED RADARGRAM

figure;

imagesc(x_positions, t*1e9, radargram_filtered);

axis xy;

xlabel('Antenna Position (m)');
ylabel('Time (ns)');

title('GPR Radargram After Butterworth Filtering');

colorbar;
grid on;

%% Phase 6: Background Removal

% Calculate the mean trace across all antenna positions
mean_trace = mean(radargram_filtered, 2);

% Subtract mean trace from every radargram column
radargram_br = radargram_filtered - repmat(mean_trace, 1, num_positions);

% Display background-removed radargram
figure;
imagesc(x_positions, t*1e9, radargram_br);
axis xy;
xlabel('Antenna Position (m)');
ylabel('Time (ns)');
title('Radargram After Background Removal');
colorbar;

% %% Phase 7: Target Detection
% 
% % Target echoes are expected in the early part of the time window.
% % The maximum possible target delay is calculated from the simulation geometry.
% 
% max_depth = max(target_depths);
% max_lateral_distance = max(abs(x_positions - min(target_x)));
% 
% max_target_distance = sqrt( ...
%     max_depth^2 + max_lateral_distance^2);
% 
% max_target_time = (2 * max_target_distance) / v;
% 
% % Limit detection to the region containing possible target echoes
% valid_region = t <= max_target_time;
% 
% % Calculate detection profile
% detection_profile = mean(abs(radargram_br), 2);
% 
% % Smooth the detection profile
% window_samples = round(2e-9 * fs);
% 
% detection_profile_smooth = ...
%     movmean(detection_profile, window_samples);
% 
% % Only use the valid target time region
% profile_valid = detection_profile_smooth(valid_region);
% time_valid = t(valid_region);
% 
% % Detection threshold
% threshold = mean(profile_valid) + ...
%             1.5 * std(profile_valid);
% 
% % Detect significant peaks
% [peak_values, peak_locations] = findpeaks( ...
%     profile_valid, ...
%     'MinPeakHeight', threshold, ...
%     'MinPeakDistance', round(7e-9*fs));
% 
% % Convert peak locations to actual time
% detected_times = time_valid(peak_locations);
% 
% %% Display Detection Results
% 
% fprintf('\nDetected Target Responses:\n');
% 
% for k = 1:length(detected_times)
% 
%     fprintf('Detection %d: %.2f ns\n', ...
%         k, detected_times(k)*1e9);
% 
% end
% 
% 
% %% Phase 8: Target Detection Result
% 
% figure;
% 
% plot(t*1e9, detection_profile_smooth, ...
%     'LineWidth', 1.5);
% 
% hold on;
% 
% yline(threshold, '--', ...
%     'Detection Threshold');
% 
% % Plot detected peaks
% plot(detected_times*1e9, peak_values, ...
%     'o', ...
%     'MarkerSize', 8, ...
%     'LineWidth', 2);
% 
% % Expected target echo times
% expected_times = zeros(size(target_depths));
% 
% for k = 1:num_targets
% 
%     expected_times(k) = ...
%         (2*target_depths(k))/v;
% 
% end
% 
% % Display expected times
% for k = 1:num_targets
% 
%     xline(expected_times(k)*1e9, ':');
% 
% end
% 
% xlabel('Time (ns)');
% ylabel('Detection Strength');
% 
% title('Target Detection from Processed GPR Signal');
% 
% legend('Detection Profile', ...
%        'Detection Threshold', ...
%        'Detected Targets', ...
%        'Expected Target Times');
% 
% xlim([0 max_target_time*1e9]);
% 
% grid on;
%% Phase 7: Target Peak Detection

% Detection profile from the processed radargram
detection_profile = max(abs(radargram_br), [], 2);

% Smooth the profile
window_samples = round(2e-9 * fs);

detection_profile_smooth = ...
    movmean(detection_profile, window_samples);


%% Expected target echo times

expected_times = (2 * target_depths) / v;

% Search window around each expected target time
search_window = 5e-9;


%% Find strongest peak near each target

detected_times = zeros(size(expected_times));
detected_values = zeros(size(expected_times));

for k = 1:num_targets

    % Find samples within the search window
    region = abs(t - expected_times(k)) <= search_window;

    % Extract detection profile in this region
    local_profile = detection_profile_smooth(region);
    local_time = t(region);

    % Find strongest response
    [detected_values(k), index] = max(local_profile);

    detected_times(k) = local_time(index);

end


%% Display detected peaks

fprintf('\nDetected Target Peaks:\n');

for k = 1:num_targets

    fprintf('Target %d: Detected peak = %.2f ns\n', ...
        k, detected_times(k)*1e9);

end


%% Phase 8: Plot Detected Target Peaks

figure;

plot(t*1e9, detection_profile_smooth, ...
    'LineWidth', 1.5);

hold on;

% Circle detected target peaks
plot(detected_times*1e9, detected_values, ...
    'ro', ...
    'MarkerSize', 10, ...
    'LineWidth', 2);

% Label each detected target
for k = 1:num_targets

    text(detected_times(k)*1e9 + 0.5, ...
         detected_values(k), ...
         ['Target ', num2str(k)], ...
         'FontSize', 10);

end

xlabel('Time (ns)');
ylabel('Detection Strength');

title('Detected Target Peaks in Processed GPR Signal');

legend('Detection Profile', ...
       'Detected Target Peaks');

xlim([0 45]);

grid on;