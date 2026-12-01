function [s_pks, s_locs] = getPeaks(tm, sensorPositions, dataMatrix, pkHeightLimit, pkDistLimit)
% GETPEAKS  Peaks of each row of dataMatrix (one row per sensor position).
%   s_pks(i,:), s_locs(i,:): heights and times of the peaks found at position i.
%   Rows with fewer peaks than others are padded with NaN (not 0), so that a
%   missing peak is never mistaken for a peak at t = 0.

% [pks_actuator,locs_actuator] = findpeaks(actuator,tm,'MinPeakProminence',1e-7);
% pkDistLimit = 0.6*(locs_actuator(2)-locs_actuator(1));

s_pks  = NaN(length(sensorPositions),0);
s_locs = NaN(length(sensorPositions),0);

for i=1:length(sensorPositions)
    [pks,locs] = findpeaks(dataMatrix(i,:),tm,'MinPeakHeight',pkHeightLimit,'MinPeakDistance',pkDistLimit);
    nPks = length(pks);
    if nPks > size(s_pks,2) % widen the arrays with NaN columns
        s_pks(:,end+1:nPks)  = NaN;
        s_locs(:,end+1:nPks) = NaN;
    end
    s_pks(i,1:nPks)  = pks;
    s_locs(i,1:nPks) = locs;
end

end
