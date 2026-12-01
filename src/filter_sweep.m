Fs = 100e3;
Astop = [40 60 80];          % stopband attenuation (dB)
Fpass = [5e3 10e3 14e3];     % passband edge (Hz); stopband edge stays 1 kHz
fprintf('Fpass(kHz) Astop(dB) Order Delay(ms) |H(60Hz)|(dB) |H(15kHz)|(dB)\n');
for fp = Fpass
    for A = Astop
        d = designfilt('highpassfir', 'StopbandFrequency', 1000, ...
            'PassbandFrequency', fp, 'StopbandAttenuation', A, ...
            'PassbandRipple', 0.1, 'SampleRate', Fs);
        N = filtord(d);
        H = freqz(d, [60 15000], Fs);
        fprintf('%9.0f %9d %5d %9.3f %13.1f %14.3f\n', fp/1e3, A, N, ...
            N/2/Fs*1e3, 20*log10(abs(H(1))), 20*log10(abs(H(2))));
    end
end