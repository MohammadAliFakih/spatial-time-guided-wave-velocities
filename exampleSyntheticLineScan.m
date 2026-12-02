% exampleSyntheticLineScan.m
% Generates a synthetic guided-wave line scan with KNOWN group and phase
% velocities, saves it in the format the codes expect, and prints the inputs
% to use and the results to expect. Use it to learn the codes and to check
% that they work on your MATLAB installation before using your own data.
%
% Two modes are generated from a 5-cycle Hann-windowed toneburst:
%   mode 1 ("A0-like"): dispersive, Cp ~= Cg
%   mode 2 ("S0-like"): weakly dispersive at this frequency-thickness, Cp ~ Cg
% Each mode uses a first-order (linear) dispersion relation around fc, so its
% phase velocity at fc is exactly Cp and its envelope travels at exactly Cg.
% A 1/sqrt(r) amplitude decay mimics geometric spreading.
%
% It also saves the exact dispersion curves of the two synthetic modes in the
% Dispersion Calculator layout (synthetic_dispersionCurves.mat), so the f-k
% script can overlay them.
%
% Checked on 02/12/2026 with the defaults below (true values in brackets):
%   A0: Cg = 2834.3 m/s (2835), Cp = 1813.7 m/s (1799); S0: Cg = 5302.3 m/s (5304), Cp = 5335.6 m/s (5336)
%   f-k at 150 kHz: A0 k = 0.527 rad/mm (0.524), S0 k = 0.176 rad/mm (0.177)
%
% Requires: prepareLineScan.m (same folder).

clear
close all
clc

%% Inputs to change
fc_kHz       = 150;           % centre frequency [kHz]
nCycles      = 5;             % number of cycles in the Hann-windowed toneburst
Fs_MHz       = 2.56;          % sampling rate [MHz]
Nt           = 1024;          % number of time samples (400 us)
pos_mm       = -20:1:480;     % sensor positions [mm] (1 mm step)
actuator_mm  = 0;             % actuator position on the same axis [mm]
name         = 'synthetic';   % used in the saved file names
th_mm        = 3;             % plate thickness [mm], used to write the dispersion-curve file
noiseLevel   = 1e-4;          % white noise relative to the maximum amplitude (0: no noise)

% Cp and Cg at fc for a 3 mm aluminium plate (E = 68.9 GPa, nu = 0.33, rho = 2700 kg/m^3)
% at 150 kHz, from the Rayleigh-Lamb equations; amp = relative out-of-plane amplitude
modes(1).name = 'A0'; modes(1).cp = 1799; modes(1).cg = 2835; modes(1).amp = 1.0; % [m/s]
modes(2).name = 'S0'; modes(2).cp = 5336; modes(2).cg = 5304; modes(2).amp = 0.3; % [m/s]

%% Excitation
fc   = fc_kHz*1e3;
Fs   = Fs_MHz*1e6;
Nfft = 8*2^nextpow2(Nt);                 % long FFT to avoid wrap-around
tb   = (0:Nfft-1)/Fs;
Tb   = nCycles/fc;
burst = (tb <= Tb).*sin(2*pi*fc*tb).*(0.5 - 0.5*cos(2*pi*tb/Tb));
B    = fft(burst);
f    = (0:Nfft-1)*Fs/Nfft;  f(f > Fs/2) = f(f > Fs/2) - Fs;  % two-sided frequency axis
w    = 2*pi*f;  w0 = 2*pi*fc;
% Keep only the band of the burst (0.2 fc to 1.8 fc, cosine tapers at both ends): the linear
% dispersion relation below is only meant to hold around fc, and outside this band it would
% spread a weak, non-causal background over all times and positions
fBand = abs(f)/fc;
band  = (fBand >= 0.4 & fBand <= 1.6) ...
      + (fBand > 0.2 & fBand < 0.4).*(0.5 - 0.5*cos(pi*(fBand - 0.2)/0.2)) ...
      + (fBand > 1.6 & fBand < 1.8).*(0.5 + 0.5*cos(pi*(fBand - 1.6)/0.2));
B    = B.*band;

%% Propagation: u(x,t) = sum over modes of IFFT[ B(w) exp(-i k(w) r) ] / sqrt(r)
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
rng(0); % reproducible noise
data = data + noiseLevel*max(abs(data(:)))*randn(size(data));

%% Save in the format of the codes
fileName = prepareLineScan(pos_mm, tm, data, fc_kHz, name, actuator_mm);

%% Exact dispersion curves of the synthetic modes, in the Dispersion Calculator layout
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

%% Quick look (natural order, no flipping in these functions)
plotSpatialTimeImage_normalized(pos_mm, tm, data/max(abs(data(:))), 1, 0, 1, 'Synthetic line scan') % colour limits [0 1]*max: positive half of the signal
plotSpatialTimeImage_logarithmicScale(pos_mm, tm, data/max(abs(data(:))), 2, 0, 1, 'Synthetic line scan, log scale')

%% What to enter and what to expect
xClick = 150; xEnd = 450;                % suggested tracking start and fit end [mm]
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
fprintf('\nCp run (A0): threshold -2.5; click a fringe near x ~ 200 mm, t ~ %.0f us; domain [200 250]\n', ...
        1e6*(Tb/2 + (200 - actuator_mm)*1e-3/modes(1).cg))
fprintf(['  A fringe lives only while it crosses its packet, over about N*Cp*Cg/(f*(Cg-Cp)) = %.0f mm here,\n' ...
         '  so keep the Cp domain well below this (S0, with Cp ~ Cg, allows much longer domains).\n'], ...
        1e3*nCycles*modes(1).cp*modes(1).cg/(fc*(modes(1).cg - modes(1).cp)))
fprintf(['f-k (plotFrequencyWavenumber_2D.m, th = %g): the ridges should follow the white curves;\n' ...
         '  at %g kHz, A0 at k = 2*pi*f/Cp = %.3f rad/mm and S0 at %.3f rad/mm.\n'], th_mm, fc_kHz, w0/modes(1).cp/1e3, w0/modes(2).cp/1e3)
fprintf('Expected: results within about 1%% of the true values.\n')
fprintf('=============================================\n')
