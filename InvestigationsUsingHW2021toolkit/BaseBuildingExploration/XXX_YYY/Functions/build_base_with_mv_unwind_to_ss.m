function [NewAltProjection,runDataDates,T] = build_base_with_mv_unwind_to_ss...
    (Model,dataFileName,dataSheetName,nForecastPeriods,nBackDataPeriods,...
    ROsToExcludeFromFix,Options,SanityCheck,plotForecastProfiles,...
    littleH,mvToUnwind,unwindH,unwindRho,roToFix,shocksToLevels,varsToPlot)
% This function reads the information contained in the BaselineInfo
% structure and uses it to fetch or generate a MAPS forecast data structure
%
%
% INPUTS:
%   ->Model: MAPS model structure
%   ->dataFileName: string indicating the name of the file containing the
%   extended base
%   ->dataSheetName (optional): string indicating the name of the sheet in 
%   which the data are stored. If loading in from a .mat file, leave as a
%   blank string.
%   ->ROsToExcludeFromFix : variables to exclude from fix
%   ->Options : structure of options for
%   load_model_time_series_data_from_excel
%   -> SanityCheck: logical that indicates whether to plot (or not)
%   the model forecast against the fix.
%   -> plotForecastProfiles: : logical that indicates whether to plot (or not)
%   the model forecast against the fix.
%   -> nShortForecastPeriods: horizon over which to fix raw observables
%   -> mvToUnwind: column cell array of model variables to unwind back to
%   steady state over long horizon
%   -> unwindH: horizon over which to unwind model variables
%   -> unwindRho: rate at which to decay model variables back to
%   steady state
%   -> roToFix: column cell array of raw observable mnemonics to be fixed
%   over the entire horizon
%   -> shocksToLevels: column cell array of mnemonics of shocks that affect
%   levels of raw observables
%
% OUTPUTS:
%   -> altProjection: MAPS data structure
%   -> runDataDates: structure with dates
%
% DETAILS:
%   ->This function builds a base for policy simulations. It fixes some raw
%   observables over the entire horizon. Other model variables are first
%   matched to a path consistent with the forecast over a short horizon,
%   then unwound back to steady state over a longer horizon. This ensures
%   that model variables are zero at the end of the projection (necessary 
%   for optimal discretion simulations). 
%   -> Think of the full horizon (H) as split into three portions: littleH is
%   the horizon over which to fix to raw observables, unwindH is the
%   horizon over which to unwind the model variables to steady state and 
%   H-littleH-unwindH is the horizon for which the model variables are at 
%   steady state. 
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 10/07/2017
% Author(s): Richard Harrison and Francesca Monti. Option to load from a
% .mat file added by Michael McLeay. Model variable unwind added by Kate
% Reinold

%% CHECK AND MANAGE INPUTS
% if nargin<9
%     error('Inputs should be at least 9');
% elseif ~isstruct(Model)
%     error('The first input to buildBase should be a MAPS model structure');
% elseif ~ischar(dataFileName)
%     error(['The second input to buildBase string indicating the name of ',...
%         'the excel file in which the base was extended']);
% elseif ~ischar(dataSheetName)
%     error(['The third input to buildBase string indicating the name of ',...
%         'the excel sheet in which the base was extended. If loading from a',...
%         ' .mat file, set this input as a blank string']);
% end
% if ~isempty(varargin)
%     varsToPlot = varargin{:};
%     if ~cellfun(@ischar,varsToPlot)
%         error('10th argument should be a list of variables to plot')
%     end
% else
%     if plotForecastProfiles
%         varsToPlot = input('Which variables would you like to plot?');
%         % example {'ygap';'ytrendgap';'picannualPlus2';'rgawqe';'rflex';...
%         %    'rule';'dlngdp';'ytypctGDP';'adhocygap'}
%     end
% end

%% UNPACK MODEL
[xMnems,zMnems,YtildeMnems,modelHasTTs] = ...
    unpack_model(Model,{'xMnems';'zMnems';'YtildeMnems';'modelHasTimeVaryingTrends'});
nz = size(zMnems,1);

%% SPLIT FILE NAME INTO CONSTITUENT PARTS
[~,~,fileExtension] = ...
    split_file_name_into_consituent_parts(dataFileName);

%% BUILD PLAIN VANILLA BASE
% Load data from Excel file

if any(strcmp(fileExtension, {'.xls' '.xlsx'}))
    if modelHasTTs
    [YtildeAll,etatAll,runDataDates] = load_model_time_series_data_from_excel(...
    Model,{'YtildeMnems','etatMnems'},dataFileName,dataSheetName,...
    Options);
    else 
    [YtildeAll,runDataDates] = load_model_time_series_data_from_excel(...
    Model,{'YtildeMnems'},dataFileName,dataSheetName,...
    Options);
    end
    H = nForecastPeriods;
    TplusH = size(YtildeAll,2);
    T = TplusH-H;
    if modelHasTTs&any(any(isnan(etatAll)))
        error('The TT data loaded in has gaps - spreadsheet error?')
    end
    % Extract the forecast bit of the TT data and the past bit of the raw obs
    if modelHasTTs
    etatf = etatAll(:,T+1:T+littleH);
    etatfLong = etatAll(:,T+1:T+H);
    etat = etatAll(:,1:T);
    end
    Ytilde = YtildeAll(:,1:T);
else
    error('Filename must be .xls or .xlsx format')
end

% create a forecast run dataset containing the plain vanilla projection
SimBase = create_simulation_journey_base(Model,littleH,T-1);
if modelHasTTs
SimBase.Forecast.timeVaryingTrends = etatf;
DataToFilter.timeVaryingTrends = etat;
end
DataToFilter.rawObservables = Ytilde;
BaseRunDataset = filter_data_and_project_using_LSS_model(...
    Model,SimBase,DataToFilter);
backDataIndices = T-1-nBackDataPeriods:T-1;
threeYearDate = nBackDataPeriods + 12;

%% APPLY JUDGEMENT TO RAW OBSERVABLES OVER SHORT WINDOW
% Gather information about path for model variables
nYtilde = size(YtildeMnems,1);
YtildeToFix = YtildeAll;
YtildeFixMnems = YtildeMnems;
if ~isempty(ROsToExcludeFromFix{1,1})
yToExcludeIndices = ...
    lookup_model_index_numbers(YtildeMnems,ROsToExcludeFromFix);
YtildeToFix(yToExcludeIndices,:) = [];
YtildeFixMnems(yToExcludeIndices,:) = [];
end
% Fix all raw observables
for iROjudgement = 1:size(YtildeFixMnems,1)
    Judgements.AnticipatedFixes.rawObservables(iROjudgement,:) = ...
        {YtildeFixMnems{iROjudgement},YtildeToFix(iROjudgement,T+1:T+littleH)};
end
for iInversionShock = 1:nz
    inversionShockMnem = zMnems{iInversionShock};
    Judgements.AnticipatedFixes.shockUsages(iInversionShock,:) = ...
        {inversionShockMnem,ones(1,littleH)};
end
altProjection = ...
    impose_judgement_using_LSS_model(Model,BaseRunDataset,Judgements);

%% APPLY JUDGEMENT ON MODEL VARIABLES AND RAW OBSERVABLES OVER LONG WINDOW
% Apply judgement over long horizon to allow return of model variables to
% steady state. First, set up a long base. Second, work out paths for model
% variables. Third, set up judgement structure for some variables to be
% fixed as ROs and others to be unwound as model variables. Fourth, impose
% judgement. 

% 1) Set up longer sim base
SimBaseLong = create_simulation_journey_base(Model,H,T-1);
SimBaseLong.Forecast.timeVaryingTrends = etatfLong;
BaseRunDatasetLong = filter_data_and_project_using_LSS_model(...
    Model,SimBaseLong,DataToFilter);

% 2) Work out path for model variables
xInds = lookup_index_numbers_in_string_array(xMnems,mvToUnwind);
nxJudg = size(mvToUnwind,1);
mvPath = zeros(nxJudg,unwindH+1);
mvPath(:,1) = altProjection.Forecast.modelVariables(xInds,end);
for i = 1:unwindH
    mvPath(:,i+1) = mvPath(:,i)*unwindRho;
end

% 3) Set up judgements structure
for iMVjudg = 1:nxJudg
    % Fix selected mvs over entire horizon
    NewJudgements.AnticipatedFixes.modelVariables(iMVjudg,:) = ...
        {mvToUnwind{iMVjudg},[altProjection.Forecast.modelVariables(xInds(iMVjudg),:),...
        mvPath(iMVjudg,2:end),zeros(1,H-unwindH-littleH)]};
end
roToKeepInds = lookup_index_numbers_in_string_array(YtildeFixMnems,...
    roToFix);
for iROjudg = 1:size(roToFix,1);
    % Fix selected ROs over entire horizon
    NewJudgements.AnticipatedFixes.rawObservables(iROjudg,:) = ...
        {roToFix{iROjudg},YtildeToFix(roToKeepInds(iROjudg),T+1:T+H)};
end
nShocksToFix = size(shocksToLevels,1);
shockToLevelsInds = lookup_index_numbers_in_string_array(zMnems,shocksToLevels);
for iShockFix = 1:nShocksToFix
    % Apply judgements to levels shocks to ensure ROs match over the short
    % horizon
    NewJudgements.Shocks.anticipated(iShockFix,:) = ...
        {shocksToLevels{iShockFix},...
        altProjection.Forecast.Shocks.anticipated(shockToLevelsInds(iShockFix,:),1:littleH)};
    % Use these shocks in the fix only beyond the short horizon
    NewJudgements.AnticipatedFixes.shockUsages(iShockFix,:) = ...
        {shocksToLevels{iShockFix},[zeros(1,littleH),ones(1,H-littleH)]};
end
shocksExLevels = zMnems;
shocksExLevels(shockToLevelsInds) = [];
for iInversionShock = 1:size(shocksExLevels,1)
    % Use all other shocks in the fix
    NewJudgements.AnticipatedFixes.shockUsages(iInversionShock+nShocksToFix,:) = ...
        {shocksExLevels{iInversionShock},ones(1,H)};
end
% 4) Impose judgement
NewAltProjection = ...
    impose_judgement_using_LSS_model(Model,BaseRunDatasetLong,NewJudgements);

%% JUDGMENT SANITY CHECK
if SanityCheck
    nPlot = 9;
    nFigs = ceil(nYtilde/nPlot);
    for iFig = 1:nFigs
        figure
    for iPlot = 1:nPlot,
        i = (iFig-1)*nPlot+iPlot;
        if i>13
            break
        end
        subplot(3,3,iPlot), plot([BaseRunDatasetLong.Past.rawObservables(i,end-10:end) BaseRunDatasetLong.Forecast.rawObservables(i,:);
            NewAltProjection.Past.rawObservables(i,end-10:end) NewAltProjection.Forecast.rawObservables(i,:)]'), title(YtildeMnems{i}),
%             subplot(3,3,iPlot), plot([BaseRunDataset.Past.modelObservables(i,end-20:end) BaseRunDataset.Forecast.modelObservables(i,:);
%             altProjection.Past.modelObservables(i,end-20:end) altProjection.Forecast.modelObservables(i,:)]'), 
        hold on,
        axLimits = axis;
        plot([21 21], [axLimits(3) axLimits(4)],'k'),
        plot([43 43], [axLimits(3) axLimits(4)],'k'),
        title(YtildeMnems{i}),
    end
    end
end
%% INSPECT RESULTS

if plotForecastProfiles
    variableInfo = lookup_LSS_mnemonic_type_and_position(Model,varsToPlot);
    nVarsToPlot = size(varsToPlot,1);
    nRows = ceil(sqrt(nVarsToPlot));
    nCols = ceil(nVarsToPlot/nRows);
    figure
    for iVar = 1:nVarsToPlot
        subplot(nRows,nCols,iVar);
        iFieldName = variableInfo{iVar,2};
        iIndex = variableInfo{iVar,3};
        iBackdata = BaseRunDatasetLong.Past.(iFieldName)(iIndex,backDataIndices);
        iForecast = BaseRunDatasetLong.Forecast.(iFieldName)(iIndex,:);
        iAltBackdata = NewAltProjection.Past.(iFieldName)(iIndex,backDataIndices);
        iAltForecast = NewAltProjection.Forecast.(iFieldName)(iIndex,:);
        plot([iBackdata iForecast*nan],'g--','linewidth',1);
        hold on;
        plot([iBackdata*nan iForecast],'r--','linewidth',1);
        plot([iAltBackdata iAltForecast*nan],'g','linewidth',1);
        plot([iAltBackdata*nan iAltForecast],'r','linewidth',1);
        % Add vertical line at 3 year date
        axLimits = axis;
        plot([threeYearDate threeYearDate], [axLimits(3) axLimits(4)],'k');
        title(variableInfo{iVar,1});
    end
end
