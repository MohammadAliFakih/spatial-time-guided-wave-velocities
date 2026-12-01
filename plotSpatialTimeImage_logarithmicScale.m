function plotSpatialTimeImage_logarithmicScale(sensorPositions,tm,I,i,m,n,T)

I = log10(abs(I));

figure(i);
set(figure(i),'WindowState','maximized')
% pcolor(sensorPositions,tm/1e-6,I');
surf(sensorPositions,tm/1e-6,I');
set(figure(i), 'Renderer', 'opengl');
% set(gca,'zscale','log')

% contourf(sensorPositions,tm,(I)');
% imagesc(I');
% set(gca,'ydir','normal')
colormap (jet)
t1=colorbar;

% shading flat
shading interp

maxI = max(I(:));
minI = min(I(:));
caxis([minI n*maxI])
% caxis([m*maxI n*maxI])

set(gca,'FontSize',26,'FontName','Times New Roman')
xlabel('Sensor position [{\itmm}]','FontSize',28,'FontName','Times New Roman');
ylabel('Time [{\it\mus}]','FontSize',28,'FontName','Times New Roman')  ;

% set(get(t1,'ylabel'),'string','Displacement (mm)','Fontsize',28,'FontName','Times New Roman')
% set(get(t1,'ylabel'),'string','{\itv_n}','Fontsize',28,'FontName','Times New Roman')
set(get(t1,'ylabel'),'string','{\itLog} |{\itv_n}|','Fontsize',28,'FontName','Times New Roman')

% set(gca, 'XTick', xticks, 'XTickLabel', xticklabels,'TickDir','out','TickLength',[0.008 0.008])
% set(gca, 'XTick', xticks, 'XTickLabel', xticklabels,'YTick', yticks, 'YTickLabel', yticklabels,'TickDir','out','TickLength',[0.008 0.008])

if sensorPositions(1)<sensorPositions(end)
    axis([sensorPositions(1) sensorPositions(end) 0 tm(end)/1e-6])
else
    axis([sensorPositions(end) sensorPositions(1) 0 tm(end)/1e-6])
end
% xticks([-97.5 -80:40:80 97.5])
% xticks(-200:50:200) % ticks from the original analysis; MATLAB now chooses them automatically

box on
grid off 
axis square

title(T)
view(2)
end
