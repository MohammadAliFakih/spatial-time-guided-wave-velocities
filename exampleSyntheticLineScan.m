% exampleSyntheticLineScan.m
% Generates a synthetic guided-wave line scan with KNOWN group and phase
% velocities, saves it in the format the codes expect, and prints the inputs
% to use and the results to expect. Use it to learn the codes and to check
% that they work on your MATLAB installation before using your own data.
%
% Two modes are generated from a 5-cycle Hann-windowed toneburst:
%   mode 1 ("A0-like"): dispersive, Cp ~= Cg
%   mode 2 ("S0-like"): non-dispersive, Cp = Cg
% Each mode uses a first-order (linear) dispersion relation around fc, so its
% phase velocity at fc is exactly Cp and its envelope travels at exactly Cg.
% A 1/sqrt(r) amplitude decay mimics geometric spreading.
%
% It also saves the exact dispersion curves of the two synthetic modes in the
% Dispersion Calculator layout (synthetic_dispersionCurves.mat), so the f-k
% script can overlay them.
%
% Checked on 01/12/2026 with the defaults below:
%   A0 Cg = 1050.0 m/s (true 1050), S0 Cg = 1887.6 m/s (true 1897),
%   A0 Cp = 694.1 m/s (true 690), f-k: A0 k at 50 kHz = 0.457 rad/mm (true 0.455).
%
% Requires: prepareLineScan.m (same folder).

clear
close all
clc

%% inputs to change
fc_kHz       = 50;            % centre frequency [kHz]
nCycles      = 5;             % number of cycles in the Hann-windowed toneburst
Fs_MHz       = 1.28;          % sampling rate [MHz]
Nt           = 1024;          % number of time samples (even)
pos_mm       = linspace(-116,116,125); % sensor positions [mm] (odd number of points)
actuator_mm  = -102.5;        % actuator position on the same axis [mm]
name         = 'synthetic';   % used in the saved file names
th_mm        = 4;             % nominal plate thickness [mm], only used to write the dispersion-curve file

modes(1).name = 'A0'; modes(1).cp = 690;  modes(1).cg = 1050; modes(1).amp = 1.0; % [m/s]
modes(2).name = 'S0'; modes(2).cp = 1897; modes(2).cg = 1897; modes(2).amp = 0.3; % [m/s]

%% excitation
fc   = fc_kHz*1e3;
Fs   = Fs_MHz*1e6;
Nfft = 8*2^nextpow2(Nt);                 % long FFT to avoid wrap-around
tb   = (0:Nfft-1)/Fs;
Tb   = nCycles/fc;
burst = (tb <= Tb).*sin(2*pi*fc*tb).*(0.5 - 0.5*cos(2*pi*tb/Tb));
B    = fft(burst);
f    = (0:Nfft-1)*Fs/Nfft;  f(f > Fs/2) = f(f > Fs/2) - Fs;  % two-sided frequency axis
w    = 2*pi*f;  w0 = 2*pi*fc;

%% propagation: u(x,t) = sum over modes of IFFT[ B(w) exp(-i k(w) r) ] / sqrt(r)
tm   = (0:Nt-1)/Fs;                      % [s]
data = zeros(numel(pos_mm),Nt);
for i = 1:numel(pos_mm)
    r = abs(pos_mm(i) - actuator_mm)*1e-3;   % [m]
    U = zeros(1,Nfft);
    for m = 1:numel(modes)
        k = sign(w).*(w0/modes(m).cp + (abs(w) - w0)/modes(m).cg); % linear dispersion around fc
        U = U + modes(m).amp*exp(-1i*k*r);
    end
    u = real(ifft(B.*U))/sqrt(r*1e3 + 10);
    data(i,:) = u(1:Nt);
end

%% save in the format of the codes
fileName = prepareLineScan(pos_mm, tm, data, fc_kHz, name, actuator_mm);

%% exact dispersion curves of the synthetic modes, in the Dispersion Calculator layout
% 7 columns per mode: f*d [MHz*mm], Cp [m/ms], Cg [m/ms], (unused), (unused), (unused), k [rad/mm]
fd = linspace(0.2, 2, 200).'*fc*1e-6*th_mm;          % from 0.2 fc to 2 fc
wd = 2*pi*fd/th_mm*1e6;                              % angular frequency [rad/s]
curve = @(m) [fd, 1e-3*wd./(w0/modes(m).cp + (wd - w0)/modes(m).cg), modes(m).cg*1e-3*ones(size(fd)), ...
              NaN(numel(fd),3), 1e-3*(w0/modes(m).cp + (wd - w0)/modes(m).cg)];
noMode = NaN(numel(fd),7);
A_Lamb  = array2table([curve(1), noMode, noMode, noMode]);   % A0, A1, A2, A3
S_Lamb  = array2table([curve(2), noMode, noMode, noMode]);   % S0, S1, S2, S3
S_Shear = array2table([noMode, noMode, noMode, noMode]);     % no SH modes in this example
A_Shear = array2table([noMode, noMode, noMode]);
save('synthetic_dispersionCurves.mat','A_Lamb','S_Lamb','S_Shear','A_Shear');

%% quick look (natural order, no flipping in these functions)
plotSpatialTimeImage_normalized(pos_mm, tm, data/max(abs(data(:))), 1, -1, 1, 'Synthetic line scan')
plotSpatialTimeImage_logarithmicScale(pos_mm, tm, data/max(abs(data(:))), 2, 0, 1, 'Synthetic line scan, log scale')

%% what to enter and what to expect
xClick = 20; xEnd = 110;                 % suggested tracking start and fit end [mm]
r1 = (xClick - actuator_mm)*1e-3;
fprintf('\n================ GUIDED TEST ================\n')
fprintf('The default inputs of the Cg, Cp and f-k scripts already match this example\n')
fprintf('(dataFile = ''%s''; fr = %g; flipLineScan = 0).\n', fileName, fc_kHz)
for m = 1:numel(modes)
    tEnv = 1e6*(Tb/2 + r1/modes(m).cg);
    fprintf('\n%s:  true Cg = %g m/s, true Cp = %g m/s\n', modes(m).name, modes(m).cg, modes(m).cp)
    fprintf('  Cg run: envelope threshold 0.02-0.05; click the green marker at x ~ %g mm, t ~ %.0f us;\n', xClick, tEnv)
    fprintf('          speed-calculation domain [%g %g]\n', xClick, xEnd)
end
fprintf('\nCp run (A0): threshold -2.5; click a fringe near x ~ 60 mm, t ~ %.0f us; domain [60 110]\n', ...
        1e6*(Tb/2 + (60 - actuator_mm)*1e-3/modes(1).cg) - 10)
fprintf(['f-k (plotFrequencyWavenumber_2D.m, th = %g): the ridges should follow the white curves;\n' ...
         '  at %g kHz, A0 at k = 2*pi*f/Cp = %.3f rad/mm and S0 at %.3f rad/mm.\n'], th_mm, fc_kHz, w0/modes(1).cp/1e3, w0/modes(2).cp/1e3)
fprintf('Expected: results within about 1%% of the true values.\n')
fprintf('=============================================\n')
