%Name: Quoc Dat Nguyen
%ID: 1002249859
%Final Project - Butterworth Filtered Audio

%--------------------Read Audio-------------------
% Read audio file and get sampling frequency
[y, Fs] = audioread("noisyaudio-1.wav");
N_samples = length(y); % Number of samples

%--------------------DFT of Original Audio-------------------
Y = fft(y);
Yshift = fftshift(Y); % Shift zero frequency to center
f = linspace(-Fs/2, Fs/2, N_samples); % Frequency axis in Hz

Mag = abs(Yshift)/N_samples; % Magnitude spectrum
%-------------------- Plot Original Magnitude Spectrum-------------------

figure(1);
plot(f, Mag);
xlabel("Frequency (Hz)");
ylabel("Magnitude");
title("Magnitude Spectrum DFT of Noisy Audio");
grid on;

%-------------------- Determine Filter Specs-------------------
fp = 1800;
fs = 2500;

Wp = 2*pi*(fp/Fs);
Ws = 2*pi*(fs/Fs);

% Speech band = 0.1 to 2 kHz
idx_speech = find(f >= 0 & f <= 2000);

% Noise band = 2.5 to 5.5 kHz
idx_noise = find(f >= 2500 & f <= 5500);

% Compute average magnitudes (linear scale)
M_speech = mean(Mag(idx_speech));
M_noise  = mean(Mag(idx_noise));

% Choose how quiet you want the noise after filtering (dB below speech)
target_dB_below_speech = -40;  % You can change this

% Convert target to linear magnitude
M_target = M_speech * 10^(target_dB_below_speech/20);

% Compute required stopband attenuation Rs
Rs = 20 * log10(M_noise / M_target);
Rp = 1;

% Determine your 𝛿𝑝 and 𝛿𝑠 values.
delta_p = 1 - 10^(-Rp/20);
delta_s = 10^(-Rs/20);

kp = (1/(1 - delta_p)^2) - 1;
ks = (1/delta_s^2) - 1;

T = 1/Fs;

omega_p = Wp / T;
omega_s = Ws / T;

% Compute order of frequency 
N = ceil(log10(ks/kp)/(2*(log10(omega_s/omega_p))));

% Use analog cutoff in rad/sec
omega_c = omega_p/(kp^(1/(2*N)));

[ba, aa] = butter(N, omega_c, 's');  % analog filter
% Frequency axis for analog filter (rad/sec)
w = linspace(0, Fs*2*pi, 2048);   % 0 to Fs Hz (converted to rad/sec)

% Analog frequency response
Hanalog = freqs(ba, aa, w);

figure(2);
plot(w/(2*pi), 20*log10(abs(Hanalog)));
xlabel('Frequency (Hz)');
ylabel('Gain (dB)');
title('Analog Frequency Response (freqs)');
grid on;

[b, a] = impinvar(ba, aa, Fs);
audio_filtered = filter(b, a, y);  % Apply filter to original audio (need digital values)

N_filtered = length(audio_filtered);
Yf = fft(audio_filtered);
Yf_shift = fftshift(Yf);
f_filtered = linspace(-Fs/2, Fs/2, N_filtered);
Mag_filtered = abs(Yf_shift)/N_filtered;

% Plot filtered audio DFT
figure(3);
plot(f_filtered, Mag_filtered);
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Magnitude Spectrum DFT of Filtered Audio');
grid on;

sound(audio_filtered, Fs); % Play filtered audio
audiowrite('filteredaudio.wav', audio_filtered, Fs);