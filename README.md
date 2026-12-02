# Spatial-time guided-wave velocities

MATLAB codes to plot spatial-time images of a guided-wave line scan and to measure the **group velocity (Cg)** and **phase velocity (Cp)** of each mode, plus its attenuation curve and frequency-wavenumber (f-k) image. They work on simulated (e.g. COMSOL) or measured (e.g. scanning laser Doppler vibrometer) line scans.

- **Cg** = 1/slope of the wave-packet envelope (Hilbert-envelope peaks) in the spatial-time plot.
- **Cp** = 1/slope of a single fringe (peak of log10|v|) in the spatial-time plot, or Cp = 2πf/k from the f-k image.

Comparing (Cg, Cp) with dispersion curves (e.g. from Dispersion Calculator) identifies the modes.

The method is described in:

> M.A. Fakih, S.K. Singh, S. Mustapha, M. Radzienski, P.H. Malinowski, *A comprehensive analysis of guided-wave propagation in 3D-printed PLA plates with different infill densities – Experimental study*, Mechanical Systems and Signal Processing 202 (2023) 110645. https://doi.org/10.1016/j.ymssp.2023.110645

Please cite this paper if you use the codes.

**Keywords:** guided waves, Lamb waves, ultrasonic guided waves, scanning laser Doppler vibrometer (SLDV), laser vibrometry, full wavefield, spatial-time (space-time) plots, B-scan, group velocity, phase velocity, dispersion curves, mode identification, frequency-wavenumber (f-k) analysis, 2D FFT, attenuation, structural health monitoring (SHM), non-destructive evaluation (NDE/NDT), COMSOL, MATLAB.

## Requirements

MATLAB R2019b or later with the Signal Processing Toolbox (`findpeaks`, `hilbert`).

## Quick start

```matlab
exampleSyntheticLineScan                % makes a test line scan with known velocities
determineCg_generateAttenuationCurves   % group velocity (follow the prompts)
determineCp_generateAttenuationCurves   % phase velocity
plotFrequencyWavenumber_2D              % f-k image with the exact dispersion curves
```

The default inputs of the three scripts match the example, and the example prints what to enter at each prompt and the results to expect (within about 1% of the true values).

## Files

| File | What it does |
|---|---|
| `codesOrder.m` | Run order (comments only) |
| `exampleSyntheticLineScan.m` | Synthetic two-mode line scan with known Cg and Cp, plus its exact dispersion curves |
| `prepareLineScan.m` | Saves your line scan in the format the scripts read |
| `plotSpatialTimeImage.m`, `plotSpatialTimeImage_normalized.m`, `plotSpatialTimeImage_logarithmicScale.m` | Spatial-time plots (signed, normalised, log10\|v\|) |
| `determineCg_generateAttenuationCurves.m` | Group velocity and attenuation curve of one wave packet |
| `determineCp_generateAttenuationCurves.m` | Phase velocity and attenuation curve of one fringe |
| `getPeaks.m` | Peak detection used by the Cg and Cp scripts |
| `plotFrequencyWavenumber_2D.m`, `plotFKimages_2D.m` | f-k image with theoretical dispersion curves |

## Using your own data

```matlab
% pos_mm: positions along the line [mm] (uniform), t_s: time [s] (uniform, 0 = start of excitation)
% v: Nx x Nt out-of-plane velocity or displacement (rows = positions)
prepareLineScan(pos_mm, t_s, v, 150, 'myPlate', actuatorPos_mm);   % saves myPlate_150kHz_lineScan.mat
```

Then set `dataFile = 'myPlate_150kHz_lineScan.mat'` and `fr` at the top of the scripts. The helper orders the line so that the actuator is at the low-position end and the waves travel towards increasing position; keep `flipLineScan = 0` for these files.

Recommended sampling: at least 10 points per period in time (≥ 10 × fc) and a spatial step well below the shortest wavelength.

For the f-k overlay, set `dispersionFile` and the plate thickness `th`. The dispersion file holds tables `A_Lamb`, `S_Lamb`, `A_Shear` and `S_Shear` with 7 columns per mode: f·d [MHz·mm], Cp [m/ms], Cg [m/ms], three unused columns, k [rad/mm]. The example writes such a file (`synthetic_dispersionCurves.mat`) that can serve as a template.

## Notes

- **Picking a packet**: the Cg and Cp scripts ask you to export a data tip (`cursor_info`) on a detected peak. Tracking runs from that point towards increasing position, so click at the end of the region nearest the actuator.
- **Missed peaks**: positions where the tracked peak falls below the threshold are skipped (with a warning) and excluded from the fits.
- **Experiment-details naming**: instead of giving `dataFile`, you can set `dataFile = ''` and fill in `statePrefix`, `plateName`, `actuator`, `measurmentTimeNeeded` (and, in the f-k script, `excitation` and `description`). The scripts then load a file named like `H_myPlate_150kHz_areaScan_400mus_PZT1.mat` (the naming used for line scans extracted from laser-vibrometer area scans), which is convenient for series of experiments on several plates, actuators and damage states.
- **Row order**: `flipLineScan = 1` flips the rows of the line scan, e.g. for line scans extracted from laser-vibrometer area scans whose scan order is reversed with respect to the position vector.

## Acknowledgements

Dispersion curves for the f-k overlay can be computed with the [Dispersion Calculator](https://www.dlr.de/en/zlp/about-us/the-institute/site-augsburg/dispersion-calculator-an-open-source-software-for-the-calculation-of-dispersion-curves-and-mode-shapes-of-guided-waves) by Armin Huber (DLR); please cite: A. Huber, *The Dispersion Calculator: A Free Software for Calculating Dispersion Curves of Guided Waves*, 20th World Conference on Non-Destructive Testing (WCNDT), 2024.

The author thanks Dr Samir Mustapha for his teaching, supervision and guidance throughout the author's PhD, where these codes started to emerge; Dr Mohammad Harb, whose code for spatial-time plots and f-k filtering was the starting point of these codes; Dr Maciej Radzienski for his guidance on the 2D/3D FFT analysis; and Dr Paweł H. Malinowski for the insight that the fringes follow the phase velocity and for his supervision during the author's postdoctoral position (2021-2023).

## License

MIT, see [LICENSE](LICENSE).
