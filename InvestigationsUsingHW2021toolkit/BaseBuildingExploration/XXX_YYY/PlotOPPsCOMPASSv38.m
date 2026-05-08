%% MAPS SCRIPT TO PLOT OPPS FROM CORE COMPASS AND COMPASSv38
% This script plots either a) OPPs from COMPASSv38 or b) OPPs from
% coreCOMPASS and COMPASSv38 on the same chart.
%
% This version: 25/03/2025
% Author(s): Jack Page

clear 
close all
clc

% Load and set paths
restoredefaultpath;
addpath(genpath(['\\ma\data\Div4\MDT\MAPS\LatestBranch']));
addpath(genpath(['\\ma\data\DIV1\STRATEGYTEAM\POLICYANALYSIS\','Toolkit']));
addpath(genpath('Functions'));

% Load Bank of England colours
[BoE_darkblue,BoE_blue,BoE_lightblue,BoE_skyblue,BoE_lightblue2,...
    BoE_crimson,BoE_gray2,BoE_gray,BoE_gold,BoE_green,BoE_pink,DarkGreen,...
    DarkPurple,LightPurple,DarkOrchid,MedOrchid,Turquoise,DarkOrange,...
    Orange,Plum,ppt] = define_colours();

%% SET OPTIONS
% Saving options
saveFigure            = false;                                      
saveFolderName        = 'Figures\';
saveFigureName        = 'XXX_YYY_OPPS';                                  % XXX = Forecast round, YYY = Run (e.g. F25), ZZZ = Smoothing (e.g. sm50)
saveFigureNameWithExt = [saveFolderName,saveFigureName];

% Charting options
obsVarsToPlot         = {'picannualPlus2';'adhocygap';'rgawqe'};
H_plot                = 17;
H_past                = 4;
standardH             = 13;
titleEntries          = {'Annual CPI inflation' 'Output gap' 'Policy Rate'};
forecastEndDate       = '2028-03-31';
twoYearDate           = '2027-03-31';
yLimPic               = [1,4];
yTickPic              = [1:0.5:4];
yLimYgap              = [-2,1];
yTickYgap             = [-2:0.5:1];
yLimRga               = [2,6];
yTickRga              = [2:1:6];

% Folder containing current forecast and standard OPPs
optPolFolder = ['N:\DIV1\STRATEGYTEAM\POLICYANALYSIS\2025_1_Feb\'...
    'Standard OPPs using SSVAR extension\F25_Draft2'];

% Folder containing COMPASSv38 OPPs
optPolFolderCv38 = ['N:\DIV1\STRATEGYTEAM\POLICYANALYSIS\2025_2_May\'...
    'COMPASSv38 OPPs\F25_Draft2'];

% Mat files containing current forecast and OPPs
projectionsToPlot = {...
    [optPolFolder,'\Data\SS-VARC_Data_Baseline.mat'];...
    [optPolFolder,'\Results\F25_Draft2\OPP_VARCBase_dr50_v0\PolicyAnalysisOutput.mat'];...
    [optPolFolderCv38,'\Results\F25_Draft2_COMPASSv38\OPP_VARCBase_dr50_v0\PolicyAnalysisOutput.mat'];...
    };

% Projection details, n.b. size must be the same as projectionsToPlot
isOPP     = [0; 1; 1];
isCOMPASS = [0; 0; 1];
lambdaMat = [nan; 0.25; 0.25];
addSwathe = [0; 0; 1];

% Legend names
legendNames = {...
    'F25 Draft2 Forecast';...
    'F25 Draft2 OPP (\lambda=0.25, sm=50)';...
    'F25 Draft2 COMPASSv38 OPP (\lambda=0.25, sm=50)';...
    };

% Line and swathe colours
lineColours   = {'k';'r';BoE_blue};
swatheColours = {'k';'r';BoE_blue};

%% CHECK THAT INPUTS ARE CONFORMABLE
nProjectionsToPlot = size(projectionsToPlot,1);
if length(isOPP) ~= nProjectionsToPlot ||...
    length(addSwathe) ~= nProjectionsToPlot ||...
    length(legendNames) ~= nProjectionsToPlot ||...
    length(lineColours) ~= nProjectionsToPlot ||...
    length(swatheColours) ~= nProjectionsToPlot ||...
    length(isCOMPASS) ~= nProjectionsToPlot
error(['One or more input sizes is not consistent with the number '...
       'of projections to plot'])
end

%% LOAD FORECAST AND OPP STRUCTURES
projectionCell = cell(nProjectionsToPlot,4);
for iProj = 1:nProjectionsToPlot
    iProjLoad = load(projectionsToPlot{iProj,1});
    
    % Take dates and model from baseline projection
    if iProj == 1
        baseInfo  = iProjLoad.BaseRunInfo;
        plotDates = [baseInfo.BaseRunDates.past(1,end-H_past+1:end)...
                     baseInfo.BaseRunDates.forecast(1,1:H_plot)];
        Model     = baseInfo.Model;
    end
    
    % Take separate model from COMPASS projection if it exists
    if isCOMPASS(iProj,1)
        ModelAlt  = iProjLoad.PolicyAnalysisOutput.Model;
    end
    
    % If projection is an OPP, unpack the different lambdas
    if isOPP(iProj,1)
        if ~isfield(iProjLoad,'PolicyAnalysisOutput')
            error(['Projection ',num2str(iProj),' does not have a '...
                   'PolicyAnalysisOutput field'])
        end
        projectionCell{iProj,1} = iProjLoad.PolicyAnalysisOutput.DISCRETION(1).NewRunData;
        projectionCell{iProj,2} = iProjLoad.PolicyAnalysisOutput.DISCRETION(2).NewRunData;
        projectionCell{iProj,3} = iProjLoad.PolicyAnalysisOutput.DISCRETION(3).NewRunData;
        projectionCell{iProj,4} = iProjLoad.PolicyAnalysisOutput.DISCRETION(4).NewRunData;
        
    % If projection is not an OPP, it is a forecast
    else
        if ~isfield(iProjLoad,'BaseRunData')
            error(['Projection ',num2str(iProj),' does not have a '...
                   'BaseRunData field'])
        end
        projectionCell{iProj,1} = iProjLoad.BaseRunData;
    end 
end

%% CREATE CHARTS
% OpenGL for better rendering
opengl software

% Number of variables to plot
nObsVarsToPlot = size(obsVarsToPlot,1);

% Create variables for x-axis
xValues        = 1:(H_past+H_plot);
plotQtrs       = cellstr(datestr(plotDates,'QQ'));
plotYears      = cellstr(datestr(plotDates,'YY'));

% Format quarters and years
for i = 1:length(plotDates)
    if mod(H_past+1-i,4)
        plotQtrs{i}  = '';
        plotYears{i} = '';
    else
        plotYears{i} = strcat('''',plotYears{i});
    end
end

% Create figure handle and legend
figHandle      = figure('Units','Normalized','Position',[0 0 0.75 0.25]);
legendCompiled = cell(0,1);

% Plot series
for iObsVarToPlot = 1:nObsVarsToPlot
    
    % Specify subplot for given series
    subplot(1,3,iObsVarToPlot)
    
    % Loop through projections and repeat the base so it sits on top
    for iProj = [1:nProjectionsToPlot,1]
        
        % If projection is not in COMPASS...
        if ~isCOMPASS(iProj,1)
            % Obtain model and variable info pertaining to the projection
            variableInfo = lookup_LSS_mnemonic_type_and_position(...
                Model,obsVarsToPlot);
            % Extract variable type and index
            iVarType      = variableInfo{iObsVarToPlot,2};
            iVarToPlotInd = variableInfo{iObsVarToPlot,3};
        % If projection is in COMAPSS...
        else
            % Obtain model and variable info pertaining to the projection
            variableInfo = lookup_LSS_mnemonic_type_and_position(...
                ModelAlt,obsVarsToPlot);
            % Extract variable type and index
            iVarType      = variableInfo{iObsVarToPlot,2};
            iVarToPlotInd = variableInfo{iObsVarToPlot,3};            
        end
        
        % Unpack the series
        iSeriesToChart = unpack_projection_series_to_chart(...
            projectionCell(iProj,:),...
            isOPP(iProj,1),...
            lambdaMat(iProj,1),...
            addSwathe(iProj,1),...
            0,H_plot,H_past,standardH,iVarType,iVarToPlotInd);
        
        % Create index for swathes
        iSwathesToDate = 0;
        if iProj == 1
           iProjHVec = iProj;
        else
            iProjHVec = iProjHVec+1;
        end
        
        % Reconstruct the legend if swathes have been requested
        if iObsVarToPlot == 1
            legendCompiled = [legendCompiled; legendNames(iProj,:)];
        end
        
        % Plot the series if it is an OPP
        if isOPP(iProj,1)
            % Plot the OPP and swathe if requested
            if addSwathe(iProj,1)
                % Set up swathe
                xFill          = [xValues(1,H_past:H_past+H_plot),...
                                  fliplr(xValues(1,H_past:H_past+H_plot))];
                iMax           = iSeriesToChart{1,2};
                iMin           = iSeriesToChart{1,3};
                yFill          = [iMin(1,H_past:H_past+H_plot),...
                                  fliplr(iMax(1,H_past:H_past+H_plot))];
                iProjHVec      = iProjHVec+1;
                iSwathesToDate = iSwathesToDate+1;
                % Plot swathe
                hVec(iProjHVec) = ...
                    fill(xFill,yFill,swatheColours{iProj,1},...
                         'EdgeColor','None','FaceAlpha',0.2); hold on
                % Plot OPP     
                hVec(iProjHVec-1) = ...
                    plot(xValues,iSeriesToChart{1,1},'color',...
                    lineColours{iProj,1},'lineWidth',1,'lineStyle',...
                    '--'); hold on
                % Add swathe to legend
                if iObsVarToPlot == 1
                    legendCompiled = [legendCompiled;...
                        'OPP swathe (\lambda=0.1 to \lambda=0.5)'];
                end
            % Plot the OPP if swathe not requested
            else
                hVec(iProjHVec) = ...
                    plot(xValues,iSeriesToChart{1,1},'color',...
                         lineColours{iProj,1},'lineWidth',1,'lineStyle',...
                         '--'); hold on
            end
        % Plot the series if it is a forecast    
        else
            hVec(iProjHVec) = ...
                plot(xValues,iSeriesToChart{1,2},'color',...
                     lineColours{iProj,1},'lineWidth',1,'lineStyle',...
                     '-'); hold on
                 plot(xValues,iSeriesToChart{1,3},'color',...
                     lineColours{iProj,1},'lineWidth',1,'lineStyle',...
                     '-'); hold on
        end
    end
    
    % Add quarters to the x-axis
    axisHandle = get(figHandle,'CurrentAxes');
    set(axisHandle,'xTick',[1:1:(H_past+H_plot)]);
    set(axisHandle,'xTickLabel',plotQtrs,'FontSize',12);
    set(axisHandle,'xLim',[1,H_past+H_plot]);
    
    % Add years to the x-axis
    verticalOffset   = 0.11;
    horizontalOffset = 0.03;
    for xx = 1:length(plotYears)
        text((xValues(xx)-1)/max(xValues-1)-horizontalOffset,...
              -verticalOffset,plotYears{xx},'Units','Normalized',...
              'FontSize',10)
    end
    
    % Formatting of the y-axis
    if strcmp(variableInfo{iObsVarToPlot,1},'picannualPlus2')
        set(axisHandle,'YLim',yLimPic,'YTick',yTickPic);
        ytickformat('%.1f');
    elseif strcmp(variableInfo{iObsVarToPlot,1},'adhocygap')
        set(axisHandle,'YLim',yLimYgap,'YTick',yTickYgap);
        ytickformat('%.1f');
    elseif strcmp(variableInfo{iObsVarToPlot,1},'rgawqe')
        set(axisHandle,'YLim',yLimRga,'YTick',yTickRga);
        ytickformat('%.1f');
    end
    
    % Add horizontal reference lines 
    checkAxes = axis;
    % Output gap = 0, Bank Rate = 0
    if checkAxes(3)<0 && checkAxes(4)>0
        plot(xValues,0*plotDates,'k','linestyle','-','linewidth',0.5);
    end
    % Inflation = 2
    if strcmp(variableInfo{iObsVarToPlot,1},'picannualPlus2')
        if checkAxes(3)<2 && checkAxes(4)>2
            plot(xValues,2*ones(length(xValues),1),...
                'LineStyle',':','LineWidth',1,'Color','k','LineWidth',0.5);
        end
    end
    
    % Formatting of the title
    title(titleEntries{1,iObsVarToPlot},...
        'FontSize',14,'FontWeight','normal');
    
    % Add vertical reference lines
    currentAxLim = axis;
    % Start of forecast
    plot([xValues(H_past) xValues(H_past)],...
         [currentAxLim(3) currentAxLim(4)],'k');
    % Two-year point
    xxTwoYear = find(plotDates==datenum(twoYearDate));
    plot([xValues(xxTwoYear) xValues(xxTwoYear)],...
         [currentAxLim(3) currentAxLim(4)],'k');
    % End point
    xxEnd = find(plotDates==datenum(forecastEndDate));
    plot([xValues(xxEnd) xValues(xxEnd)],...
         [currentAxLim(3) currentAxLim(4)],'k');
     
end

%% CREATE LEGEND
legendEntries = legendCompiled;
lh            = legend(hVec,legendEntries,'Location','SouthWest',...
                       'box','on','EdgeColor','none','Fontsize',8);

%% SAVE OUT
set(figHandle,'PaperUnits','centimeters','PaperSize',[35 11]);
set(figHandle,'PaperPosition',[-1.5 0 38 10]);
if saveFigure
    print(figHandle,'-dpdf','-r600',saveFigureNameWithExt);
    print(figHandle,'-dpng','-r800',saveFigureNameWithExt);
end
                   