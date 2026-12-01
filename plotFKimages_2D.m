
[~, f_index]        = min(abs(1e-3*f-fr_plot));
[~, f_DC_A0_index]  = min(abs(1e-3*f_DC_A0-fr_plot));
[~, f_DC_A1_index]  = min(abs(1e-3*f_DC_A1-fr_plot));
[~, f_DC_A2_index]  = min(abs(1e-3*f_DC_A2-fr_plot));
[~, f_DC_A3_index]  = min(abs(1e-3*f_DC_A3-fr_plot));
[~, f_DC_S0_index]  = min(abs(1e-3*f_DC_S0-fr_plot));
[~, f_DC_S1_index]  = min(abs(1e-3*f_DC_S1-fr_plot));
[~, f_DC_S2_index]  = min(abs(1e-3*f_DC_S2-fr_plot));
[~, f_DC_S3_index]  = min(abs(1e-3*f_DC_S3-fr_plot));
[~, f_DC_SH0_index] = min(abs(1e-3*f_DC_SH0-fr_plot));
if plotAllSHModes == 1
    [~, f_DC_Sp1_index] = min(abs(1e-3*f_DC_Sp1-fr_plot));
    [~, f_DC_Sp2_index] = min(abs(1e-3*f_DC_Sp2-fr_plot));
    [~, f_DC_Sp3_index] = min(abs(1e-3*f_DC_Sp3-fr_plot));
    [~, f_DC_Ap0_index] = min(abs(1e-3*f_DC_Ap0-fr_plot));
    [~, f_DC_Ap1_index] = min(abs(1e-3*f_DC_Ap1-fr_plot));
    [~, f_DC_Ap2_index] = min(abs(1e-3*f_DC_Ap2-fr_plot));
end

figure(figureNmbr)
surf(f*1e-3,k*1e-3,abs(dataMatrix_FFT2));
% shading flat
shading interp;
grid off
view(2)
% axis tight
axis square
if cutPlot == 1
    % xlim([0 1e-3*f(end)])
    xlim(f_LIM)
    % ylim([0 1e-3*k(end)])
    ylim(k_LIM/(2*pi))
else
    axis tight
end
title(T)
set(gca,'FontSize',28,'FontName','Times New Roman')
xlabel('{\itf} [{\itkHz}]','FontSize',28,'FontName','Times New Roman');
ylabel([YLABEL,'[{\it1/mm}]'],'FontSize',28,'FontName','Times New Roman');
set(gca,'TickDir','out')
set(gca,'TickLength',[0.008 0.008])
hold on
plot3(f_DC_A0*1e-3,k_DC_A0/(2*pi),Z_DC_A0,'w','linewidth',1)
plot3(f_DC_A1*1e-3,k_DC_A1/(2*pi),Z_DC_A1,'w','linewidth',1)
plot3(f_DC_A2*1e-3,k_DC_A2/(2*pi),Z_DC_A2,'w','linewidth',1)
plot3(f_DC_A3*1e-3,k_DC_A3/(2*pi),Z_DC_A3,'w','linewidth',1)
plot3(f_DC_S0*1e-3,k_DC_S0/(2*pi),Z_DC_S0,'w','linewidth',1)
plot3(f_DC_S1*1e-3,k_DC_S1/(2*pi),Z_DC_S1,'w','linewidth',1)
plot3(f_DC_S2*1e-3,k_DC_S2/(2*pi),Z_DC_S2,'w','linewidth',1)
plot3(f_DC_S3*1e-3,k_DC_S3/(2*pi),Z_DC_S3,'w','linewidth',1)
plot3(f_DC_SH0*1e-3,k_DC_SH0/(2*pi),Z_DC_SH0,'--w','linewidth',1)
if plotAllSHModes == 1
    plot3(f_DC_Ap0*1e-3,k_DC_Ap0/(2*pi),Z_DC_Ap0,'--w','linewidth',1)
    plot3(f_DC_Sp1*1e-3,k_DC_Sp1/(2*pi),Z_DC_Sp1,'--w','linewidth',1)
    plot3(f_DC_Ap1*1e-3,k_DC_Ap1/(2*pi),Z_DC_Ap1,'--w','linewidth',1)
    plot3(f_DC_Sp2*1e-3,k_DC_Sp2/(2*pi),Z_DC_Sp2,'--w','linewidth',1)
    plot3(f_DC_Ap2*1e-3,k_DC_Ap2/(2*pi),Z_DC_Ap2,'--w','linewidth',1)
    plot3(f_DC_Sp3*1e-3,k_DC_Sp3/(2*pi),Z_DC_Sp3,'--w','linewidth',1)
end

figure(figureNmbr+1)
surf(f*1e-3,2*pi*k*1e-3,abs(dataMatrix_FFT2));
% shading flat
shading interp;
grid off
view(2)
% axis tight
axis square
if cutPlot == 1
    % xlim([0 1e-3*f(end)])
    xlim(f_LIM)
    % ylim([0 1e-3*2*pi*k(end)])
    ylim(k_LIM)
else
    axis tight
end
title(T)
set(gca,'FontSize',28,'FontName','Times New Roman')
xlabel('{\itf} [{\itkHz}]','FontSize',28,'FontName','Times New Roman');
ylabel([YLABEL,'[{\itrad/mm}]'],'FontSize',28,'FontName','Times New Roman');
set(gca,'TickDir','out')
set(gca,'TickLength',[0.008 0.008])
hold on
plot3(f_DC_A0*1e-3,k_DC_A0,Z_DC_A0,'w','linewidth',1)
plot3(f_DC_A1*1e-3,k_DC_A1,Z_DC_A1,'w','linewidth',1)
plot3(f_DC_A2*1e-3,k_DC_A2,Z_DC_A2,'w','linewidth',1)
plot3(f_DC_A3*1e-3,k_DC_A3,Z_DC_A3,'w','linewidth',1)
plot3(f_DC_S0*1e-3,k_DC_S0,Z_DC_S0,'w','linewidth',1)
plot3(f_DC_S1*1e-3,k_DC_S1,Z_DC_S1,'w','linewidth',1)
plot3(f_DC_S2*1e-3,k_DC_S2,Z_DC_S2,'w','linewidth',1)
plot3(f_DC_S3*1e-3,k_DC_S3,Z_DC_S3,'w','linewidth',1)
plot3(f_DC_SH0*1e-3,k_DC_SH0,Z_DC_SH0,'--w','linewidth',1)
if plotAllSHModes == 1
    plot3(f_DC_Ap0*1e-3,k_DC_Ap0,Z_DC_Ap0,'--w','linewidth',1)
    plot3(f_DC_Sp1*1e-3,k_DC_Sp1,Z_DC_Sp1,'--w','linewidth',1)
    plot3(f_DC_Ap1*1e-3,k_DC_Ap1,Z_DC_Ap1,'--w','linewidth',1)
    plot3(f_DC_Sp2*1e-3,k_DC_Sp2,Z_DC_Sp2,'--w','linewidth',1)
    plot3(f_DC_Ap2*1e-3,k_DC_Ap2,Z_DC_Ap2,'--w','linewidth',1)
    plot3(f_DC_Sp3*1e-3,k_DC_Sp3,Z_DC_Sp3,'--w','linewidth',1)
end

figure(figureNmbr+2)
t = tiledlayout(1,2,'TileSpacing','Compact');
nexttile
% subplot(1,2,1)
surf(f*1e-3,2*pi*k*1e-3,abs(dataMatrix_FFT2));
% shading flat
shading interp;
grid off
view(2)
% axis tight
axis square
if cutPlot == 1
    % xlim([0 1e-3*f(end)])
    xlim(f_LIM)
    % ylim([0 1e-3*2*pi*k(end)])
    ylim(k_LIM)
else
    axis tight
end
% title(T)
set(gca,'FontSize',28,'FontName','Times New Roman')
xlabel('{\itf} [{\itkHz}]','FontSize',28,'FontName','Times New Roman');
ylabel([YLABEL,'[{\itrad/mm}]'],'FontSize',28,'FontName','Times New Roman');
set(gca,'TickDir','out')
set(gca,'TickLength',[0.008 0.008])
hold on
plot3(f_DC_A0*1e-3,k_DC_A0,Z_DC_A0,'w','linewidth',1)
plot3(f_DC_A1*1e-3,k_DC_A1,Z_DC_A1,'w','linewidth',1)
plot3(f_DC_A2*1e-3,k_DC_A2,Z_DC_A2,'w','linewidth',1)
plot3(f_DC_A3*1e-3,k_DC_A3,Z_DC_A3,'w','linewidth',1)
plot3(f_DC_S0*1e-3,k_DC_S0,Z_DC_S0,'w','linewidth',1)
plot3(f_DC_S1*1e-3,k_DC_S1,Z_DC_S1,'w','linewidth',1)
plot3(f_DC_S2*1e-3,k_DC_S2,Z_DC_S2,'w','linewidth',1)
plot3(f_DC_S3*1e-3,k_DC_S3,Z_DC_S3,'w','linewidth',1)
plot3(f_DC_SH0*1e-3,k_DC_SH0,Z_DC_SH0,'--w','linewidth',1)
if plotAllSHModes == 1
    plot3(f_DC_Ap0*1e-3,k_DC_Ap0,Z_DC_Ap0,'--w','linewidth',1)
    plot3(f_DC_Sp1*1e-3,k_DC_Sp1,Z_DC_Sp1,'--w','linewidth',1)
    plot3(f_DC_Ap1*1e-3,k_DC_Ap1,Z_DC_Ap1,'--w','linewidth',1)
    plot3(f_DC_Sp2*1e-3,k_DC_Sp2,Z_DC_Sp2,'--w','linewidth',1)
    plot3(f_DC_Ap2*1e-3,k_DC_Ap2,Z_DC_Ap2,'--w','linewidth',1)
    plot3(f_DC_Sp3*1e-3,k_DC_Sp3,Z_DC_Sp3,'--w','linewidth',1)
end
xline(fr_plot,'k','linewidth',2)
% yline(k(100)*2*pi*1e-3,'k','linewidth',2)
yline(k_DC_A0(f_DC_A0_index),'--k','linewidth',1)
yline(k_DC_A1(f_DC_A1_index),'--k','linewidth',1)
yline(k_DC_A2(f_DC_A2_index),'--k','linewidth',1)
yline(k_DC_A3(f_DC_A3_index),'--k','linewidth',1)
yline(k_DC_S0(f_DC_S0_index),'--k','linewidth',1)
yline(k_DC_S1(f_DC_S1_index),'--k','linewidth',1)
yline(k_DC_S2(f_DC_S2_index),'--k','linewidth',1)
yline(k_DC_S3(f_DC_S3_index),'--k','linewidth',1)
yline(k_DC_SH0(f_DC_SH0_index),'--k','linewidth',1)
if plotAllSHModes == 1
    yline(k_DC_Ap0(f_DC_Ap0_index),'--k','linewidth',1)
    yline(k_DC_Sp1(f_DC_Sp1_index),'--k','linewidth',1)
    yline(k_DC_Ap1(f_DC_Ap1_index),'--k','linewidth',1)
    yline(k_DC_Sp2(f_DC_Sp2_index),'--k','linewidth',1)
    yline(k_DC_Ap2(f_DC_Ap2_index),'--k','linewidth',1)
    yline(k_DC_Sp3(f_DC_Sp3_index),'--k','linewidth',1)
end

nexttile
% subplot(1,2,2)
plot(abs(dataMatrix_FFT2(:,f_index)),1e-3*2*pi*k,'k','linewidth',2)
% plot(abs(dataMatrix_FFT2(100,:)),f*1e-3,'k','linewidth',2)
yline(k_DC_A0(f_DC_A0_index),'--k','linewidth',1)
yline(k_DC_A1(f_DC_A1_index),'--k','linewidth',1)
yline(k_DC_A2(f_DC_A2_index),'--k','linewidth',1)
yline(k_DC_A3(f_DC_A3_index),'--k','linewidth',1)
yline(k_DC_S0(f_DC_S0_index),'--k','linewidth',1)
yline(k_DC_S1(f_DC_S1_index),'--k','linewidth',1)
yline(k_DC_S2(f_DC_S2_index),'--k','linewidth',1)
yline(k_DC_S3(f_DC_S3_index),'--k','linewidth',1)
yline(k_DC_SH0(f_DC_SH0_index),'--k','linewidth',1)
if plotAllSHModes == 1
    yline(k_DC_Ap0(f_DC_Ap0_index),'--k','linewidth',1)
    yline(k_DC_Sp1(f_DC_Sp1_index),'--k','linewidth',1)
    yline(k_DC_Ap1(f_DC_Ap1_index),'--k','linewidth',1)
    yline(k_DC_Sp2(f_DC_Sp2_index),'--k','linewidth',1)
    yline(k_DC_Ap2(f_DC_Ap2_index),'--k','linewidth',1)
    yline(k_DC_Sp3(f_DC_Sp3_index),'--k','linewidth',1)
end
if cutPlot == 1
    % ylim([0 1e-3*2*pi*k(end)])
    ylim(k_LIM)
    % ylim([0 1e-3*f(end)])
else
    axis tight
end
xlim([0 1.05])
axis square
set(gca,'FontSize',28,'FontName','Times New Roman')
xlabel('Normalized |{\itFFT_2}|','FontSize',28,'FontName','Times New Roman')  ;
% ylabel([YLABEL,'[{\itrad/mm}]'],'FontSize',28,'FontName','Times New Roman');
yticks([])
set(gca,'TickDir','out')
set(gca,'TickLength',[0.008 0.008])

title(t,T,'FontSize',28,'FontName','Times New Roman','FontWeight','bold')

% figure(2)
% surf(k,f*1e-3,abs(dataMatrix_FFTn'));
% % shading flat
% shading interp;
% grid off
% view(2)
% axis tight
% set(gca,'FontSize',18,'FontName','Times New Roman')
% xlabel([YLABEL,'[{\it1/mm}]']','FontSize',18,'FontName','Times New Roman');
% ylabel('Frequency [{\itkHz}]','FontSize',18,'FontName','Times New Roman')  ;
% set(gca,'TickDir','out')
% set(gca,'TickLength',[0.008 0.008])
