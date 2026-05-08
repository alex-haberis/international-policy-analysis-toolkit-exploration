% Function to decompose the difference between the OPP and the market curve
% into contributions from inflation gaps and output gaps. The contributions
% only sum to the overall OPP when there is no weight on smoothing.  We
% pick a low smoothing (e.g. 0.1) to make them nearly add up, but to avoid
% wild swings in the OPP. 

% Author: Olga Maizels
% Date: November 2019

function figHandles = decompose_OPP_into_inflation_and_OG(Model,...
    currentBaseRunData, currentBaseRun, ODinfo, plotDateStrs)

% Plotting horizon
H_plot = 21;

H = size(currentBaseRunData.Forecast.modelVariables,2);
[YtildeMnems,zMnems,xMnems] = unpack_model(Model,{'YtildeMnems',...
    'zMnems','xMnems'});
rgaInd = lookup_index_numbers_in_string_array(YtildeMnems,'rgawqe');
% picPlus2Ind = lookup_index_numbers_in_string_array(YtildeMnems,'picannualPlus2');
% etarInd = lookup_index_numbers_in_string_array(zMnems,'etar');
picInd = lookup_index_numbers_in_string_array(xMnems,'picannual');
ygapInd = lookup_index_numbers_in_string_array(xMnems,'ygap');


%% Impose changes in inflation and output gap

% Unpack inflation, output gap and Bank Rate in original base
inflationBase = currentBaseRunData.Forecast.modelVariables(picInd,:);
outputGapBase = currentBaseRunData.Forecast.modelVariables(ygapInd,:);
BankRateBase = currentBaseRunData.Forecast.rawObservables(rgaInd,:);

% Specify paths for inflation and output gap at target to fix to
negativeInflationOnly = min(inflationBase,0);
positiveInflationOnly = max(inflationBase,0);

negativeOutputGapOnly = min(outputGapBase,0);
positiveOutputGapOnly = max(outputGapBase,0);

inflationAtZero = zeros(1,H);
outputGapAtZero = zeros(1,H);

%% Inflation judgements
% Impose judgement that where inflation is above target, it is set to target
% but keep forecast paths for output gap and Bank Rate
negativeInflationJudgements.AnticipatedFixes.modelVariables = {...
    'picannual' negativeInflationOnly;...
    'ygap' outputGapAtZero};

negativeInflationJudgements.AnticipatedFixes.rawObservables = {...
    'rgawqe' BankRateBase};

negativeInflationJudgements.AnticipatedFixes.shockUsages = {...
    'etar' ones(1,H);...
    'etab' ones(1,H);...
    'etamuz' ones(1,H)};

UpdatedBaseInflationNegative = impose_judgement_using_LSS_model(Model,...
    currentBaseRunData,negativeInflationJudgements);

% Impose judgement that where inflation is below target, it is set to target
% but keep forecast paths for output gap and Bank Rate
positiveInflationJudgements.AnticipatedFixes.modelVariables = {...
    'picannual' positiveInflationOnly;...
    'ygap' outputGapAtZero};

positiveInflationJudgements.AnticipatedFixes.rawObservables = {...
    'rgawqe' BankRateBase};

positiveInflationJudgements.AnticipatedFixes.shockUsages = {...
    'etar' ones(1,H);...
    'etab' ones(1,H);...
    'etamuz' ones(1,H)};

UpdatedBaseInflationPositive = impose_judgement_using_LSS_model(Model,...
    currentBaseRunData,positiveInflationJudgements);

%% Output gap judgements

% Impose judgement that where output gap is above target, it is set to target
% but keep forecast paths for inflation and Bank Rate
negativeOutputGapJudgements.AnticipatedFixes.modelVariables = {...
    'picannual' inflationAtZero;...
    'ygap' negativeOutputGapOnly};

negativeOutputGapJudgements.AnticipatedFixes.rawObservables = {...
    'rgawqe' BankRateBase};

negativeOutputGapJudgements.AnticipatedFixes.shockUsages = {...
    'etar' ones(1,H);...
    'etab' ones(1,H);...
    'etamuz' ones(1,H)};

UpdatedBaseOutputGapNegative = impose_judgement_using_LSS_model(Model,...
    currentBaseRunData,negativeOutputGapJudgements);

% Impose judgement that where output gap is below target, it is set to target
% but keep forecast paths for inflation and Bank Rate
positiveOutputGapJudgements.AnticipatedFixes.modelVariables = {...
    'picannual' inflationAtZero;...
    'ygap' positiveOutputGapOnly};

positiveOutputGapJudgements.AnticipatedFixes.rawObservables = {...
    'rgawqe' BankRateBase};

positiveOutputGapJudgements.AnticipatedFixes.shockUsages = {...
    'etar' ones(1,H);...
    'etab' ones(1,H);...
    'etamuz' ones(1,H)};

UpdatedBaseOutputGapPositive = impose_judgement_using_LSS_model(Model,...
    currentBaseRunData,positiveOutputGapJudgements);

%% Run OPPs

% Run OPP around baseline base
decompOPPbaseline = execute_ODPP_forecast_run(Model,currentBaseRunData,...
    ODinfo);

% Run OPP around updated inflation base (positive)
OPPinflationNegative = execute_ODPP_forecast_run(Model,...
    UpdatedBaseInflationNegative,ODinfo);

% Run OPP around updated inflation base (negative)
OPPinflationPositive = execute_ODPP_forecast_run(Model,...
    UpdatedBaseInflationPositive,ODinfo);

% Run OPP around updated output gap base (positive)
OPPoutputGapNegative = execute_ODPP_forecast_run(Model,...
    UpdatedBaseOutputGapNegative,ODinfo);

% Run OPP around updated output gap base (negative)
OPPoutputGapPositive = execute_ODPP_forecast_run(Model,...
    UpdatedBaseOutputGapPositive,ODinfo);

%% Plot results

obsVarsToPlot = {'picannualPlus2';'adhocygap';'rgawqe'};
titleEntries = {...
    'Annual CPI inflation'
    'Output gap'
    'Bank Rate'
    };

legendStrs = {'Contribution of negative inflation gap';...
    'Contribution of negative output gap';...
    'Contribution of positive inflation gap';...
    'Contribution of positive output gap'};

variableInfo = lookup_LSS_mnemonic_type_and_position(Model,obsVarsToPlot);
nObsVarsToPlot = size(obsVarsToPlot,1);
plotDates = currentBaseRun.BaseRunInfo.BaseRunDates.forecast(1,1:H_plot);
plotOptions.xAxisDateFormat = 'yyyy';
plotOptions.includeAggregateLine = true;
plotOptions.showLegend = false; 
plotDateInds = [1, 5, 9, 13, 17, 21];

figHandles = zeros(1,1);
figHandles(1) = figure('renderer','opengl');

for iObsVarToPlot = 1:nObsVarsToPlot
    subplot(2,2,iObsVarToPlot)
    iVarType = variableInfo{iObsVarToPlot,2};
    iVarToPlotInd = variableInfo{iObsVarToPlot,3};
    iTitle = titleEntries{iObsVarToPlot};
       
    % Bases
    baselineForecast = currentBaseRunData.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    negativeInflationForecast = UpdatedBaseInflationNegative.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    positiveInflationForecast = UpdatedBaseInflationPositive.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    negativeOutputGapForecast = UpdatedBaseOutputGapNegative.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    positiveOutputGapForecast = UpdatedBaseOutputGapPositive.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    
    % OPPs
    baselineOPPline = decompOPPbaseline.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    negativeInflationOPPline = OPPinflationNegative.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    positiveInflationOPPline = OPPinflationPositive.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    negativeOutputGapOPPline = OPPoutputGapNegative.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    positiveOutputGapOPPline = OPPoutputGapPositive.Forecast.(iVarType)(iVarToPlotInd,1:H_plot);
    

% 2017 new bar plot script version
    barPlotData = [negativeInflationOPPline - negativeInflationForecast;...
        negativeOutputGapOPPline - negativeOutputGapForecast;...
        positiveInflationOPPline - positiveInflationForecast;...
        positiveOutputGapOPPline - positiveOutputGapForecast];
    
%     OPPlineData = baselineOPPline - baselineForecast;
      
colourMap = [0 0 255;... % blue
        0 191 255;... % light blue
        255 0 0;... % red
        243, 156, 18]/255; % orange
    %     220 220 220]/255; % grey

    MAPS_bar_plot_postMatlab2017(barPlotData,legendStrs,plotDates,iTitle,plotOptions,colourMap); hold on

    title(titleEntries{iObsVarToPlot,1},'FontSize',14,'FontWeight','normal');
    
    if iObsVarToPlot<3
        legend OFF
    end
    xlim([plotDates(1)-45,plotDates(end)+45])
    
    AxisHandle = get(figHandles,'CurrentAxes');
    % Set x axis limits automatically
    [yaxisMax,yaxisMin] = find_yaxis_limits_for_OPP_report(baselineOPPline-...
        baselineForecast);
    set(AxisHandle,'YLim',[yaxisMin, yaxisMax],'YTick',yaxisMin:1:yaxisMax)
    ytickformat('%.1f')
    set(AxisHandle,'XTick',...
        plotDates(plotDateInds));
    set(AxisHandle,'xTickLabel',plotDateStrs,'FontSize',10);
    
    ylabel('pp');
    
end

%% LEGEND

% This adds an invisible fourth chart, just for the legend
hAxis = subplot(2,2,4);

for iBasesToPlot = 1:4
    chartLines = bar(nan(1,10), nan(10,4),'stacked'); hold on
    chartLines(1).FaceColor = [0 0 255]/255;
    chartLines(2).FaceColor = [0 191 255]/255;
    chartLines(3).FaceColor = [255 0 0]/255;
    chartLines(4).FaceColor = [243, 156, 18]/255;
    
    legendEntries{iBasesToPlot} = legendStrs{iBasesToPlot};
    
end

legend(hAxis, legendEntries,'Location','West','FontSize',14);
set(gca, 'visible', 'off');

end