% plotFrequencyWavenumber_2D.m
% Frequency-wavenumber (f-k) image of a line scan (2D FFT in space and time),
% with theoretical dispersion curves overlaid (plotting in plotFKimages_2D.m).
% Phase velocity at any point of the image: Cp = 2*pi*f/k.
% Method: Fakih et al., Mech. Syst. Signal Process. 202 (2023) 110645.
% Input: a .mat line scan, e.g. saved by prepareLineScan.m.
% Defaults below match exampleSyntheticLineScan.m.

close all
clear
clc

%% Inputs to change
fr = 150; % centre frequency [kHz]
fr_plot = fr; % frequency at which the wavenumber slice is plotted [kHz]
lineScan = 'hortLineScan_normalized'; % 'hortLineScan_normalized'; 'vertLineScan_normalized' exists only in files made from laser-vibrometer area scans (vertical line through the actuator)

% Data file: give its name directly (e.g. a file saved by prepareLineScan.m) ...
dataFile = 'synthetic_150kHz_lineScan.mat';
% ... or set dataFile = '' to build the name from the experiment details below, as in
% <statePrefix><plateName>_<fr>kHz_areaScan_<measurmentTimeNeeded>mus_<actuator><description>.mat
% (e.g. 'H_myPlate_150kHz_areaScan_400mus_PZT1.mat', the naming used for line scans extracted from laser-vibrometer area scans)
plateName = 'myPlate';      % plate/specimen name
actuator  = 'PZT1';         % actuator label, e.g. 'PZT1', 'PZT2'
statePrefix = 'H_';         % 'H_' (healthy), 'D_', 'D1_', or 'D2_' (damaged); first part of the file name
measurmentTimeNeeded = 800; % recorded time [\mus]
excitation = '5HC';         % '5HC' (5-cycle Hann-windowed tone burst) or 'CHIRP' (adds CHIRP before <fr> in the name)
description = '';           % optional suffix, e.g. '_200Vpp'

figureNmbr = 400;
th = 3; % plate's thickness [mm] (must match the thickness used for the dispersion curves)

dispersionFile = 'synthetic_dispersionCurves.mat'; % Dispersion Calculator results: tables A_Lamb, S_Lamb, S_Shear, A_Shear
outgoingAtPositiveK = 1; % 1: waves travelling towards increasing position appear at positive k, where the theoretical
                         %    curves are drawn (the rows are flipped before the FFT; e.g. the 2023 study used this for
                         %    horizontal scans and for vertical scans excited from the top edge)
                         % 0: no flip (waves travelling towards decreasing position appear at positive k)


plotAllSHModes = 0;    % 0 or 1
modifyTheoretical = 0; % 0 or 1
if modifyTheoretical == 1
    modRatio = 0.8; % modification ratio for the frequency axis
end

cutPlot = 1; % 0 or 1 to apply the axis limits
f_LIM  = [0 3*fr]; % [kHz]
% f_LIM  = [0 639.375]; % [kHz]
% kx_LIM = [-1.65226 1.65226]; % [rad/mm]
% kx_LIM = [0 1.65226]; % [rad/mm]

% Old ranges (code with non-zero-centered ranges)
% % ky_LIM = [-1.6587 1.6587]; % [rad/mm]
% ky_LIM = [0 1.6587]; % [rad/mm]
% % kx_LIM = [-1.67812 1.67812]; % [rad/mm]
% % kx_LIM = [0 1.67812]; % [rad/mm]
% % ky_LIM = kx_LIM; % [rad/mm]
% kx_LIM = ky_LIM; % [rad/mm]

% ky_LIM = [-1.665 1.665]; % [rad/mm]
ky_LIM = [0 1.665]; % [rad/mm]
% kx_LIM = [-1.665 1.665]; % [rad/mm]
% kx_LIM = [0 1.665]; % [rad/mm]
% ky_LIM = kx_LIM; % [rad/mm]
kx_LIM = ky_LIM; % [rad/mm]

%% Line scan
switch lineScan(1:2)
    case 'ho'
        k_LIM    = kx_LIM; % [rad/mm]
        YLABEL   = '{\it{k_x} }';
    case 've'
        k_LIM    = ky_LIM; % [rad/mm]
        YLABEL   = '{\it{k_y} }';
end

%%
if isempty(dataFile) % build the name from the experiment details
    if strcmp(excitation,'CHIRP')
        dataFile = [plateName,'_',excitation,num2str(fr),'kHz','_areaScan_',num2str(measurmentTimeNeeded),'mus_',actuator,description];
    else
        dataFile = [plateName,'_',num2str(fr),'kHz','_areaScan_',num2str(measurmentTimeNeeded),'mus_',actuator,description];
    end
    dataFile = [statePrefix,dataFile,'.mat'];
end
load(dataFile);

dataMatrix_tmp = eval(lineScan);
dataMatrix_tmp_log = log10(abs(dataMatrix_tmp));

if strcmp(lineScan(1:2),'ho')
    sensorPositions_tmp =  x_sensorPositions;
    T = [T,'; hort line scan'];
elseif strcmp(lineScan(1:2),'ve')
    sensorPositions_tmp = -y_sensorPositions;
    T = [T,'; vert line scan'];
end

% MATLAB's fft2 places a wave travelling towards increasing row index at negative k (for f > 0);
% flipping the rows places it at positive k.
if outgoingAtPositiveK == 1
    dataMatrix_tmp = flip(dataMatrix_tmp,1);
    dataMatrix_tmp_log = flip(dataMatrix_tmp_log,1);
end

%%
load(dispersionFile)
% A_Lamb = table2array(A_Lamb);
% S_Lamb = table2array(S_Lamb);
% A_Shear = table2array(A_Shear);

f_DC_A0 = 1e6*table2array(A_Lamb(:,1))/th;
k_DC_A0 = table2array(A_Lamb(:,7));
Z_DC_A0 = 1e3*ones(size(f_DC_A0));

f_DC_A1 = 1e6*table2array(A_Lamb(:,8))/th;
k_DC_A1 = table2array(A_Lamb(:,14));
Z_DC_A1 = 1e3*ones(size(f_DC_A1));

f_DC_A2 = 1e6*table2array(A_Lamb(:,15))/th;
k_DC_A2 = table2array(A_Lamb(:,21));
Z_DC_A2 = 1e3*ones(size(f_DC_A2));

f_DC_A3 = 1e6*table2array(A_Lamb(:,22))/th;
k_DC_A3 = table2array(A_Lamb(:,28));
Z_DC_A3 = 1e3*ones(size(f_DC_A3));

f_DC_S0 = 1e6*table2array(S_Lamb(:,1))/th;
k_DC_S0 = table2array(S_Lamb(:,7));
Z_DC_S0 = 1e3*ones(size(f_DC_S0));

f_DC_S1 = 1e6*table2array(S_Lamb(:,8))/th;
k_DC_S1 = table2array(S_Lamb(:,14));
Z_DC_S1 = 1e3*ones(size(f_DC_S1));

f_DC_S2 = 1e6*table2array(S_Lamb(:,15))/th;
k_DC_S2 = table2array(S_Lamb(:,21));
Z_DC_S2 = 1e3*ones(size(f_DC_S2));

f_DC_S3 = 1e6*table2array(S_Lamb(:,22))/th;
k_DC_S3 = table2array(S_Lamb(:,28));
Z_DC_S3 = 1e3*ones(size(f_DC_S3));

f_DC_SH0 = 1e6*table2array(S_Shear(:,1))/th;
k_DC_SH0 = table2array(S_Shear(:,7));
Z_DC_SH0 = 1e3*ones(size(f_DC_SH0));

f_DC_Sp1 = 1e6*table2array(S_Shear(:,8))/th;
k_DC_Sp1 = table2array(S_Shear(:,14));
Z_DC_Sp1 = 1e3*ones(size(f_DC_Sp1));

f_DC_Sp2 = 1e6*table2array(S_Shear(:,15))/th;
k_DC_Sp2 = table2array(S_Shear(:,21));
Z_DC_Sp2 = 1e3*ones(size(f_DC_Sp2));

f_DC_Sp3 = 1e6*table2array(S_Shear(:,22))/th;
k_DC_Sp3 = table2array(S_Shear(:,28));
Z_DC_Sp3 = 1e3*ones(size(f_DC_Sp3));

f_DC_Ap0 = 1e6*table2array(A_Shear(:,1))/th;
k_DC_Ap0 = table2array(A_Shear(:,7));
Z_DC_Ap0 = 1e3*ones(size(f_DC_Ap0));

f_DC_Ap1 = 1e6*table2array(A_Shear(:,8))/th;
k_DC_Ap1 = table2array(A_Shear(:,14));
Z_DC_Ap1 = 1e3*ones(size(f_DC_Ap1));

f_DC_Ap2 = 1e6*table2array(A_Shear(:,15))/th;
k_DC_Ap2 = table2array(A_Shear(:,21));
Z_DC_Ap2 = 1e3*ones(size(f_DC_Ap2));

if modifyTheoretical == 1
    f_DC_A0  = modRatio*f_DC_A0;
    f_DC_A1  = modRatio*f_DC_A1;
    f_DC_A2  = modRatio*f_DC_A2;
    f_DC_A3  = modRatio*f_DC_A3;
    f_DC_S0  = modRatio*f_DC_S0;
    f_DC_S1  = modRatio*f_DC_S1;
    f_DC_S2  = modRatio*f_DC_S2;
    f_DC_S3  = modRatio*f_DC_S3;
    f_DC_SH0 = modRatio*f_DC_SH0;
    f_DC_Sp1 = modRatio*f_DC_Sp1;
    f_DC_Sp2 = modRatio*f_DC_Sp2;
    f_DC_Sp3 = modRatio*f_DC_Sp3;
    f_DC_Ap0 = modRatio*f_DC_Ap0;
    f_DC_Ap1 = modRatio*f_DC_Ap1;
    f_DC_Ap2 = modRatio*f_DC_Ap2;
end

%%
% Generating wavenumbers kx and ky
Nx = size(dataMatrix_tmp,1); % length(sensorPositions_tmp)
Nt = size(dataMatrix_tmp,2); % length(tm)

dx_tmp = (sensorPositions_tmp(2)- sensorPositions_tmp(1))*1e-3; % Space resolution [m]
dt = 1/(Fs*1e6); % Time spacing [s]

Nyq_k = 1/(2*dx_tmp); % Nyquist of data in space dimension
Nyq_f = 1/(2*dt);     % Nyquist of data in time dimension
dk = 1/(Nx*dx_tmp);   % Wavenumber increment
df = 1/(Nt*dt);       % Frequency increment

% axes matching fftshift for odd and even numbers of points
k = (-floor(Nx/2) : ceil(Nx/2)-1)*dk; % wavenumber k [1/m]
f = (-floor(Nt/2) : ceil(Nt/2)-1)*df; % frequency [Hz]

dataMatrix_FFT2 = fftshift(fft2(dataMatrix_tmp));
% dataMatrix_FFTn = fftshift(fftn(dataMatrix_tmp)); % same exact results as fft2

dataMatrix_FFT2 = dataMatrix_FFT2/max(dataMatrix_FFT2(:));

% saveName = [saveName,'_',lineScan,'_fkPlot'];
% save(saveName)

plotFKimages_2D
