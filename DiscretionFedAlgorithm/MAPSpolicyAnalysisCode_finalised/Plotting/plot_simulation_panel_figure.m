function [figHandles,axisHandles] = plot_simulation_panel_figure(Model,...
    PolicyAnalysisOutput,PlotInputs,DisplayOptions)
% This figure plots panel figures for alternative policy simulations.
%
% INPUTS:
%   -> Model: MAPS LSS model structure.
%   -> PolicyAnalysisOutput: structure array containing information about
%       the alternative policy experiments and the alternative projections.
%   -> PlotInputs: input structure for plots. For more info see notes in
%       create_plot_options_structure.
%   -> DisplayOptions: plot display format structure. For more info see 
%       notes in create_plot_options_structure.
%
% OUTPUTS:
%   -> figHandles: vector of figure handles generated within this function
%   -> axisHandles: vector of axis handles generated within this function,
%       corresponding to the entries in dataToChartByRow
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% PLOT INPUTS
varsToPlot          = PlotInputs.varsToPlot;
PlotHorizon         = PlotInputs.PlotHorizon;
if isfield(PlotInputs,'titleNamesOption')
    titleNamesOption = PlotInputs.titleNamesOption;
else
    titleNamesOption = 'useMnems';
end
if isfield(PlotInputs,'legendNamesOption')
    legendNamesOption = PlotInputs.legendNamesOption;
    includeLegend = true;
else
    includeLegend = false;
end

%% NUMBER OF SIMULATIONS
if isfield(PolicyAnalysisOutput,'COMMITMENT')
    nCommSims = size(PolicyAnalysisOutput.COMMITMENT,1);
else
    nCommSims = 0;
end
if isfield(PolicyAnalysisOutput,'EXOGENOUS_PATH')
    nExoSims = size(PolicyAnalysisOutput.EXOGENOUS_PATH,1);
else
    nExoSims = 0;
end
nSims = nCommSims+nExoSims;
baselineFlag = 0;

%% CREATE DATA TO PLOT STRUCTURE BY SIM
if PlotInputs.plotBaseline
    baselineFlag = 1;
    nSims = nSims+baselineFlag;
    [dataToPlot,altPolProjectionName,xAxisLabels] = ...
        create_data_to_plot_structure_by_sim(1,Model,...
        PolicyAnalysisOutput.BASELINE,varsToPlot,PlotHorizon,...
        'BASELINE');
    DataToPlot.Simulation(1,1).dataToPlot = dataToPlot;
    DataToPlot.Simulation(1,1).simName = altPolProjectionName;
    DataToPlot.Simulation(1,1).xAxisLabels = xAxisLabels;
end
if nCommSims>0
    for iCommSim = 1:nCommSims
        [dataToPlot,altPolProjectionName,xAxisLabels] = ...
            create_data_to_plot_structure_by_sim(iCommSim,Model,...
            PolicyAnalysisOutput.COMMITMENT,varsToPlot,PlotHorizon,...
            'COMMITMENT');
        DataToPlot.Simulation(iCommSim+baselineFlag,1).dataToPlot = ...
            dataToPlot;
        DataToPlot.Simulation(iCommSim+baselineFlag,1).simName = ...
            altPolProjectionName;
        DataToPlot.Simulation(iCommSim+baselineFlag,1).xAxisLabels = ...
            xAxisLabels;

    end
end
if nExoSims >0
    for iExoSim = 1:nExoSims
        [dataToPlot,altPolProjectionName,xAxisLabels] = ...
            create_data_to_plot_structure_by_sim(iExoSim,Model,...
            PolicyAnalysisOutput.EXOGENOUS_PATH,varsToPlot,PlotHorizon,...
            'EXOGENOUS_PATH');
        iSim = baselineFlag+iExoSim+nCommSims;
        DataToPlot.Simulation(iSim,1).dataToPlot = dataToPlot;
        DataToPlot.Simulation(iSim,1).simName = altPolProjectionName;
        DataToPlot.Simulation(iSim,1).xAxisLabels = xAxisLabels;
    end
end

%% LOOKUP VARIABLE INFO
variableInfo = lookup_LSS_mnemonic_type_and_position(Model,varsToPlot);

%% TITLES
if strcmp(titleNamesOption,'useNames')
    varNames = variableInfo(:,4);
    titles = varNames;
elseif strcmp(titleNamesOption,'useMnems')
    titles = varsToPlot;
elseif strcmp(titleNamesOption,'userInput')
    titles = PlotInputs.inputTitles;
end

%% LEGEND INFO
if includeLegend
    if strcmp(legendNamesOption,'useNames')
        legendNames = cell(nSims,1);
        for iSim = 1:nSims
            legendNames{iSim,1} = DataToPlot.Simulation(iSim,1).simName;
        end
    elseif strcmp(legendNamesOption,'userInput')
        legendNames = PlotInputs.inputLegend;
    end    
    legendLayout = DisplayOptions.LegendOptions.legendLayout;
    legendPos = DisplayOptions.LegendOptions.legendPos;
end

%% NUMBER OF VARIABLES TO PLOT
nVarsToPlot = size(varsToPlot,1);

%% Y-LABELS
if isfield(PlotInputs,'yLabels')
    yLabels = PlotInputs.yLabels;
else
    yLabels = cell(nVarsToPlot,1);
end

%% CREATE DATA TO CHART BY ROW
dataToChartByRow = cell(nVarsToPlot,4);
for iVarToPlot = 1:nVarsToPlot
    iDataSeries = [];
    for iSim = 1:nSims
        iDataSeries = [iDataSeries;...
            DataToPlot.Simulation(iSim,1).dataToPlot(iVarToPlot,:)];
    end
    dataToChartByRow{iVarToPlot,1} = iDataSeries;
    dataToChartByRow{iVarToPlot,2} = ...
        DataToPlot.Simulation(iSim,1).xAxisLabels;
    dataToChartByRow{iVarToPlot,3} = yLabels{iVarToPlot,1};
    dataToChartByRow{iVarToPlot,4} = titles{iVarToPlot,1};
end

%% SUB-PLOT ROWS AND COLUMNS
if DisplayOptions.SubPlotOptions.userSpecified
    nChartRows = DisplayOptions.SubPlotOptions.nRows;
    nChartCols = DisplayOptions.SubPlotOptions.nCols;
else
    if includeLegend && strcmp(legendLayout,'Standalone')
        nChartRows = ceil(sqrt(nVarsToPlot))+1;
    else
        nChartRows = ceil(sqrt(nVarsToPlot));
    end
    nChartCols = ceil(nVarsToPlot/nChartRows);
end

%% ADD CORRECT NUMBER OF LINE OPTIONS IF ONLY ONE OR DEFAULT IS ENTERED
if size(DisplayOptions.LineOptions.LineWidth,1) == 1
    lineWidths = cell(nSims,1);
    for iSim = 1:nSims
        lineWidths{iSim,1} = DisplayOptions.LineOptions.LineWidth{:};
    end
    DisplayOptions.LineOptions.LineWidth = lineWidths;
end
if size(DisplayOptions.LineOptions.LineStyle,1) == 1
    lineStyles = cell(nSims,1);
    for iSim = 1:nSims
        lineStyles{iSim,1} = DisplayOptions.LineOptions.LineStyle{:};
    end
    DisplayOptions.LineOptions.LineStyle = lineStyles;
end

%% LAYOUT CHARTS
if includeLegend
    [figHandles,axisHandles] = layout_charts_AH(...
        dataToChartByRow,DisplayOptions,'MAPS_line_chart_AH',...
        nChartRows,nChartCols,'Alternative policy projections',...
        legendLayout,legendPos,legendNames,DisplayOptions.LegendOptions);
else
    [figHandles,axisHandles] = layout_charts_AH(...
        dataToChartByRow,DisplayOptions,'MAPS_line_chart_AH',...
        nChartRows,nChartCols,'Alternative policy projections');
end

end

%% CREATE DATA TO PLOT STRUCTURE BY SIM
function [dataToPlot,altPolProjectionName,xAxisLabels] = ...
    create_data_to_plot_structure_by_sim(iSim,Model,...
    PolicyAnalysisSubOutput,varsToPlot,PlotHorizon,policyType)

%% EXTRACT ALTERNATIVE POLICY RUN DATA
if strcmpi(policyType,'BASELINE')
    AltPolRunData = PolicyAnalysisSubOutput.RunData;
else
    AltPolRunData = PolicyAnalysisSubOutput(iSim).NewRunData;
end

%% WORK OUT LENGTH OF PAST DATA DATES
if isfield(AltPolRunData.Past,'rawObservables')
    Tdata = size(AltPolRunData.Past.rawObservables,2);
elseif isfield(AltPolRunData.Past,'timeVaryingTrends')
    Tdata = size(AltPolRunData.Past.timeVaryingTrends,2);
else
    Tdata = size(AltPolRunData.Past.modelVariables,2);
end

%% WORK OUT LENGTH OF FORECAST DATA DATES
if isfield(AltPolRunData,'Forecast')
    H = size(AltPolRunData.Forecast.modelVariables,2);
end

%% SPLIT CONSTRAINT DATE STRING
if PlotHorizon.datedData
    constraintDate = PlotHorizon.constraintDate;
    [constraintQtr,constraintYear] = split_date_string(constraintDate);
end

%% CONSTRAINT INDEX
constraintInd = Tdata;

%% FIND PLOT START AND END INDICES
if PlotHorizon.datedData
    
    %% CREATE PAST DATES VECTOR
    [pastDateStrs,pastDateNums]= ...
        create_past_data_quarterly_dates_vector(Tdata,constraintQtr,...
        constraintYear);
    
    %% CREATE FORECAST DATES VECTOR
    if isfield(AltPolRunData,'Forecast')
        [forecastDateStrs,forecastDateNums] = ...
            create_forecast_data_quarterly_dates_vector(H,constraintQtr,...
            constraintYear);
    end
    
    %% COMBINE PAST AND FORECAST DATES
    if isfield(AltPolRunData,'Forecast')
        allDateStrs = [pastDateStrs;forecastDateStrs];
        allDateNums = [pastDateNums;forecastDateNums];
    else
        allDateStrs = pastDateStrs;
        allDateNums = pastDateNums;
    end
    
    %% FIND PLOT START AND END INDICES FROM DATES
    if PlotHorizon.wholeSample
        plotStartInd = 1;
        plotEndInd = size(allDateStrs,1);
    else
        plotStartDate = PlotHorizon.plotStartDate;
        plotEndDate = PlotHorizon.plotEndDate;
        plotInd = lookup_index_numbers_in_string_array(allDateStrs,...
            {plotStartDate;plotEndDate});
        plotStartInd = plotInd(1,1);
        plotEndInd = plotInd(2,1);
    end
    
else
    %% FIND PLOT START AND END INDICES
    if PlotHorizon.wholeSample
        plotStartInd = 1;
        plotEndInd = Tdata+H;
    else
        Tplot = PlotHorizon.nPastDataQtrs;
        Hplot = PlotHorizon.nForecastDataQtrs;
        plotStartInd = constraintInd-Tplot;
        plotEndInd = constraintInd+Hplot;
    end
    
end

%% SPLICE PAST AND FORECAST DATA
plotOverForecast = (plotEndInd>constraintInd);
if plotOverForecast
    SplicedRunData = splice_past_and_forecast_data(AltPolRunData);
    dataToPlot = extract_data_to_plot(Model,SplicedRunData,varsToPlot,...
        plotStartInd,plotEndInd);
else
    dataToPlot = extract_data_to_plot(Model,MAPSrunData.Past,varsToPlot,...
        plotStartInd,plotEndInd);
end

%% SIMULATION NAMES
if strcmpi(policyType,'BASELINE')
    altPolProjectionName = char(...
        PolicyAnalysisSubOutput(iSim).Experiment.name);
elseif strcmpi(policyType,'COMMITMENT')
    altPolProjectionName = char(...
        PolicyAnalysisSubOutput(iSim).Experiment.ruleName);
elseif strcmpi(policyType,'EXOGENOUS_PATH')
    altPolProjectionName = char(...
        PolicyAnalysisSubOutput(iSim).Experiment.pathName);
end

%% X-AXIS LABELS
if PlotHorizon.datedData
    xAxisLabels = allDateNums(plotStartInd:plotEndInd,1)';
else
    plotRange = plotEndInd-plotStartInd+1;
    xAxisLabels = 1:plotRange;
end

end

