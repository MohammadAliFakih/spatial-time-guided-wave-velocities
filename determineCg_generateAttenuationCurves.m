% determineCg_generateAttenuationCurves.m
% Group velocity (Cg) of one wave packet from a line scan: the peaks of the
% Hilbert envelope are tracked along the line and Cg = 1/slope of their
% position-time line. Also gives the attenuation curve (peak amplitude vs position).
% Method: Fakih et al., Mech. Syst. Signal Process. 202 (2023) 110645.
% Input: a .mat line scan, e.g. saved by prepareLineScan.m.
% Defaults below match exampleSyntheticLineScan.m.

% clear
close all
clc

%% Inputs to change
fr = 150;                                  % centre frequency [kHz]
lineScan = 'hortLineScan_normalized';      % 'hortLineScan_normalized'; 'vertLineScan_normalized' exists only in files made from laser-vibrometer area scans (vertical line through the actuator)

% Data file: give its name directly (e.g. a file saved by prepareLineScan.m) ...
dataFile = 'synthetic_150kHz_lineScan.mat';
% ... or set dataFile = '' to build the name from the experiment details below, as in
% <statePrefix><plateName>_<fr>kHz_areaScan_<measurmentTimeNeeded>mus_<actuator>.mat
% (e.g. 'H_myPlate_150kHz_areaScan_400mus_PZT1.mat', the naming used for line scans extracted from laser-vibrometer area scans)
plateName = 'myPlate';      % plate/specimen name
actuator  = 'PZT1';         % actuator label, e.g. 'PZT1', 'PZT2'
statePrefix = 'H_';         % 'H_' (healthy), 'D_', 'D1_', or 'D2_' (damaged); first part of the file name
measurmentTimeNeeded = 800; % recorded time [\mus]

mode = 'A0';        % label of the wave packet (used in the saved file name)
trialNumber = 1;

minPeakSpacing = 2; % minimum spacing between envelope peaks [periods of fr]; ~ half the burst length is a good start (2 for 5 cycles)
flipLineScan = 0;   % 0: the rows of the line scan follow the sensor positions (e.g. prepareLineScan.m files, simulations)
                    % 1: flip the rows (e.g. line scans from laser-vibrometer area scans whose scan order is reversed with respect to
                    %    the position vector, as for the horizontal scans of the 2023 study)

%%
if isempty(dataFile) % build the name from the experiment details
    dataFile = [statePrefix,plateName,'_',num2str(fr),'kHz','_areaScan_',num2str(measurmentTimeNeeded),'mus_',actuator,'.mat'];
end
load(dataFile);
[~, saveName] = fileparts(dataFile); % results are saved as <saveName>_...

dataMatrix_tmp = eval(lineScan);
dataMatrix_Hilbert = abs(hilbert(dataMatrix_tmp'))';
% dataMatrix_tmp_log = log10(abs(dataMatrix_tmp));

if strcmp(lineScan(1:2),'ho')
    sensorPositions_tmp =  x_sensorPositions;
    T = [T,'; hort line scan'];
elseif strcmp(lineScan(1:2),'ve')
    sensorPositions_tmp = -y_sensorPositions;
    T = [T,'; vert line scan'];
end

if flipLineScan == 1
    dataMatrix_tmp = flip(dataMatrix_tmp,1);
    dataMatrix_Hilbert = flip(dataMatrix_Hilbert,1);
end

plotSpatialTimeImage_logarithmicScale(sensorPositions_tmp,tm,dataMatrix_tmp,500,0,1,T)
plotSpatialTimeImage(sensorPositions_tmp,tm,dataMatrix_Hilbert,100,0,1,T)
% if strcmp(lineScan(1:2),'ho')
%     saveas(figure(100),[saveName,'_hort lineScan_Hilbert'],'fig');
% elseif strcmp(lineScan(1:2),'ve')
%     saveas(figure(100),[saveName,'_vert lineScan_Hilbert'],'fig');
% end

threshold = input('Based on the spatial-time plot of the signal envelopes, please set a threshold for envelope-peak detection: ');
% close(figure(100))

% [zeroed_indecis, ~] = find(dataMatrix_tmp_log(:) < threshold);
% dataMatrix_tmp_log(zeroed_indecis) = -inf;
% [zeroed_indecis, ~] = find(dataMatrix_tmp(:) < threshold);
% dataMatrix_tmp(zeroed_indecis) = 0;

period = 1/(fr*1e3);

% [pks, pksLocs] = getPeaks(tm, sensorPositions_tmp, dataMatrix_tmp_log, threshold, 0.2*period); % 0.5*period if not log(abs)
[pks, pksLocs] = getPeaks(tm, sensorPositions_tmp, dataMatrix_Hilbert, threshold, minPeakSpacing*period);

pksLocs = pksLocs*1e6;

% plotSpatialTimeImage_logarithmicScale(sensorPositions_tmp,tm,dataMatrix_tmp,200,0,1,T)
plotSpatialTimeImage_normalized(sensorPositions_tmp,tm,dataMatrix_tmp,200,0,1,T)
hold on; plot3(sensorPositions_tmp,pksLocs,pks,'og','markerfacecolor','g','markersize',4)
clear cursor_info % so that a data tip from a previous run cannot be reused by mistake
input('\nFrom the detected peaks, please choose a peak to capture the attenuation curve and export it to Workspace.\nPress enter when done.\n');
while ~exist('cursor_info','var')
    input('\nNo data tip found in the Workspace. Click a green marker, right-click > Export Cursor Data to Workspace (name: cursor_info), then press enter.\n');
end

changeSpeedCalculationLimits = 1;
n = 0;
while changeSpeedCalculationLimits == 1
    n = n + 1;
    
    if n == 1
        fprintf('Based on the detected peaks, please set:')
    else
        fprintf('Based on the detected peaks and the previous plots, please:')
        input('\nIf needed, change the peak to capture the attenuation curve and export it to Workspace (overwrite cursor_info).\nPress enter when done.\n');
    end
    speedCalculationLimits = input('\nSet the speed-calculation domain, in the form [location 1 location 2]: '); % sensor positions between which velocity linear fitting will be done
%     nmbrOfPks = input('Set the targeted number of peaks: ');
    nmbrOfPks = 1;
    
    close all
        
    Locs = NaN(length(sensorPositions_tmp),nmbrOfPks); % NaN = position not tracked (left of the selected peak, or no peak)
    Pks = NaN(length(sensorPositions_tmp),nmbrOfPks);
    Pk_index = zeros(length(sensorPositions_tmp),nmbrOfPks);
    groupVelocities = zeros(nmbrOfPks,1);
    
    tmp = abs(sensorPositions_tmp - cursor_info.Position(1));
    PeakLoc = find(tmp == min(tmp));
    Locs(PeakLoc,1) = cursor_info.Position(2); % cursor of 1st sensor's 1st peak when possible
    Pks(PeakLoc,1)  = cursor_info.Position(3); % cursor of 1st sensor's 1st peak when possible
    
    tmp = abs(pksLocs(PeakLoc,:) - Locs(PeakLoc,1));
    Pk_index(PeakLoc,1) = find(tmp == min(tmp),1);
    
    lastLoc = Locs(PeakLoc,1); % time of the last tracked peak
    noPeak = 0;
    for i=PeakLoc+1:length(sensorPositions_tmp)
%         Pk_index(i,1) = find(pks(i,:) == max(pks(i,:)));
        tmp = abs(pksLocs(i,:) - lastLoc);
        if all(isnan(tmp)) % no peak above the threshold at this position: skip it
            Locs(i,1) = NaN;
            Pks(i,1)  = NaN;
            noPeak = noPeak + 1;
            continue
        end
        Pk_index(i,1) = find(tmp == min(tmp),1);
        Locs(i,1) = pksLocs(i,Pk_index(i,1));
        Pks(i,1) = pks(i,Pk_index(i,1));
        lastLoc = Locs(i,1);
    end
    if noPeak > 0
        fprintf('\nWarning: %d positions had no peak above the threshold and were skipped. Consider a lower threshold.\n', noPeak);
    end
    
%     for j = 2:nmbrOfPks
%         Pk_index(:,j) = Pk_index(:,j-1) + 1;
%         for i = 1:length(sensorPositions_tmp)
%             Locs(i,j) = pksLocs(i,Pk_index(i,j));
%             Pks(i,j) = pks(i,Pk_index(i,j));
%         end
%     end    
    
    
    for j = 1:nmbrOfPks
        %%
        figure(j)
        set(gcf,'WindowState','maximized');
        
        xdata = Pks(:,j);
        ydata = sensorPositions_tmp;
        
        % Make sure data are column vectors
        xdata = xdata(:);
        ydata = ydata(:);
        
        scatter1 = scatter(ydata,xdata,'*b');
        
        box on
        xlabel('Sensor position [{\itmm}]')
        ylabel('Normalized velocity')
        axes1 = gca;
        set(axes1,'fontsize',20,'FontName','Times New Roman')
        
        % Preallocate for "Show equations" coefficients
        coeffs = cell(1,1);
        % Find coefficients for polynomial (order = 4); positions without a peak (NaN) are excluded
        ok = ~isnan(xdata);
        fitResults = polyfit(ydata(ok),xdata(ok),4);
        % Evaluate polynomial
        xplot1 = polyval(fitResults,ydata);
        % Save type of fit for "Show equations"
        fittypesArray(1) = 5;
        % Save coefficients for "Show Equation"
        coeffs{1} = fitResults;
        % Plot the fit
        hold on
        fitLine = plot(ydata,xplot1,'g','DisplayName','   4th degree','Tag','4th degree');
        % Set new line in proper position
        setLineOrder(axes1,fitLine,scatter1);
        % "Show equations" was selected
        showEquations(fittypesArray,coeffs,2,axes1);
        
        if sensorPositions_tmp(1)<sensorPositions_tmp(end)
            xlim([sensorPositions_tmp(1) sensorPositions_tmp(end)])
        else
            xlim([sensorPositions_tmp(end) sensorPositions_tmp(1)])
        end
        % xticks([-97.5 -80:40:80 97.5])
        % xticks(-80:40:80)
        
        %%
        figure(j+10)
        set(gcf,'WindowState','maximized');
        
        xdata = Locs(:,j);
        % Make sure data are column vectors
        xdata = xdata(:);
        
        plot1 = plot(xdata,ydata,'b');
        
        box on
        xlabel('Time [{\it\mus}]')
        ylabel('Sensor position [{\itmm}]')
        axes1 = gca;
        set(axes1,'fontsize',20,'FontName','Times New Roman')
        
        tmp = abs(ydata - speedCalculationLimits(1));
        start_tmp = find(tmp == min(tmp));
        
        tmp = abs(ydata - speedCalculationLimits(end));
        end_tmp = find(tmp == min(tmp));
        
        xplot = linspace(min(xdata(start_tmp:end_tmp)), max(xdata(start_tmp:end_tmp)));
        
        % Find coefficients for polynomial (order = 1); positions without a peak (NaN) are excluded
        tFit = xdata(start_tmp:end_tmp);
        xFit = ydata(start_tmp:end_tmp);
        ok = ~isnan(tFit);
        fitResults = polyfit(tFit(ok),xFit(ok),1);
        % Evaluate polynomial
        yplot = polyval(fitResults,xplot);
        % Save type of fit for "Show equations"
        fittypesArray(1) = 2;
        % Save coefficients for "Show Equation"
        coeffs{1} = fitResults;
        % Plot the fit
        hold on
        fitLine = plot(xplot,yplot,'g','DisplayName','   linear','Tag','linear');
        % Set new line in proper position
        setLineOrder(axes1,fitLine,plot1);
        % "Show equations" was selected
        showEquations(fittypesArray,coeffs,6,axes1);
        
        axis square
        
        if sensorPositions_tmp(1)<sensorPositions_tmp(end)
            ylim([sensorPositions_tmp(1) sensorPositions_tmp(end)])
        else
            ylim([sensorPositions_tmp(end) sensorPositions_tmp(1)])
        end
        % yticks([-97.5 -80:40:80 97.5])
        % yticks(-80:40:80)
        
        groupVelocities(j) = 1000*abs(fitResults(1));
        
    end
    
    plotSpatialTimeImage(sensorPositions_tmp,tm,dataMatrix_tmp,200,0,1,T)
    hold on; plot3(sensorPositions_tmp,pksLocs,pks,'og','markerfacecolor','g','markersize',4)
    plot3(sensorPositions_tmp(start_tmp:end_tmp),Locs(start_tmp:end_tmp,:),Pks(start_tmp:end_tmp,:),'*r','markersize',4)
    
    changeSpeedCalculationLimits = input('\nAfter checking the plots, please enter:\n1: to change the speed-calculation domain.\nAny other value: to continue.\n');
    
end

saveName = [saveName,'_',lineScan,'_Cg_',mode,'_trial',num2str(trialNumber)];
save(saveName)

%% From Matlab-generated code
%-------------------------------------------------------------------------%
function setLineOrder(axesh1, newLine1, associatedLine1)
%SETLINEORDER(AXESH1,NEWLINE1,ASSOCIATEDLINE1)
%  Set line order
%  AXESH1:  axes
%  NEWLINE1:  new line
%  ASSOCIATEDLINE1:  associated line

% Get the axes children
hChildren = get(axesh1,'Children');
% Remove the new line
hChildren(hChildren==newLine1) = [];
% Get the index to the associatedLine
lineIndex = find(hChildren==associatedLine1);
% Reorder lines so the new line appears with associated data
hNewChildren = [hChildren(1:lineIndex-1);newLine1;hChildren(lineIndex:end)];
% Set the children:
set(axesh1,'Children',hNewChildren);
end
%-------------------------------------------------------------------------%
function showEquations1(fittypes1, coeffs1, digits1, axesh1)
%SHOWEQUATIONS1(FITTYPES1,COEFFS1,DIGITS1,AXESH1)
%  Show equations
%  FITTYPES1:  types of fits
%  COEFFS1:  coefficients
%  DIGITS1:  number of significant digits
%  AXESH1:  axes

n = length(fittypes1);
txt = cell(length(n + 1) ,1);
txt{1,:} = ' ';
for i = 1:n
    txt{i + 1,:} = getEquationString1(fittypes1(i),coeffs1{i},digits1,axesh1);
end
text(.05,.95,txt,'parent',axesh1, ...
    'verticalalignment','top','units','normalized');
end
%-------------------------------------------------------------------------%
function [s1] = getEquationString1(fittype1, coeffs1, digits1, axesh1)
%GETEQUATIONSTRING1(FITTYPE1,COEFFS1,DIGITS1,AXESH1)
%  Get "Show Equation" text
%  FITTYPE1:  type of fit
%  COEFFS1:  coefficients
%  DIGITS1:  number of significant digits
%  AXESH1:  axes

if isequal(fittype1, 0)
    s1 = 'Cubic spline interpolant';
elseif isequal(fittype1, 1)
    s1 = 'Shape-preserving interpolant';
else
    op = '+-';
    format1 = ['%s %0.',num2str(digits1),'g*x^{%s} %s'];
    format2 = ['%s %0.',num2str(digits1),'g'];
    xl = get(axesh1, 'xlim');
    fit =  fittype1 - 1;
    s1 = sprintf('y =');
    th = text(xl*[.95;.05],1,s1,'parent',axesh1, 'vis','off');
    if abs(coeffs1(1) < 0)
        s1 = [s1 ' -'];
    end
    for i = 1:fit
        sl = length(s1);
        if ~isequal(coeffs1(i),0) % if exactly zero, skip it
            s1 = sprintf(format1,s1,abs(coeffs1(i)),num2str(fit+1-i), op((coeffs1(i+1)<0)+1));
        end
        if (i==fit) && ~isequal(coeffs1(i),0)
            s1(end-5:end-2) = []; % change x^1 to x.
        end
        set(th,'string',s1);
        et = get(th,'extent');
        if et(1)+et(3) > xl(2)
            s1 = [s1(1:sl) sprintf('\n     ') s1(sl+1:end)];
        end
    end
    if ~isequal(coeffs1(fit+1),0)
        sl = length(s1);
        s1 = sprintf(format2,s1,abs(coeffs1(fit+1)));
        set(th,'string',s1);
        et = get(th,'extent');
        if et(1)+et(3) > xl(2)
            s1 = [s1(1:sl) sprintf('\n     ') s1(sl+1:end)];
        end
    end
    delete(th);
    % Delete last "+"
    if isequal(s1(end),'+')
        s1(end-1:end) = []; % There is always a space before the +.
    end
    if length(s1) == 3
        s1 = sprintf(format2,s1,0);
    end
end
end
%-------------------------------------------------------------------------%
function showEquations(fittypes1, coeffs1, digits1, axesh1)
%SHOWEQUATIONS(FITTYPES1,COEFFS1,DIGITS1,AXESH1)
%  Show equations
%  FITTYPES1:  types of fits
%  COEFFS1:  coefficients
%  DIGITS1:  number of significant digits
%  AXESH1:  axes

n = length(fittypes1);
txt = cell(length(n + 1) ,1);
txt{1,:} = ' ';
for i = 1:n
    txt{i + 1,:} = getEquationString(fittypes1(i),coeffs1{i},digits1,axesh1);
end
text(.05,.95,txt,'parent',axesh1, ...
    'verticalalignment','top','units','normalized');
end
%-------------------------------------------------------------------------%
function [s1] = getEquationString(fittype1, coeffs1, digits1, axesh1)
%GETEQUATIONSTRING(FITTYPE1,COEFFS1,DIGITS1,AXESH1)
%  Get "Show Equation" text
%  FITTYPE1:  type of fit
%  COEFFS1:  coefficients
%  DIGITS1:  number of significant digits
%  AXESH1:  axes

if isequal(fittype1, 0)
    s1 = 'Cubic spline interpolant';
elseif isequal(fittype1, 1)
    s1 = 'Shape-preserving interpolant';
else
    op = '+-';
    format1 = ['%s %0.',num2str(digits1),'g*x^{%s} %s'];
    format2 = ['%s %0.',num2str(digits1),'g'];
    xl = get(axesh1, 'xlim');
    fit =  fittype1 - 1;
    s1 = sprintf('y =');
    th = text(xl*[.95;.05],1,s1,'parent',axesh1, 'vis','off');
    if abs(coeffs1(1) < 0)
        s1 = [s1 ' -'];
    end
    for i = 1:fit
        sl = length(s1);
        if ~isequal(coeffs1(i),0) % if exactly zero, skip it
            s1 = sprintf(format1,s1,abs(coeffs1(i)),num2str(fit+1-i), op((coeffs1(i+1)<0)+1));
        end
        if (i==fit) && ~isequal(coeffs1(i),0)
            s1(end-5:end-2) = []; % change x^1 to x.
        end
        set(th,'string',s1);
        et = get(th,'extent');
        if et(1)+et(3) > xl(2)
            s1 = [s1(1:sl) sprintf('\n     ') s1(sl+1:end)];
        end
    end
    if ~isequal(coeffs1(fit+1),0)
        sl = length(s1);
        s1 = sprintf(format2,s1,abs(coeffs1(fit+1)));
        set(th,'string',s1);
        et = get(th,'extent');
        if et(1)+et(3) > xl(2)
            s1 = [s1(1:sl) sprintf('\n     ') s1(sl+1:end)];
        end
    end
    delete(th);
    % Delete last "+"
    if isequal(s1(end),'+')
        s1(end-1:end) = []; % There is always a space before the +.
    end
    if length(s1) == 3
        s1 = sprintf(format2,s1,0);
    end
end
end
