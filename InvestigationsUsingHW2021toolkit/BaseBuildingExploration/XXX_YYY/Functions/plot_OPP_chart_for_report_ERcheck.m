
function figHandles = plot_OPP_chart_for_report_ERcheck(...
    forecastEndStalkDate, twoYearsStalkDate, currentBaseRun, basesToPlot,...
    OPPsToPlot, basesQuarterOffset, OPPsQuarterOffset, legendNames, Model);
%% CHARTING

% Number of series
% nLegendNames = size(legendNames,1);

% Colours of chart lines
basesPlotStyle = {'k','c','b'};
OPPsPlotStyle = {'r','g','m','b'};

obsVarsToPlot = {'picannualPlus2';'adhocygap';'rgawqe';'eer'};
nObsVarsToPlot = size(obsVarsToPlot,1);
H_plot = 21;
H_past = 4;
standardH = 13;
dashedH = H_plot-standardH;

% These are used for plotting previous round on same chart as current round
% to match the quarters
H_plot1 = H_plot+1;
H_past1 = H_past-1;

xvalues = 1:(H_past+H_plot);
plotDates = [currentBaseRun.BaseRunInfo.BaseRunDates.past(1,end-H_past+1:end) currentBaseRun.BaseRunInfo.BaseRunDates.forecast(1,1:H_plot)];
plotQtrs  = cellstr(datestr(plotDates,'QQ'));
plotYears = cellstr(datestr(plotDates,'YY'));
for i = 1:length(plotDates)
    if mod(H_past+1-i,4)
        plotQtrs{i} = '';
        plotYears{i} = '';
    else
        plotYears{i} = strcat('''',plotYears{i});
    end;
end;

variableInfo = lookup_LSS_mnemonic_type_and_position(Model,obsVarsToPlot);

figHandles = zeros(1,1);
figHandles(1) = figure('renderer','opengl');

%% Loop over variables to plot (e.g. inflation, output gap and rate)

for iObsVarToPlot = 1:nObsVarsToPlot
    h_sp{iObsVarToPlot} = subplot(3,2,iObsVarToPlot);
    iVarType = variableInfo{iObsVarToPlot,2};
    iVarToPlotInd = variableInfo{iObsVarToPlot,3};
     
    % Plot current round OPP
    
    nOPPsToPlot = size(OPPsToPlot,1);
    nBasesToPlot = size(basesToPlot,1);   
    
    % Loop over OPPs to plot
    
%% PLOT OPPs
    
    for iOPPsToPlot = 1:nOPPsToPlot
     % Work out plotting horizons
        H_plotWithOPPsOffset = H_plot+OPPsQuarterOffset(iOPPsToPlot,1);
        H_pastWithOPPsOffset = H_past-OPPsQuarterOffset(iOPPsToPlot,1);
                % load series to plot
        ODRunData = OPPsToPlot{iOPPsToPlot,1};
        chartSeries{nBasesToPlot+iOPPsToPlot,1} = [...
            ODRunData.Past.(iVarType)(iVarToPlotInd,...
            end-H_pastWithOPPsOffset+1:end) ODRunData.Forecast.(iVarType)(...
            iVarToPlotInd,1:H_plotWithOPPsOffset)];
        % Plot series
        OPPsLines = plot(xvalues, chartSeries{nBasesToPlot+iOPPsToPlot,1},...
            OPPsPlotStyle{iOPPsToPlot}, 'lineWidth',1,'lineStyle','-');
        hold on
        
    end
    
    %% PLOT BASES
    
    for iBasesToPlot = 1:nBasesToPlot
        
        % Work out plotting horizons
        H_plotWithBasesOffset = H_plot+basesQuarterOffset(iBasesToPlot,1);
        H_pastWithBasesOffset = H_past-basesQuarterOffset(iBasesToPlot,1);
        dashedHwithOffset = dashedH+basesQuarterOffset(iBasesToPlot,1);
        
        % load series to plot
        BaseRunData = basesToPlot{iBasesToPlot,1};
        chartSeries{iBasesToPlot,1} = [BaseRunData.Past.(iVarType)(...
            iVarToPlotInd,end-H_pastWithBasesOffset+1:end) BaseRunData.Forecast.(...
            iVarType)(iVarToPlotInd,1:H_plotWithBasesOffset)];
        
        % Plot lines with no policy response as solid lines until the end
        % of the forecast horizon and then as dashed lines
        
        % Overwrite end of solid line with NaNs
        baseline_pre = chartSeries{iBasesToPlot,1};
        baseline_pre(H_pastWithBasesOffset+standardH+1:end) = ...
            nan(1,dashedHwithOffset);
        
        % Overwrite start of dashed line with NaNs (leaving one extra
        % quarter so solid and dashed overlap)
        baseline_post = chartSeries{iBasesToPlot,1};
        baseline_post(1:H_pastWithBasesOffset+standardH-1) = ...
            nan(1,H_pastWithBasesOffset+standardH-1);
        
        chartLines = plot(xvalues,baseline_pre,basesPlotStyle{iBasesToPlot},...
            'lineWidth',1,'lineStyle','-'); hold on
        plot(xvalues,baseline_post,basesPlotStyle{iBasesToPlot},...
            'lineWidth',1,'lineStyle','-.'); hold on
                              
    end
    
%% Chart formatting

   %Formatting of the x-axis
   AxisHandle = get(figHandles,'CurrentAxes');
   set(AxisHandle,'xTick', [1:1:(H_past+H_plot)]);
   set(AxisHandle,'xTickLabel',plotQtrs,'FontSize',12);
   set(AxisHandle,'xLim', [1,H_past+H_plot]);
    
    
    %Add the years below the quarters on the x-axis
    % You will have to adjust the offset based on the size of figure
    VerticalOffset   = 0.19;
    HorizontalOffset = 0.04;
    for xx = 1:length(plotYears)
        text((xvalues(xx)-1)/max(xvalues-1) - HorizontalOffset,...
            -VerticalOffset, plotYears{xx},'Units','Normalized','FontSize',12)
        
    end;
   
    %Formatting of the y-axis
    if strcmp( variableInfo{iObsVarToPlot,1}, 'rgawqe' )
        set(AxisHandle,'YLim', [-0.5, 2],'YTick',[-0.5:0.5:2]) ;
        ytickformat('%.2f')
    elseif strcmp( variableInfo{iObsVarToPlot,1}, 'adhocygap' )
        set(AxisHandle,'YLim', [-1, 2],'YTick',[-1:0.5:2]);
        ytickformat('%.1f')
    elseif strcmp( variableInfo{iObsVarToPlot,1}, 'picannualPlus2' )
        set(AxisHandle,'YLim', [1, 3],'YTick',[1:0.5:3]);      
        ytickformat('%.1f')
    end;
    
        
    % Adds zero line if chart line crosses zero at any point
    checkAxes = axis;
    
    if checkAxes(3)<0 && checkAxes(4)>0
        plot(xvalues,0*plotDates,'k','linestyle','-','linewidth',0.5);
    end;
    
    
    % Check whether inflation is the variable being plotted
    if strcmp( variableInfo{iObsVarToPlot,1}, 'picannualPlus2' )
        if checkAxes(3)<2 && checkAxes(4)>2
            plot(xvalues,2*ones(length(xvalues),1), ...
                'LineStyle',':', 'LineWidth',1, 'Color', 'k','LineWidth',0.5);
        end
    end;
    
 
    % Title for chart
    titleEntries = {...
        'Annual CPI inflation'
         'Output gap'
            'Policy rate'
            'Exchange rate'
           };
    
      title(titleEntries{iObsVarToPlot},'FontSize',14,'FontWeight','normal');
    
      
    %Add vertical lines to chart
    currentAxLim = axis;
    xx_FESD=find(plotDates==datenum(forecastEndStalkDate));
    xx_TY=find(plotDates== datenum(twoYearsStalkDate));
    plot([xvalues(H_past) xvalues(H_past)],[currentAxLim(3) currentAxLim(4)],'k');
    plot([xvalues(xx_FESD) xvalues(xx_FESD)], [currentAxLim(3) currentAxLim(4)],'k');
    plot([xvalues(xx_TY) xvalues(xx_TY)], [currentAxLim(3) currentAxLim(4)],'k');
 
   
end


%% LEGEND

% This adds an invisible fourth chart, just for the legend
 hAxis = subplot(3,2,5);

for iBasesToPlot = 1:nBasesToPlot
    chartLines = plot(NaN, NaN, basesPlotStyle{iBasesToPlot});
    hold on
    legendEntries{iBasesToPlot} = legendNames{iBasesToPlot};
end

for iOPPstoPlot = 1:nOPPsToPlot
    chartLines = plot(NaN, NaN, OPPsPlotStyle{iOPPstoPlot});
    hold on
    legendEntries{nBasesToPlot+iOPPstoPlot} = ...
        legendNames{nBasesToPlot+iOPPstoPlot};
end
 
legend(hAxis, legendEntries,'Location','West','FontSize',14);
set(gca, 'visible', 'off');

% Adapt this code for a common legend if there's time

% legend(hAxis, legendEntries,'Location','West','FontSize',14);
% set(gca, 'visible', 'off');
% 
% hL = subplot(2,2,3.5);
% poshL = get(hL,'position');     % Getting its position
% 
% lgd = legend(hL,[h1;h2;h3;h4],'RandomPlot1','RandomPlot2','RandomPlot3','RandomPlot4');
% set(lgd,'position',poshL);      % Adjusting legend's position
% axis(hL,'off');  

end
