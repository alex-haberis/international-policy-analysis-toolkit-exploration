% Function to build base

% Author: Olga Maizels
% Date: November 2019

function baseNameMat = build_base(dataFolderPath, roundName, baseFileName,...
        modelFileName, nForecastPeriods, isRoll)

% Specify add-ons if necessary - set to empty cell if none required
addOnName = 'ModelsAndAddOns\additionalReportingVariablesRRtrendEERtrendDDR.maps';    % With add-on

newModelName = fullfile(getenv('TEMP'),'temp.maps');

% Model variables to unwind and then fix at zero
mvToUnwind = {'v';'m';'c';'w';'l';'q';'pm'};
unwindH = 88; % NB: this was 89!
unwindRho = 0.90;

% Raw observables to fix over entire projection
roToFix = {'rgawqe';'picannualPlus2';'adhocygap'};%'eer'
% Shocks that affect trends
shocksToLevels = {'etalap';'etanonL';'etaomegaf'};

% Specify variables to plot in sanity check charts
varsToPlot = {'ygap';'picannualPlus2';'rgawqe';'rflex';...
    'rule';'dlngdp';'ytypctGDP';'adhocygap'};

dataExcelFileName = [dataFolderPath, baseFileName];
dataSheetName = 'DataForExport'; 
baseNameRoot = baseFileName(1:strfind(baseFileName,'.')-1);
baseNameMat = [baseNameRoot, '_Base.mat'];

% rollBase = endsWith(roundName,'roll');

if isRoll
    baseNameMat = [baseNameRoot, '_roll_Base.mat'];
end

% Specify .mat file to save to
baseSaveName = [dataFolderPath, baseNameMat];

%Specify the number of quarters of data
    % Start counting in 2010 Q1 and end two quarters before current quarter
    % (quarter immediately before current is the constraint quarter, which
    % is neither data nor forecast)
nBackDataPeriods = 38; 

% Specify the number of quarters in the forecast
    % NB:  Start of the forecast = current quarter 
    % NB:  End of long forecast horizon currently set to 2050 Q4
nShortForecastPeriods = 29;  % FC: not sure...

% Specify raw observables to exclude from fix
ROsToExcludeFromFix = {'cpisa'};

% Charting options
SanityCheck = false;
plotForecastProfiles = false;

%% BUILD MODEL & GATHER INFORMATION
if isempty(addOnName)
    Model = create_model(modelFileName);
else
    Model = modify_model_from_file(modelFileName,addOnName,newModelName);
end

%% BUILD BASE
% set options for load_model_time_series_data_from_excel
Options.isStraightEdge = false; 
% Run build_base_with_unwind_mv_to_ss
[altProjection,runDataDates,T] = build_base_with_mv_unwind_to_ss(Model,...
    dataExcelFileName,dataSheetName,nForecastPeriods,nBackDataPeriods,...
    ROsToExcludeFromFix,Options,SanityCheck,plotForecastProfiles,...
    nShortForecastPeriods,mvToUnwind,unwindH,unwindRho,roToFix,...
    shocksToLevels,varsToPlot);

fprintf('***BASE BUILT!***\n');

%% PACKAGE AND SAVE RESULTS
BaseRunData = altProjection;
BaseRunDates.past = runDataDates(1:T);
BaseRunDates.forecast = runDataDates(T+1:end);

% Collect in structure
BaseRunInfo.Model = Model;
BaseRunInfo.BaseRunDates = BaseRunDates;
BaseRunInfo.BaseRunData = BaseRunData;
BaseRunInfo.Description = roundName;

% Save to file
save(baseSaveName,'BaseRunInfo','BaseRunData');

end