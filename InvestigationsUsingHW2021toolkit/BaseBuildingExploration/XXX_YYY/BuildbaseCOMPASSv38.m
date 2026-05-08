%% MANAGE WORKSPACE, FILE SYSTEM, & PATH
clear variables;
clc;
close all;
delete('*.asv');

%% PATH INFO
restoredefaultpath;
addpath(genpath('\\ma\data\Div4\MDT\MAPS\LatestBranch'));
addpath(genpath(['\\ma\data\DIV1\STRATEGYTEAM\POLICYANALYSIS\','Toolkit']));

%% SET MAIN OPTIONS
% Add a description of the base
baseRunDescription    = 'XXX_YYY_COMPASSv38'; % E.g. M25_BMK_COMPASSv38

% Specify model
modelFileName         = 'ModelsAndAddOns\COMPASS_v38_myo088.maps';

% Specify add-ons (set to empty cell if none required)
addOnName             = 'ModelsAndAddOns\additionalReportingVariables.maps';
% addOnName             = [];
newModelName          = fullfile(getenv('TEMP'),'temp.maps');

% Model variables to unwind and then fix at zero
mvToUnwind            = {'v';'mz';'me';'c';'w';'l';'q';'pm'};
%mvToUnwind            = {''};
unwindRho             = 0.90;
% v  : Value added
% mz : Non energy imports
% me : Energy imports
% c  : Total consumption
% w  : Real wage (relative to final output price)
% l  : Total hours worked
% q  : Real exchange rate
% pm : Price of imports

% Raw observables to fix over entire projection
roToFix               = {'rgawqe';'cpisa';'adhocygap'};
% rgawqe    : Policy interest rate
% cpisa     : Consumer price inflation (seasonally adjusted)
% adhocygap : Forecast Team output gap

% Shocks that affect trends
shocksToLevels        = {'etalap';'etanonL';'etaomegaf'};
% etalap    : Labour augmenting productivity growth shock
% etanonL   : Hours growth shock
% etaomegaf : Relative productivity shock

% Specify variables to plot in sanity check charts
varsToPlot            = {'rgawqe';'picannualPlus2';'adhocygap';...
                         'dlngdp';'ytypctGDP';'ygap';'rule';'rflex';};

% Specify input excel filename, sheet, and .mat to save to
dataExcelFileName     = 'Data\SS-VARC_Data_COMPASSv38_rga.xlsx';
dataSheetName         = 'DataForExportMode';
saveName              = 'Data\SS-VARC_Data_COMPASSv38.mat';

% Specify the current quarter
% This is the quarter that policy can begin to respond (it should be the 
% quarter that you are currently in)
% N.B. Q1 ends .0, Q2 ends .25, Q3 ends .5, Q4 ends .75
currentQ = 2025.0;

% Calculate the number of quarters of backdata
nBackDataPeriods      = (currentQ-0.5-2011)*4+1;

% Specify the number of quarters in the forecast (read from
% Inputs&Instructions tab in dataExcelFileName)n
nForecastPeriods      = 77;   %VAR forecast horizon
nShortForecastPeriods = 29;   %7 Years 
unwindH               = nForecastPeriods-nShortForecastPeriods-1;

% Specify raw observables to exclude from fix
ROsToExcludeFromFix   = {'picannualPlus2'};

% Charting options
SanityCheck           = false;
plotForecastProfiles  = false;

%% BUILD MODEL & GATHER INFORMATION
if isempty(addOnName)
    Model                      = create_model(modelFileName);
else
    Model                      = modify_model_from_file(modelFileName,addOnName,newModelName);
end

%% BUILD BASE
% set options for load_model_time_series_data_from_excel
Options.isStraightEdge         = false;

% Run build_base_with_unwind_mv_to_ss
[altProjection,runDataDates,T] = build_base_with_mv_unwind_to_ss_SMA(Model,...
    dataExcelFileName,dataSheetName,nForecastPeriods,nBackDataPeriods,...
    ROsToExcludeFromFix,Options,SanityCheck,plotForecastProfiles,...
    nShortForecastPeriods,mvToUnwind,unwindH,unwindRho,roToFix,...
    shocksToLevels,varsToPlot);
                                                                  
fprintf('***BASE BUILT!***\n');

%% PACKAGE AND SAVE RESULTS
BaseRunData                                     = altProjection;
BaseRunDates.past                               = runDataDates(1:T);
BaseRunDates.forecast                           = runDataDates(T+1:end);

% Collect in structure
BaseRunInfo.Model                               = Model;
BaseRunInfo.BaseRunDates                        = BaseRunDates;
BaseRunInfo.BaseRunData                         = BaseRunData;
BaseRunInfo.Description                         = baseRunDescription;

% Save to file
save(saveName,'BaseRunInfo','BaseRunData');