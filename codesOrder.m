% codesOrder.m - order in which to run the codes in this folder (updated 01/12/2026)
% Everything below is commented out on purpose: run each step yourself.
% Full instructions: "Guided-wave velocity codes - user notes.docx" in this folder.
% Method: Fakih et al., Mech. Syst. Signal Process. 202 (2023) 110645.
%
% 0) Learn and check the codes on synthetic data with known velocities
%    (the default inputs of steps 3-5 already match this example):
%      exampleSyntheticLineScan
%
% 1) Convert your own line scan (e.g. a COMSOL export) to the .mat format the codes read:
%      prepareLineScan(pos_mm, t_s, data, fr_kHz, name, actuatorPos_mm)
%    then set dataFile = '<name>_<fr>kHz_lineScan.mat' in steps 3-5
%
% 2) Quick look at the spatial-time images (functions):
%      plotSpatialTimeImage(pos_mm, t_s, I, figNo, m, n, titleText)
%      plotSpatialTimeImage_normalized(...)
%      plotSpatialTimeImage_logarithmicScale(...)
%
% 3) Group velocity, one run per mode (wave packet):
%      determineCg_generateAttenuationCurves
%
% 4) Phase velocity, a few fringes per mode (one per run), then average:
%      determineCp_generateAttenuationCurves
%
% 5) Optional: frequency-wavenumber image with theoretical dispersion curves:
%      plotFrequencyWavenumber_2D        % calls plotFKimages_2D
%
% Helper used by steps 3 and 4: getPeaks.m
%
% Line scans extracted from laser-vibrometer area scans and saved with the experiment-details
% naming (e.g. 'H_myPlate_150kHz_areaScan_400mus_PZT1.mat'): set dataFile = '' and fill in the
% experiment details in steps 3-5; if their scan order is reversed with respect to the
% position vector, also set flipLineScan = 1 in steps 3 and 4.
