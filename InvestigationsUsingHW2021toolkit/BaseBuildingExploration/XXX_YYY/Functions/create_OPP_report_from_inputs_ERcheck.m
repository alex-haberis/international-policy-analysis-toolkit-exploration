%% Generates a report for different OPP options

% Generates an OPP report from inputs in the generate_OPP_report script.

% Authors: Olga Maizels, Alberto Polo, Kate Reinold
% This version: 8/11/2019

% TODO: remove all references to ddr, update toolkit calls to be latest OD
% code, streamline loss function info, save outputs, ensure model only
% created once, rearrange code to call subfunctions (for readability),
% consider saving other outputs

function create_OPP_report_from_inputs_ERcheck(...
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
    0.25
    0.5
    0.75
    ]';

% The optimal smoothing (from find_smoothing_dr) is multiplied by these
% multipliers
smoothingDrMultipliers = [...
    1
    0.5
    0.25
    0
    ]';

% % The optimal smoothing (from find_smoothing_ddr) is multiplied by these
% % multipliers
% smoothingDdrMultipliers = [...
%     1
%     0.5
%     0.25
%     0
%     ]';

% Baseline weights
baselineLambda = 0.25;
baselineInflationWeight = 1;
baselineDrWeight = 1;
% TODO: remove references to ddr
baselineDdrWeight = 0;

% Count objective variants
nLambdas = size(lambdas,2);
nMaxCuts = size(maxCuts,2);
nSmoothingDrMultipliers = size(smoothingDrMultipliers,2);

%% SETUP THE REPORT BUILDER OBJECT, AND REPORT CONFIGURATION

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
% Inputs for old OD toolkit
objVarMnems = {{'picannual';'dr';'ddr'}};
instrumentMnems = 'ygap';
instrumentEqNames = 'Taylor rule';
instrumentShockMnems = 'etar';
beta = 0.998638;

% Inputs for new OD toolkit
ODinfo.policyEqNames = 'Taylor rule';
ODinfo.policyShockMnems = 'etar';
ODinfo.instrumentMnems = 'ygap';
ODinfo.instrumentWeights = baselineLambda;
ODinfo.objVarMnems = {'picannual';'dr';'ddr'};
ODinfo.objVarWeights = [baselineInflationWeight; baselineDrWeight; 0];
ODinfo.beta = beta;

iObjVarMnems = objVarMnems{1,1};

%% FIND BASELINE SMOOTHING AND DEFINE OBJECTIVE WEIGHTS

% Find baseline dr smoothing weight (specified in 'generate_OPP_report')
if chooseSmoothingManually
    baselineSmoothing_dr = manualSmoothing
else
    % TODO: adjust this code to call the correct OD toolkit 
    baselineSmoothing_dr = find_smoothing_for_specified_reversal_dr(...
        currentBaseRunData, Model, baselineLambda, baselineInflationWeight,...
        baselineDdrWeight, beta, instrumentEqNames, instrumentShockMnems,...
        baselineMaxCut, baselineRestrictionQuarters)
end

% Weights on [inflation, dr, ddr]
baselineInflationAndSmoothingWeights = ...
    {[baselineInflationWeight;...
    baselineSmoothing_dr;...
    baselineDdrWeight]};

%% ///////////////COMPARING THIS ROUND TO PREVIOUS ROUND///////////////


%% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION

% Current round
% Define objective weights
iObjVarWeights = baselineInflationAndSmoothingWeights{1,1};
lambdaToUse = baselineLambda;
% Run OPP
[ODPPrun] = execute_ODPP_forecast_run(Model,currentBaseRunData,...
    instrumentMnems, instrumentEqNames,instrumentShockMnems,...
    iObjVarMnems,iObjVarWeights,lambdaToUse,beta);
% Save line for charting later
currentOPP = ODPPrun;

% Previous round
% Define objective weights
iPreviousObjVarWeights = baselineInflationAndSmoothingWeights{1,1};
lambdaToUse = baselineLambda;
% Run OPP
[ODPPrun] = execute_ODPP_forecast_run(Model,previousBaseRunData,...
    instrumentMnems, instrumentEqNames,instrumentShockMnems,...
    iObjVarMnems,iPreviousObjVarWeights,lambdaToUse,beta);
% Save line for charting later
previousOPP = ODPPrun;

%% PLOT CHART

currentPreviousBasesToPlot = {currentBaseRunData; previousBaseRunData};
currentPreviousBasesQuarterOffset = [0;1];

currentPreviousOPPsToPlot = {currentOPP; previousOPP};
currentPreviousOPPsQuarterOffset = [0;1];

currentPreviousLegendEntries = {[currentRoundName ' forecast'];
    [previousRoundName ' forecast'];
    [currentRoundName ' OPP, dr = ' num2str(baselineSmoothing_dr)];
    [previousRoundName ' OPP, dr = ' num2str(baselineSmoothing_dr)]};

figHandles = plot_OPP_chart_for_report_ERcheck(forecastEndStalkDate,...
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
    noReversalsSmoothing_dr = find_smoothing_dr_new(currentBaseRunData,...
        Model, baselineLambda, baselineInflationWeight, baselineDdrWeight, ...
        beta, instrumentEqNames, instrumentShockMnems)
    
    noReversalsInflationAndSmoothingWeights = ...
        {[baselineInflationWeight;...
        noReversalsSmoothing_dr;...
        baselineDdrWeight]};
    
    % Find no reversals dr smoothing weight for previous round
    noReversalsPreviousSmoothing_dr = find_smoothing_dr_new(previousBaseRunData,...
        Model, baselineLambda, baselineInflationWeight, baselineDdrWeight, ...
        beta, instrumentEqNames, instrumentShockMnems)
    
    noReversalsPreviousInflationAndSmoothingWeights = ...
        {[baselineInflationWeight;...
        noReversalsPreviousSmoothing_dr;...
        baselineDdrWeight]};
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    
    % Current round
    % Define objective weights
    iObjVarWeights = noReversalsInflationAndSmoothingWeights{1,1};
    lambdaToUse = baselineLambda;
    % Run OPP
    [ODPPrun] = execute_ODPP_forecast_run(Model,currentBaseRunData,...
        instrumentMnems, instrumentEqNames,instrumentShockMnems,...
        iObjVarMnems,iObjVarWeights,lambdaToUse,beta);
    % Save line for charting later
    currentOPPnoReversals = ODPPrun;
    
    % Previous round
    % Define objective weights
    iPreviousObjVarWeights = noReversalsPreviousInflationAndSmoothingWeights{1,1};
    lambdaToUse = baselineLambda;
    % Run OPP
    [ODPPrun] = execute_ODPP_forecast_run(Model,previousBaseRunData,...
        instrumentMnems, instrumentEqNames,instrumentShockMnems,...
        iObjVarMnems,iPreviousObjVarWeights,lambdaToUse,beta);
    % Save line for charting later
    previousOPPnoReversals = ODPPrun;
    
    %% PLOT CHART
    
    currentPreviousBasesToPlot = {currentBaseRunData; previousBaseRunData};
    currentPreviousBasesQuarterOffset = [0;1];
    
    currentPreviousOPPsToPlot = {currentOPPnoReversals; previousOPPnoReversals};
    currentPreviousOPPsQuarterOffset = [0;1];
    
    currentPreviousLegendEntries = {[currentRoundName ' forecast'];
        [previousRoundName ' forecast'];
        [currentRoundName ' OPP, dr = ', num2str(noReversalsSmoothing_dr)];
        [previousRoundName ' OPP, dr = ' num2str(noReversalsPreviousSmoothing_dr)]};
    
    figHandles = plot_OPP_chart_for_report_ERcheck(forecastEndStalkDate,...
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
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    
    % Current round
    % Define objective weights
    iObjVarWeights = baselineInflationAndSmoothingWeights{1,1};
    lambdaToUse = baselineLambda;
    % Run OPP
    [ODPPrun] = execute_ODPP_forecast_run(Model,currentBaseRunData,...
        instrumentMnems, instrumentEqNames,instrumentShockMnems,...
        iObjVarMnems,iObjVarWeights,lambdaToUse,beta);
    % Save line for charting later
    currentOPP = ODPPrun;
    
    % Current round alternative
    % Define objective weights
    iCurrentAlternativeObjVarWeights = ...
        baselineInflationAndSmoothingWeights{1,1};
    lambdaToUse = baselineLambda;
    % Run OPP
    [ODPPrun] = execute_ODPP_forecast_run(Model,currentAlternativeBaseRunData,...
        instrumentMnems, instrumentEqNames,instrumentShockMnems,...
        iObjVarMnems,iCurrentAlternativeObjVarWeights,lambdaToUse,beta);
    % Save line for charting later
    currentAlternativeOPP = ODPPrun;
    
    %% PLOT CHART
    
    currentAlternativeBasesToPlot = {currentBaseRunData; currentAlternativeBaseRunData};
    currentAlternativeBasesQuarterOffset = [0;0];
    
    currentAlternativeOPPsToPlot = {currentOPP; currentAlternativeOPP};
    currentAlternativeOPPsQuarterOffset = [0;0];
    
    currentAlternativeLegendEntries = {[currentRoundName ' forecast'];
        [currentAlternativeRoundName ' forecast'];
        [currentRoundName ' OPP, dr = ' num2str(baselineSmoothing_dr)];
        [currentAlternativeRoundName ' OPP, dr = ' num2str(baselineSmoothing_dr)]};
    
    figHandles = plot_OPP_chart_for_report_ERcheck(forecastEndStalkDate,...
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
    
    % Define objective weights
    lambdaObjectivesMatrix = [lambdas(1,1:nLambdas)
        repmat(baselineInflationWeight,1,nLambdas)
        repmat(baselineSmoothing_dr,1,nLambdas)
        repmat(baselineDdrWeight,1,nLambdas)];
    
    % Run OPPs
    lambdaOPPs = run_OPP_given_objectives(lambdaObjectivesMatrix,Model,currentBaseRunData,...
        instrumentMnems,instrumentEqNames,instrumentShockMnems,...
        iObjVarMnems,beta);
    
    %% PLOT CHART
    
    % Choose bases to plot
    lambdaBasesToPlot = {currentBaseRunData};
    lambdaBasesQuarterOffset = [0];
    
    % Choose OPPs to plot
    lambdaOPPsToPlot = lambdaOPPs;
    lambdaOPPsQuarterOffset = zeros(nLambdas,1);
    
    % Specify legend entries
    for iLambdas = 1:nLambdas
        lambdaLegendNames{iLambdas,1} = ['lambda = ', num2str(lambdas(iLambdas)),...
            ', dr = ', num2str(baselineSmoothing_dr)];
    end
    lambdaLegendEntries = [[currentRoundName ' forecast']; lambdaLegendNames];
    
    % Plot chart
    figHandles = plot_OPP_chart_for_report_ERcheck(forecastEndStalkDate,...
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
        maxCutsSmoothing_dr(1,iMaxCuts) = find_smoothing_for_specified_reversal_dr(...
            currentBaseRunData, Model, baselineLambda, baselineInflationWeight,...
            baselineDdrWeight, beta, instrumentEqNames, instrumentShockMnems,...
            maxCuts(1,iMaxCuts), baselineRestrictionQuarters)
    end
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    
    % Define objective weights
    smoothingDrObjectivesMatrix = [repmat(baselineLambda,1,nMaxCuts)
        repmat(baselineInflationWeight,1,nMaxCuts)
        round(maxCutsSmoothing_dr(1,1:nMaxCuts),0)
        repmat(baselineDdrWeight,1,nLambdas)];
    
    % Run OPPs
    smoothingDrOPPs = run_OPP_given_objectives(smoothingDrObjectivesMatrix,...
        Model,currentBaseRunData,instrumentMnems,instrumentEqNames,...
        instrumentShockMnems,iObjVarMnems,beta);
    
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

    
    % Run comparison of paths
    if runSmoothingDrSection_LossComparisons
        dates = currentBaseRun.BaseRunInfo.BaseRunDates.forecast(1,1:paramSmoothingDrSection_Comparisons.HMinMaxValues);
        
        if paramSmoothingDrSection_Comparisons.useDrWeight1
            referenceDrWeight = 1;
            referenceRunData = execute_ODPP_forecast_run(Model, currentBaseRunData,...
                                instrumentMnems, instrumentEqNames, instrumentShockMnems,...
                                iObjVarMnems, [baselineInflationWeight; referenceDrWeight; 0], baselineLambda, beta);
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
        [totalLoss_reference, dataTableSmoothingDr_Comparisons] = compute_measures_path_comparison(Model, paramSmoothingDrSection_Comparisons.objFunVariables,...
                                                paramSmoothingDrSection_Comparisons.discFactor_LossComparisons, dates,...
                                                referenceRunData, baselineLambda, baselineInflationWeight,...
                                                referenceDrWeight, paramSmoothingDrSection_Comparisons.HAverageDev,...
                                                paramSmoothingDrSection_Comparisons.HMinMaxValues, 1000, true);
        % Compare loss and show statistics for other paths 
        for iMaxCuts = 1:nMaxCuts
            if iMaxCuts ~= ReferenceDrWeightInd % skip showing the comparison of "no cuts" with itself if the reference path is "no cuts"
               [~, tmp_dataTableSmoothingDr_Comparisons] = compute_measures_path_comparison(Model, paramSmoothingDrSection_Comparisons.objFunVariables,...
                                            paramSmoothingDrSection_Comparisons.discFactor_LossComparisons, dates,...
                                            smoothingDrOPPs{iMaxCuts,1}, baselineLambda, baselineInflationWeight,...
                                            maxCutsSmoothing_dr(1,iMaxCuts), paramSmoothingDrSection_Comparisons.HAverageDev,...
                                            paramSmoothingDrSection_Comparisons.HMinMaxValues, totalLoss_reference, false);
               dataTableSmoothingDr_Comparisons = [dataTableSmoothingDr_Comparisons; tmp_dataTableSmoothingDr_Comparisons];
            end
        end
        
        %% ADD TEXT TO REPORT
        smoothingDr_ComparisonsHeading = 'Comparisons of paths with different dr weights';
        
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
    smoothingDrOPPsQuarterOffset = zeros(nSmoothingDrMultipliers,1);
    
    % Specify legend entries
    for iMaxCuts = 1:nMaxCuts
        smoothingDrLegendNames{iMaxCuts,1} = ['dr = ',...
            num2str(smoothingDrObjectivesMatrix(3,iMaxCuts)),...
            ' (max cut = ',...
            num2str(maxCuts(1,iMaxCuts)),...
            ')'];
    end
    
    smoothingDrLegendEntries = [[currentRoundName ' forecast']; smoothingDrLegendNames];
    
    % Plot chart
    figHandles = plot_OPP_chart_for_report_ERcheck(forecastEndStalkDate,...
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
    
    lowSmoothingDr = [...
        1
        1
        1]';
    
    lowSmoothingLambdas = [...
        baselineLambda
        0
        1000]';
    
    nLowSmoothingDr = size(lowSmoothingDr,2);
    nLowSmoothingLambdas = size(lowSmoothingLambdas,2);
    
    %% DEFINE OBJECTIVE WEIGHTS AND RUN OPTIMAL DISCRETION
    
    lowSmoothingObjectivesMatrix = [lowSmoothingLambdas(1,1:nLowSmoothingLambdas)
        repmat(baselineInflationWeight,1,nLowSmoothingLambdas)
        lowSmoothingDr(1,1:nLowSmoothingDr)
        repmat(baselineDdrWeight,1,nLowSmoothingLambdas)];
    
    % Run OPPs
    smoothingDrOPPs = run_OPP_given_objectives(lowSmoothingObjectivesMatrix,...
        Model,currentBaseRunData,instrumentMnems,instrumentEqNames,...
        instrumentShockMnems,iObjVarMnems,beta);
    
    %% PLOT CHART
    
    % Choose bases to plot
    smoothingDrBasesToPlot = {currentBaseRunData};
    smoothingDrBasesQuarterOffset = [0];
    
    % Choose OPPs to plot
    smoothingDrOPPsToPlot = smoothingDrOPPs;
    smoothingDrOPPsQuarterOffset = zeros(nSmoothingDrMultipliers,1);
    
    % Specify legend entries
    for iLowSmoothingLambdas = 1:nLowSmoothingLambdas
        smoothingDrLegendNames{iLowSmoothingLambdas,1} = ['lambda = ',...
            num2str(lowSmoothingObjectivesMatrix(1,iLowSmoothingLambdas)),...
            ', dr = ',...
            num2str(lowSmoothingObjectivesMatrix(3,iLowSmoothingLambdas))];
    end
    
    smoothingDrLegendEntries = [[currentRoundName ' forecast']; smoothingDrLegendNames];
    
    % Plot chart
    figHandles = plot_OPP_chart_for_report_big_axes(forecastEndStalkDate,...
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

% OPP options
% lambda = 0.25;
decompSmoothingDr = 0.1;

decompObjectivesMatrix = [baselineLambda
        baselineInflationWeight
        decompSmoothingDr
        baselineDdrWeight];

plotDateStrs = {'19Q4', '20Q4','21Q4','22Q4', '23Q4', '24Q4'};
    
figHandles = decompose_OPP_into_inflation_and_OG(decompObjectivesMatrix,Model,...
    currentBaseRunData, currentBaseRun, instrumentMnems,instrumentEqNames,...
    instrumentShockMnems, iObjVarMnems, beta, plotDateStrs)   
    
    %% ADD CHART TO REPORT
    
    decompHeading = 'Decomposition into inflation and output gap';
    
    iSectionChartComponentDecomp = ChartSeriesComponentOPPs(figHandles);
    responseSection = SectionComponent(decompHeading,...
        {iSectionChartComponentDecomp});
    builder.AddComponent(responseSection); 
    
end

%% ///////////DECOMPOSITION INTO SHOCK TIMING SECTION///////////

if runTimingDecompSection

ODinfo.objVarWeights = [baselineInflationWeight; baselineSmoothing_dr; 0];    
figHandles = decompose_OPP_into_shocks_by_horizon(Model,...
    currentBaseRunData, ODinfo);   
    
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
    % Define objective weights
    iPreviousRollObjVarWeights = previousObjVarWeights{1,1};
    lambdaToUse = baselineLambda;
    % Run OPP
    [ODPPrun] = execute_ODPP_forecast_run(Model,previousRollBaseRunData,...
        instrumentMnems, instrumentEqNames,instrumentShockMnems,...
        iObjVarMnems,iPreviousRollObjVarWeights,lambdaToUse,beta);
    % Save line for charting later
    previousRollOPP = ODPPrun;
    
    % Previous round
    % Define objective weights
    iPreviousObjVarWeights = previousObjVarWeights{1,1};
    lambdaToUse = baselineLambda;
    % Run OPP
    [ODPPrun] = execute_ODPP_forecast_run(Model,previousBaseRunData,...
        instrumentMnems, instrumentEqNames,instrumentShockMnems,...
        iObjVarMnems,iPreviousObjVarWeights,lambdaToUse,beta);
    % Save line for charting later
    previousOPP = ODPPrun;
    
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
    
    figHandles = plot_OPP_chart_for_report_ERcheck(forecastEndStalkDate,...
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
