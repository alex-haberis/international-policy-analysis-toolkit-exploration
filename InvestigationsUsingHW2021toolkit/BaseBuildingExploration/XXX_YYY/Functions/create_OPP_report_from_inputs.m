%% Generates a report for different OPP options

% Generates an OPP report of standard outputs to help analyse OPPs around
% a particular base using inputs in the generate_OPP_report script.
%
% User inputs options for sections of the report to produce. Code checks
% which sections are being run, adjusts base and OPP input as necessary and
% produces output. 
%
% Authors: Olga Maizels, Alberto Polo, Kate Reinold, Jenny Chan
% This version: 20/08/2020

% Notes: 
%   - Code is up-to-date with latest OD toolkit
%   - Code assumes that output gap is instrument and the order of other
%   loss function variables (inflation then dr)
%   - Outputs are saved when smoothing weights are varied to achieve max
%   cut
%   - Axes for charts computed automatically from OPP values
% 
% TODO: 
%   - Any improvements to usability / readability?
%   - Could production of table be simplified?
%   - Consider saving options

function create_OPP_report_from_inputs(...
    reportFileName, reportPath, dataFolderPath, currentRoundName,...
    currentBaseFileName, modelFileName,...
    nForecastPeriods, currentAlternativeRoundName,...
    currentAlternativeBaseFileName, previousRoundName, previousBaseFileName,...
    previousRollBaseFileName, previousObjVarWeights, forecastEndStalkDate,...
    twoYearsStalkDate, chooseSmoothingManually, manualSmoothing,...
    baselineMaxCut, baselineRestrictionQuarters, runCurrentPreviousSection,...
    runNoReversalsCurrentPreviousSection, runCurrentAlternativeSection,...
    runScatterSection, runLambdasSection, runSmoothingDrSection,...
    runSmoothingDrSection_LossComparisons, paramSmoothingDrSection_Comparisons, runLowSmoothingSection, ...
    runInfOGdecompSection, runTimingDecompSection, runRollOnSection,saveOutputs,saveName)

%% SET PARAMETERS IN LOSS FUNCTION

% Input lambdas and smoothing multipliers for plotting
% (Put baseline first (e.g. lambda = 0.25 and multiplier = 1) so that
% these are plotted in red, same as in the QMPAN)
lambdas = [...
    0.25
    0.5
    0.1
    0
    ]';

% Maximum cuts in Bank Rate (for calculating smoothing)
maxCuts = [...
    0 
    0.7
    1.5
    2.7
    ]';

% Baseline weights
baselineLambda = 0.25;
baselineInflationWeight = 1;
baselineDrWeight = 1;

% Count objective variants
nLambdas = size(lambdas,2);
nMaxCuts = size(maxCuts,2);

%% SETUP THE REPORT BUILDER OBJECT, AND REPORT CONFIGURATION
% This does not need to be changed
% Report style
styleSheetFile = 'LandscapeWithInitialContentsOnly';
reportFormat = 'pdf-fop';

% Create report builder
builder = ReportBuilder(reportFileName,reportPath,...
    styleSheetFile,reportFormat);

% Report title
titleComponent = ReportTitleComponent(...
    'OPP Report','','Strategy Team');
builder.AddComponent(titleComponent);

%% BUILD BASE IF REQUIRED

% Check if file names end with 'xlsx' to see if bases need to be built
xlsxEnding = '.xlsx';
buildCurrentBase = endsWith(currentBaseFileName,xlsxEnding); 
buildPreviousBase = endsWith(previousBaseFileName,xlsxEnding); 

if buildCurrentBase
    isRoll = false;
    currentBaseNameMat = build_base(dataFolderPath, currentRoundName,...
        currentBaseFileName, modelFileName, nForecastPeriods, isRoll);
    currentBaseFileName = currentBaseNameMat;
end

if buildPreviousBase
        isRoll = false;
    previousNforecastPeriods = nForecastPeriods + 1;
    previousBaseNameMat = build_base(dataFolderPath, previousRoundName,...
        previousBaseFileName, modelFileName, previousNforecastPeriods, isRoll);
     previousBaseFileName = previousBaseNameMat;
end

%% LOAD BASES AND MODEL

% Paths of bases
currentBaseRunPath = [dataFolderPath currentBaseFileName];
previousBaseRunPath = [dataFolderPath previousBaseFileName];

% Load in bases
currentBaseRun = load(currentBaseRunPath,'BaseRunInfo');
previousBaseRun = load(previousBaseRunPath,'BaseRunInfo');

% Unpack base data
currentBaseRunData = currentBaseRun.BaseRunInfo.BaseRunData;
previousBaseRunData = previousBaseRun.BaseRunInfo.BaseRunData;

% Additional loading in and unpacking bases if also comparing with another
% run from current round
if runCurrentAlternativeSection
    
    % Check if need to build base
    buildCurrentAlternativeBase = endsWith(currentAlternativeBaseFileName,xlsxEnding);
    
    if buildCurrentAlternativeBase
        isRoll = false;
        currentAlternativeBaseNameMat = build_base(dataFolderPath, currentAlternativeRoundName,...
            currentAlternativeBaseFileName, modelFileName, nForecastPeriods, isRoll);
        currentAlternativeBaseFileName = currentAlternativeBaseNameMat;
    end
    
    currentAlternativeBaseRunPath = [dataFolderPath currentAlternativeBaseFileName];
    currentAlternativeBaseRun = load(currentAlternativeBaseRunPath,'BaseRunInfo');
    currentAlternativeBaseRunData = currentAlternativeBaseRun.BaseRunInfo.BaseRunData;
end

% Additional loading in and unpacking bases if also comparing with
% rolled-on previous round
if runRollOnSection
    
    buildPreviousRollBase = endsWith(previousRollBaseFileName,xlsxEnding);
    
    if buildPreviousRollBase
        isRoll = true;
        previousRollBaseNameMat = build_base(dataFolderPath, previousRoundName,...
            previousRollBaseFileName, modelFileName, nForecastPeriods, isRoll);
        
        previousRollBaseFileName = previousRollBaseNameMat;
    end
    
    previousRollBaseRunPath = [dataFolderPath previousRollBaseFileName];
    previousRollBaseRun = load(previousRollBaseRunPath,'BaseRunInfo');
    previousRollBaseRunData = previousRollBaseRun.BaseRunInfo.BaseRunData;
    
end

% Load model
Model = currentBaseRun.BaseRunInfo.Model;

%% EXPERIMENT OPTIONS
% Inputs for new OD toolkit
ODinfo.policyEqNames = 'Taylor rule';
ODinfo.policyShockMnems = 'etar';
ODinfo.instrumentMnems = 'ygap';
ODinfo.instrumentWeights = baselineLambda;
ODinfo.objVarMnems = {'picannual';'dr'};
ODinfo.objVarWeights = [baselineInflationWeight; baselineDrWeight];
ODinfo.beta = 0.998638;

% Inputs for new OD toolkit, previous run
PrevODinfo = ODinfo; 
PrevODinfo.objVarWeights = previousObjVarWeights{1,1};

%% FIND BASELINE SMOOTHING AND DEFINE OBJECTIVE WEIGHTS

% Find baseline dr smoothing weight (specified in 'generate_OPP_report')
if chooseSmoothingManually
    baselineSmoothing_dr = manualSmoothing
else
    baselineSmoothing_dr = find_smoothing_for_specified_reversal_dr(...
        currentBaseRunData, Model, ODinfo,baselineMaxCut, baselineRestrictionQuarters)
end
% Position if smoothing weight in objective function variables
posSmoothingWeight = 2;
ODinfo.objVarWeights(posSmoothingWeight) = baselineSmoothing_dr;

%% ///////////////COMPARING THIS ROUND TO PREVIOUS ROUND///////////////


%% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
% Run current and previous OPPs with baseline loss functions
currentOPP = execute_ODPP_forecast_run(Model,currentBaseRunData,ODinfo);
previousOPP = execute_ODPP_forecast_run(Model,previousBaseRunData,PrevODinfo);

%% PLOT CHART

currentPreviousBasesToPlot = {currentBaseRunData; previousBaseRunData};
currentPreviousBasesQuarterOffset = [0;1];

currentPreviousOPPsToPlot = {currentOPP; previousOPP};
currentPreviousOPPsQuarterOffset = [0;1];

currentPreviousLegendEntries = {[currentRoundName ' forecast'];
    [previousRoundName ' forecast'];
    [currentRoundName ' OPP, dr = ' num2str(baselineSmoothing_dr)];
    [previousRoundName ' OPP, dr = ' num2str(PrevODinfo.objVarWeights(posSmoothingWeight))]};

figHandles = plot_OPP_chart_for_report_auto_axes(forecastEndStalkDate,...
    twoYearsStalkDate, currentBaseRun, currentPreviousBasesToPlot,...
    currentPreviousOPPsToPlot, currentPreviousBasesQuarterOffset,...
    currentPreviousOPPsQuarterOffset, currentPreviousLegendEntries, Model);

%% ADD CHART TO REPORT

if runCurrentPreviousSection
    
    currentPreviousHeading = 'Comparison with previous round';
    
    iSectionChartComponentRoundComparison = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(currentPreviousHeading,...
        {iSectionChartComponentRoundComparison});
    builder.AddComponent(responseSection);
    
end

%% ///////////COMPARING THIS ROUND TO PREVIOUS WITH NO REVERSALS///////////

if runNoReversalsCurrentPreviousSection
    
    % Find no reversals dr smoothing weight for current round
    noReversalsSmoothing_dr = find_smoothing_for_specified_reversal_dr(...
        currentBaseRunData,Model, ODinfo, 0, baselineRestrictionQuarters)

    % Find no reversals dr smoothing weight for previous round
    noReversalsPreviousSmoothing_dr = find_smoothing_for_specified_reversal_dr(...
        previousBaseRunData,Model, ODinfo, 0, baselineRestrictionQuarters)
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    
    % Current round OPP, no reversals
    noRevODinfo = ODinfo;
    noRevODinfo.objVarWeights(posSmoothingWeight) = noReversalsSmoothing_dr;
    currentOPPnoReversals = execute_ODPP_forecast_run(Model,...
        currentBaseRunData,noRevODinfo);
    
    % Previous round OPP, no reversals
    noRevPrevODinfo = ODinfo;
    noRevPrevODinfo.objVarWeights(posSmoothingWeight) = ...
        noReversalsPreviousSmoothing_dr;
    previousOPPnoReversals = execute_ODPP_forecast_run(Model,...
        previousBaseRunData,noRevPrevODinfo);
    
    %% PLOT CHART
    
    currentPreviousBasesToPlot = {currentBaseRunData; previousBaseRunData};
    currentPreviousBasesQuarterOffset = [0;1];
    
    currentPreviousOPPsToPlot = {currentOPPnoReversals; previousOPPnoReversals};
    currentPreviousOPPsQuarterOffset = [0;1];
    
    currentPreviousLegendEntries = {[currentRoundName ' forecast'];
        [previousRoundName ' forecast'];
        [currentRoundName ' OPP, dr = ', num2str(noReversalsSmoothing_dr)];
        [previousRoundName ' OPP, dr = ' num2str(noReversalsPreviousSmoothing_dr)]};
    
    figHandles = plot_OPP_chart_for_report_auto_axes(forecastEndStalkDate,...
        twoYearsStalkDate, currentBaseRun, currentPreviousBasesToPlot,...
        currentPreviousOPPsToPlot, currentPreviousBasesQuarterOffset,...
        currentPreviousOPPsQuarterOffset, currentPreviousLegendEntries, Model);
    
    %% ADD CHART TO REPORT
    
    if runCurrentPreviousSection
        
        currentPreviousHeading = 'Comparison with previous round (no reversals)';
        
        iSectionChartComponentRoundComparison = ChartSeriesComponentOPPs(figHandles);
        responseSection = SectionComponent(currentPreviousHeading,...
            {iSectionChartComponentRoundComparison});
        builder.AddComponent(responseSection);
        
    end
    
end
%% ///////////////COMPARING THIS ROUND TO ALTERNATIVE///////////////

if runCurrentAlternativeSection
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION FOR ALT
    
    % Current round alternative, baseline objective function
    currentAlternativeOPP = execute_ODPP_forecast_run(Model,...
        currentAlternativeBaseRunData,ODinfo);
    
    %% PLOT CHART
    
    currentAlternativeBasesToPlot = {currentBaseRunData; currentAlternativeBaseRunData};
    currentAlternativeBasesQuarterOffset = [0;0];
    
    currentAlternativeOPPsToPlot = {currentOPP; currentAlternativeOPP};
    currentAlternativeOPPsQuarterOffset = [0;0];
    
    currentAlternativeLegendEntries = {[currentRoundName ' forecast'];
        [currentAlternativeRoundName ' forecast'];
        [currentRoundName ' OPP, dr = ' num2str(baselineSmoothing_dr)];
        [currentAlternativeRoundName ' OPP, dr = ' num2str(baselineSmoothing_dr)]};
    
    figHandles = plot_OPP_chart_for_report_auto_axes(forecastEndStalkDate,...
        twoYearsStalkDate, currentBaseRun, currentAlternativeBasesToPlot,...
        currentAlternativeOPPsToPlot, currentAlternativeBasesQuarterOffset,...
        currentAlternativeOPPsQuarterOffset, currentAlternativeLegendEntries, Model);
    
    %% ADD CHART TO REPORT
    
    currentAlternativeHeading = 'Comparison with alternative base';
    
    iSectionChartComponentAlternativeRoundComparison = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(currentAlternativeHeading,...
        {iSectionChartComponentAlternativeRoundComparison});
    builder.AddComponent(responseSection);
    
end


%% //////////////////////// TRADEOFF SCATTER SECTION ////////////////////

if runScatterSection
    
    %% CREATE TRADE-OFF SCATTER FIG
    
    % Current round
    scatterLegend = {[currentRoundName,' base']; [currentRoundName,' OPP']};
    figHandleScatter = produce_tradeoff_path_scatter(Model,currentBaseRunData,...
        currentOPP, scatterLegend);
    
    % Previous round
    scatterLegendPrev = {[previousRoundName,' base']; [previousRoundName,' OPP']};
    figHandleScatterPrev = produce_tradeoff_path_scatter(Model,...
        previousBaseRunData,previousOPP, scatterLegendPrev);
    
    %% ADD CHARTS TO REPORT
    
    scatterHeading = 'Trade-off scatter';
    
    iSectionChartComponentTradeoffScatter = ...
        ChartSeriesComponentOPPs(figHandleScatter);
    iSectionChartComponentTradeoffScatterPrev = ...
        ChartSeriesComponentOPPs(figHandleScatterPrev);
    scatterResponseSubSections = cell(2,1);
    scatterResponseSubSections{1} = SectionComponent('Current trade-off scatter',...
        {iSectionChartComponentTradeoffScatter});
    scatterResponseSubSections{2} = SectionComponent('Previous trade-off scatter',...
        {iSectionChartComponentTradeoffScatterPrev});
    scatterResponseSection = SectionComponent(scatterHeading,...
        scatterResponseSubSections);
    builder.AddComponent(scatterResponseSection);
    
end

%% /////////////////////////////LAMBDA SECTION/////////////////////////////

if runLambdasSection
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    
    lambdaOPPs = cell(nLambdas,1);
    % Loop over lambda values and run OPPs
    for iLambda = 1:nLambdas
        iLambdaVal = lambdas(iLambda);
        iODinfo = ODinfo;
        iODinfo.instrumentWeights = iLambdaVal;
        lambdaOPPs{iLambda} = execute_ODPP_forecast_run(Model,...
            currentBaseRunData,iODinfo);
    end
    
    %% PLOT CHART
    
    % Choose bases to plot
    lambdaBasesToPlot = {currentBaseRunData};
    lambdaBasesQuarterOffset = [0];
    
    % Choose OPPs to plot
    lambdaOPPsToPlot = lambdaOPPs;
    lambdaOPPsQuarterOffset = zeros(nLambdas,1);
    
    % Specify legend entries
    lambdaLegendNames = cell(nLambdas,1);    
    for iLambdas = 1:nLambdas
        lambdaLegendNames{iLambdas,1} = ['lambda = ', num2str(lambdas(iLambdas)),...
            ', dr = ', num2str(baselineSmoothing_dr)];
    end
    lambdaLegendEntries = [[currentRoundName ' forecast']; lambdaLegendNames];
    
    % Plot chart
    figHandles = plot_OPP_chart_for_report_auto_axes(forecastEndStalkDate,...
        twoYearsStalkDate, currentBaseRun, lambdaBasesToPlot, lambdaOPPsToPlot,...
        lambdaBasesQuarterOffset, lambdaOPPsQuarterOffset,...
        lambdaLegendEntries, Model);
    
    %% ADD CHART TO REPORT
    
    lambdaHeading = 'Lambdas';
    
    iSectionChartComponentLambdas = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(lambdaHeading,...
        {iSectionChartComponentLambdas});
    builder.AddComponent(responseSection);
    
end

%% /////////////////////////SMOOTHING (DR) SECTION/////////////////////////

if runSmoothingDrSection
    
    % Find smoothing weights for given number of Bank Rate cuts
    maxCutsSmoothing_dr = zeros(1,nMaxCuts);
    for iMaxCuts = 1:nMaxCuts
        maxCutsSmoothing_dr(1,iMaxCuts) = ...
            find_smoothing_for_specified_reversal_dr(...
            currentBaseRunData, Model, ODinfo,...
            maxCuts(1,iMaxCuts), baselineRestrictionQuarters)
    end
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    
    smoothingDrOPPs = cell(nLambdas,1);
    % Loop over smoothing weights and run OPPs
    for iVal = 1:nMaxCuts
        iDrVal = maxCutsSmoothing_dr(iVal);
        iODinfo = ODinfo;
        iODinfo.objVarWeights(posSmoothingWeight) = iDrVal;
        smoothingDrOPPs{iVal} = execute_ODPP_forecast_run(Model,...
            currentBaseRunData,iODinfo);
    end
    
    if saveOutputs
        for iCut = 1:nMaxCuts
            iSaveName = [saveName,'_dr',num2str(round(maxCutsSmoothing_dr(iCut)))];
            if ~isdir(iSaveName)
                mkdir(iSaveName)
            end
            iPolicyAnalysisOutput = smoothingDrOPPs(iCut);
            save([iSaveName,'\PolicyAnalysisOutput'],'iPolicyAnalysisOutput');
        end
    end

    % Produce comparisons of paths table
    if runSmoothingDrSection_LossComparisons
        dates = currentBaseRun.BaseRunInfo.BaseRunDates.forecast(1,1:paramSmoothingDrSection_Comparisons.HMinMaxValues);
        HAverageDev = paramSmoothingDrSection_Comparisons.HAverageDev;
        HMinMaxValues = paramSmoothingDrSection_Comparisons.HMinMaxValues;
        
        if paramSmoothingDrSection_Comparisons.useDrWeight1
            referenceDrWeight = 1;
            iODinfo = ODinfo;
            iODinfo.objVarWeights(posSmoothingWeight) = referenceDrWeight;
            referenceRunData = execute_ODPP_forecast_run(Model, ...
                currentBaseRunData, iODinfo);
            ReferenceDrWeightInd = -1000; % just a value that will never be equal to the smoothing weight that delivers different sizes of cuts,
            % in order to let the code show the comparison statistics with all smoothing weights considered here
            line1 = sprintf('\nSummaries of outcomes. Reference for comparing paths is: Activist (smoothing weight = 1)\n');
            line2 = sprintf('\nMax and mins of paths.\n');
            line3 = sprintf('\nTimings of outcomes.\n');
        else
            [referenceDrWeight, ReferenceDrWeightInd] = max(maxCutsSmoothing_dr);
            referenceRunData = smoothingDrOPPs{ReferenceDrWeightInd,1};
            line1 = sprintf('\nSummaries of outcomes. Reference for comparing paths is: No cuts (smoothing weight = %d)\n', referenceDrWeight);
            line2 = sprintf('\nLevels of paths.\n');
            line3 = sprintf('\nTimings of outcomes.\n');
        end
        headersTableSmoothingDr_Comparisons = {'Smoothing weight', 'Inflation equivalent deviation for 1 year',...
            ['Av. abs. dev. inflation over ' num2str(floor(paramSmoothingDrSection_Comparisons.HAverageDev /4)) ' year(s)'],...
            ['Av. abs. dev. ygap over ' num2str(floor(paramSmoothingDrSection_Comparisons.HAverageDev /4)) ' year(s)']};
        headersTableSmoothingDr_Comparisons2 = {'Smoothing weight','Min. value inflation', 'Max. value inflation',...
            'Min. value ygap', 'Max. value ygap', 'Bank Rate Y3'};
        headersTableSmoothingDr_Comparisons3 = {'Smoothing weight', '1st time ygap > 0', '1st time picannual > 2', '1st time rga>1pp'};
        % Compute loss and show statistics for reference path
        [totalLoss_reference, dataTableSmoothingDr_Comparisons] = ...
            compute_measures_path_comparison(Model, referenceRunData,...
            iODinfo, dates, HAverageDev,HMinMaxValues, 1000, true);
        % Compare loss and show statistics for other paths
        for iMaxCuts = 1:nMaxCuts
            if iMaxCuts ~= ReferenceDrWeightInd % skip showing the comparison of "no cuts" with itself if the reference path is "no cuts"
                iODinfo = ODinfo;
                iODinfo.objVarWeights(posSmoothingWeight) = ...
                    maxCutsSmoothing_dr(1,iMaxCuts);
                [~, tmp_dataTableSmoothingDr_Comparisons] = ...
                    compute_measures_path_comparison(Model, ...
                    smoothingDrOPPs{iMaxCuts,1},iODinfo,dates,HAverageDev,...
                    HMinMaxValues, totalLoss_reference, false);
                dataTableSmoothingDr_Comparisons = [dataTableSmoothingDr_Comparisons; ...
                    tmp_dataTableSmoothingDr_Comparisons];
            end
        end
        % Compare loss and show statistics for baseline forecast
        [~, baseline_dataTable_Comparisons] = ...
            compute_measures_path_comparison(Model,currentBaseRunData,...
            iODinfo,dates,HAverageDev,...
            HMinMaxValues, totalLoss_reference, false);
        % Overwrite smoothing weight
        baseline_dataTable_Comparisons{1,1} = 'Baseline forecast, N/A';
        dataTableSmoothingDr_Comparisons = [dataTableSmoothingDr_Comparisons; ...
            baseline_dataTable_Comparisons];
        
        
        %% ADD TEXT TO REPORT
        smoothingDr_ComparisonsHeading = 'Comparisons of paths with different dr weights';
        
        % Produce three sub tables
        iSectionTextComponentSmoothingDr_Comparisons = TextComponent(line1);
        iSectionTableComponentSmoothingDr_Comparisons = TableComponent(headersTableSmoothingDr_Comparisons, dataTableSmoothingDr_Comparisons(:,1:4));
        iSectionTextComponentSmoothingDr_Comparisons2 = TextComponent(line2);
        iSectionTableComponentSmoothingDr_Comparisons2 = TableComponent(headersTableSmoothingDr_Comparisons2, ...
            [dataTableSmoothingDr_Comparisons(:,1),dataTableSmoothingDr_Comparisons(:,5:9)]);
        iSectionTextComponentSmoothingDr_Comparisons3 = TextComponent(line3);
        iSectionTableComponentSmoothingDr_Comparisons3 = TableComponent(headersTableSmoothingDr_Comparisons3, ...
            [dataTableSmoothingDr_Comparisons(:,1),dataTableSmoothingDr_Comparisons(:,10:end)]);
        
        tableSection = SectionComponent(smoothingDr_ComparisonsHeading,...
            {iSectionTextComponentSmoothingDr_Comparisons; iSectionTableComponentSmoothingDr_Comparisons;...
            iSectionTextComponentSmoothingDr_Comparisons2; iSectionTableComponentSmoothingDr_Comparisons2;...
            iSectionTextComponentSmoothingDr_Comparisons3; iSectionTableComponentSmoothingDr_Comparisons3});
        
    end
    
    %% PLOT CHART
    
    % Choose bases to plot
    smoothingDrBasesToPlot = {currentBaseRunData};
    smoothingDrBasesQuarterOffset = [0];
    
    % Choose OPPs to plot
    smoothingDrOPPsToPlot = smoothingDrOPPs;
    smoothingDrOPPsQuarterOffset = zeros(nMaxCuts,1);
    
    % Specify legend entries
    for iMaxCuts = 1:nMaxCuts
        smoothingDrLegendNames{iMaxCuts,1} = ['dr = ',...
            num2str(maxCutsSmoothing_dr(1,iMaxCuts)),...
            ' (max cut = ',...
            num2str(maxCuts(1,iMaxCuts)),...
            ')'];
    end
    
    smoothingDrLegendEntries = [[currentRoundName ' forecast']; smoothingDrLegendNames];
    
    % Plot chart
    figHandles = plot_OPP_chart_for_report_auto_axes(forecastEndStalkDate,...
        twoYearsStalkDate, currentBaseRun, smoothingDrBasesToPlot, smoothingDrOPPsToPlot,...
        smoothingDrBasesQuarterOffset, smoothingDrOPPsQuarterOffset,...
        smoothingDrLegendEntries, Model);
    
    %% ADD CHART TO REPORT
    
    smoothingDrHeading = 'Smoothing (dr)';
    
    iSectionChartComponentSmoothingDr = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(smoothingDrHeading,...
        {iSectionChartComponentSmoothingDr});
    builder.AddComponent(responseSection);
    if runSmoothingDrSection_LossComparisons
        builder.AddComponent(tableSection);
    end
    
end


%% ///////////////////////LOW SMOOTHING (DR) SECTION///////////////////////

if runLowSmoothingSection
    
    lowSmoothingDrs = [...
        1
        1
        1];
    
    lowSmoothingLambdas = [...
        baselineLambda
        0
        1000];
    
    nLowSmoothingDrs = size(lowSmoothingDrs,1);
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    smoothingDrOPPs = cell(nLowSmoothingDrs,1);
    for i = 1:nLowSmoothingDrs
        iDrWeight = lowSmoothingDrs(i);
        iLambda = lowSmoothingLambdas(i);
        iODinfo = ODinfo;
        iODinfo.instrumentWeights = iLambda;
        iODinfo.objVarWeights(posSmoothingWeight) = iDrWeight;
        smoothingDrOPPs{i} = execute_ODPP_forecast_run(Model,...
            currentBaseRunData,iODinfo);
    end
    
    %% PLOT CHART
    
    % Choose bases to plot
    smoothingDrBasesToPlot = {currentBaseRunData};
    smoothingDrBasesQuarterOffset = [0];
    
    % Choose OPPs to plot
    smoothingDrOPPsToPlot = smoothingDrOPPs;
    smoothingDrOPPsQuarterOffset = zeros(nLowSmoothingDrs,1);
    smoothingDrLegendNames = cell(nLowSmoothingDrs,1);
    
    % Specify legend entries
    for iLowSmoothingDrs = 1:nLowSmoothingDrs
        smoothingDrLegendNames{iLowSmoothingDrs,1} = ['lambda = ',...
            num2str(lowSmoothingLambdas(iLowSmoothingDrs,1)),...
            ', dr = ',...
            num2str(lowSmoothingDrs(iLowSmoothingDrs,1))];
    end
    
    smoothingDrLegendEntries = [[currentRoundName ' forecast']; smoothingDrLegendNames];
    
    % Plot chart
    figHandles = plot_OPP_chart_for_report_auto_axes(forecastEndStalkDate,...
        twoYearsStalkDate, currentBaseRun, smoothingDrBasesToPlot, smoothingDrOPPsToPlot,...
        smoothingDrBasesQuarterOffset, smoothingDrOPPsQuarterOffset,...
        smoothingDrLegendEntries, Model);
    
    %% ADD CHART TO REPORT
    
    lowSmoothingDrHeading = 'Low smoothing';
    
    iSectionChartComponentLowSmoothingDr = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(lowSmoothingDrHeading,...
        {iSectionChartComponentLowSmoothingDr});
    builder.AddComponent(responseSection);
    
end


%% ///////////DECOMPOSITION INTO INFLATION AND OUTPUT GAP SECTION///////////

if runInfOGdecompSection

plotDateStrs = {'Q1', 'Y1','Y2','Y3', 'Y4', 'Y5'};
ODinfoDecomp = ODinfo;
ODinfoDecomp.objVarWeights(posSmoothingWeight) = 0.1;
figHandles = decompose_OPP_into_inflation_and_OG(Model,...
    currentBaseRunData, currentBaseRun, ODinfoDecomp, plotDateStrs);   
    
    %% ADD CHART TO REPORT
    
    decompHeading = 'Decomposition into inflation and output gap';
    
    iSectionChartComponentDecomp = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(decompHeading,...
        {iSectionChartComponentDecomp});
    builder.AddComponent(responseSection); 
    
end

%% ///////////DECOMPOSITION INTO SHOCK TIMING SECTION///////////

if runTimingDecompSection
    ODinfoTiming = ODinfo;
    figHandles = decompose_OPP_into_shocks_by_horizon(Model,...
        currentBaseRunData, ODinfoTiming);
    
    %% ADD CHART TO REPORT
    
    decompHeading = 'Decomposition by shock horizon';
    
    iSectionChartComponentDecomp = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(decompHeading,...
        {iSectionChartComponentDecomp});
    builder.AddComponent(responseSection);
    
end

%% ///////////////////////ROLL-ON SECTION///////////////////////////

if runRollOnSection
    
    %% RUN OPTIMAL DISCRETION
    % Previous round rolled-on
    PrevRollODinfo = PrevODinfo; 

    % Run OPP
    previousRollOPP = execute_ODPP_forecast_run(Model,previousRollBaseRunData,PrevRollODinfo);
    
    % Previous round
    previousOPP = execute_ODPP_forecast_run(Model,previousBaseRunData,PrevODinfo);

    %% PLOT CHART
    % Choose bases to plot
    rollOnBasesToPlot = {previousRollBaseRunData};
    rollOnBasesQuarterOffset = [0];
    
    % Choose OPPs to plot
    rollOnOPPsToPlot = {previousOPP; previousRollOPP};
    rollOnOPPsQuarterOffset = [1;0];
    
    rollOnLegendEntries = {[previousRoundName ' forecast'];
        [previousRoundName ' OPP, dr = ', num2str(baselineSmoothing_dr)];
        [previousRoundName ' rolled-on OPP, dr = ', num2str(baselineSmoothing_dr)]};
    
    figHandles = plot_OPP_chart_for_report_auto_axes(forecastEndStalkDate,...
        twoYearsStalkDate, previousBaseRun, rollOnBasesToPlot,...
        rollOnOPPsToPlot, rollOnBasesQuarterOffset,...
        rollOnOPPsQuarterOffset, rollOnLegendEntries, Model);
    
    %% ADD CHART TO REPORT
    rollOnHeading = 'Roll-on';
    
    iSectionChartComponentRollon = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(rollOnHeading,...
        {iSectionChartComponentRollon});
    builder.AddComponent(responseSection);
    
end

%% GENERATE REPORT

builder.GenerateReport();
