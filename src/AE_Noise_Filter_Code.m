% EECS 50 - Acoustic Emission (AE) Noise Filtering Analysis
% Author: Ben Hoang / Joey Barragan / Zachary Liu
% Description: Script to simulate 60 Hz mechanical factory noise combined
% with a 15 kHz defect signal, design an FIR Highpass Filter, and analyze performance.

%% 1. System Parameters & Time Vector
% I set the sampling rate to 100 kHz (Fs = 100,000 Hz) to satisfy the 
% Nyquist-Shannon theorem for our 15 kHz high-frequency defect signal.
Fs = 100000;                % Sampling frequency (Hz)
dt = 1 / Fs;                % Sampling interval (seconds)
t = 0 : dt : 0.05 - dt;     % 0.05-second simulation window (matches Simulink)

%% 2. Signal Generation (Simulating Real-World Sensor Input)
% Here I generate the low-frequency 60 Hz factory noise (amplitude = 0.5 V).
f_noise = 60;
s_noise = 0.5 * sin(2 * pi * f_noise * t);

% Next, I generate the 15 kHz acoustic emission crack signal (amplitude = 1.0 V).
f_defect = 15000;
s_defect = 1.0 * sin(2 * pi * f_defect * t);

% The physical sensor reads both waves added together.
s_raw = s_noise + s_defect;

%% 3. FIR Highpass Filter Design
% I designed a minimum-order FIR highpass filter that blocks frequencies 
% below 1 kHz (eliminating the 60 Hz hum) and passes frequencies above 10 kHz.
hpFilter = designfilt('highpassfir', ...
    'StopbandFrequency', 1000, ...
    'PassbandFrequency', 10000, ...
    'StopbandAttenuation', 80, ...
    'PassbandRipple', 0.1, ...
    'SampleRate', Fs);

%% 4. Apply Filter to Corrupted Signal
% I apply the FIR filter with filter(), which is causal: the output lags the
% input by N/2 samples (the filter's group delay), which causes the short
% start-up transient near t = 0. 
s_filtered = filter(hpFilter, s_raw);

%% 5. Plot 1: Filter Magnitude Response (Bode Plot)
% This opens the exact Magnitude Response plot matching FVTool.
fvtool(hpFilter, 'Fs', Fs);

%% 6. Plot 2: Before & After Time Domain Signals
% I plot the noisy signal vs. the cleaned signal to show filter performance.
figure('Name', 'AE Noise Filter Time Domain Analysis', 'NumberTitle', 'off');

% Top Plot: Raw Corrupted Signal
subplot(2, 1, 1);
plot(t * 1000, s_raw, 'r');
title('Raw Sensor Output (60 Hz Factory Noise + 15 kHz Defect)');
xlabel('Time (ms)');
ylabel('Voltage (V)');
grid on;

% Bottom Plot: Filtered Signal
subplot(2, 1, 2);
plot(t * 1000, s_filtered, 'b');
title('Filtered Signal (60 Hz Hum Removed, 15 kHz Defect Preserved)');
xlabel('Time (ms)');
ylabel('Voltage (V)');
grid on;