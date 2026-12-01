function fileName = prepareLineScan(pos_mm, t_s, data, fr_kHz, name, actuatorPos_mm)
% PREPARELINESCAN  Save a line scan (simulated or measured) in the .mat format
% read by the guided-wave codes in this folder:
%   determineCg_generateAttenuationCurves.m   (group velocity, Cg)
%   determineCp_generateAttenuationCurves.m   (phase velocity, Cp)
%   plotFrequencyWavenumber_2D.m              (f-k image, optional)
%
% fileName = prepareLineScan(pos_mm, t_s, data, fr_kHz, name, actuatorPos_mm)
%
%   pos_mm         sensor positions along the line [mm], uniformly spaced
%   t_s            time vector [s], uniformly spaced (ideally t = 0 at the start of excitation)
%   data           out-of-plane velocity (or displacement), Nx x Nt (rows = positions,
%                  columns = time); Nt x Nx is accepted and transposed
%   fr_kHz         centre frequency of the excitation [kHz], e.g. 100
%   name           short name without spaces, e.g. 'myPlate'
%   actuatorPos_mm position of the actuator on the same axis [mm]
%
% Saves <name>_<fr>kHz_lineScan.mat in the current folder (set it as dataFile
% in the scripts). The rows are stored in the order of
% the positions, with the actuator at the low-position end (the line is
% mirrored if needed), so that the waves travel towards increasing position.
% Keep flipLineScan = 0 in the Cg and Cp scripts for these files.

pos_mm = pos_mm(:).';
t_s    = t_s(:).';
if size(data,1) ~= numel(pos_mm) && size(data,2) == numel(pos_mm)
    data = data.';
end
if size(data,1) ~= numel(pos_mm) || size(data,2) ~= numel(t_s)
    error('data must be Nx x Nt, with Nx = numel(pos_mm) and Nt = numel(t_s).');
end

% sort positions in ascending order
[pos_mm, order] = sort(pos_mm);
data = data(order,:);

% put the actuator at the low-position end (waves travel towards increasing position)
if actuatorPos_mm > mean(pos_mm)
    pos_mm = fliplr(-pos_mm);
    data   = flipud(data);
    fprintf(['Note: the actuator is at the high-position end, so the line was mirrored.\n' ...
             '      Positions in the plots are now -x (actuator at %.2f mm).\n'], -actuatorPos_mm);
end

% checks
dx = diff(pos_mm); dt = diff(t_s);
if max(abs(dx - dx(1))) > 1e-6*abs(dx(1)), warning('Positions are not uniformly spaced.'); end
if max(abs(dt - dt(1))) > 1e-6*abs(dt(1)), warning('Time samples are not uniformly spaced.'); end
Fs = 1e-6/dt(1);   % sampling rate [MHz]
if Fs*1e3 < 10*fr_kHz
    warning('The sampling rate (%.3f MHz) is below 10 times the centre frequency.', Fs);
end
nZeros = nnz(data == 0);
if nZeros > 0
    fprintf(['Note: %d samples are exactly zero; they appear blank (log10(0) = -Inf)\n' ...
             '      in the logarithmic plots. This is cosmetic.\n'], nZeros);
end

% variables read by the codes
hortLineScan_normalized = data/max(abs(data(:))); %#ok<NASGU>
tm = t_s;                                        %#ok<NASGU>
x_sensorPositions = pos_mm;                      %#ok<NASGU>
T  = [name,'; ',num2str(fr_kHz),' kHz'];       %#ok<NASGU> (figure titles)
saveName = [name,'_',num2str(fr_kHz),'kHz_lineScan'];  %#ok<NASGU>
fileName = [saveName,'.mat'];

save(fileName,'hortLineScan_normalized','x_sensorPositions','tm','Fs','T','saveName');

fprintf('Saved %s\n', fileName);
fprintf(['In the scripts set: dataFile = ''%s''; fr = %g;\n' ...
         '                    lineScan = ''hortLineScan_normalized''; flipLineScan = 0 (Cg and Cp scripts)\n'], fileName, fr_kHz);
end
