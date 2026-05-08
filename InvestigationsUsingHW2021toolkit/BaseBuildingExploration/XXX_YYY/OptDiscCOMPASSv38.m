%% OPTIMAL DISCRETION SIMS
clear
clc
close all

%% PATH MANAGEMENT
restoredefaultpath;
MAPSpath                    = '\\ma\data\Div4\MDT\MAPS\LatestBranch';
discCodePath                = '\\ma\data\DIV1\STRATEGYTEAM\POLICYANALYSIS\Toolkit'; % NEW

addpath(genpath(MAPSpath));
addpath(genpath(discCodePath));

%% INPUTS
% Specify forecasr and mileston (e.g., M24_BMK)
forecastAndMilestone        = 'XXX_YYY_COMPASSv38'; % E.g. M25_BMK

% Specify if you are using the modal or mean forecast
mode                        = true;

if mode
    baseRunName             = 'Data\SS-VARC_Data_COMPASSv38.mat';
else
    baseRunName             = 'Data\SS-VARC_Data_Mean.mat';
end

% % Specify QE impact excel file and sheet
% qeImpactFile                = 'Data\qe_impact.xlsx';
% qeImpactSheet               = 'Import';

% Smoothing parameter
dr_choose                   = 50;  % Get the smoothing weights from [..._Find_Smoothing.m]

% % Specify Bank Rate in back data plotting quarters (e.g. F25: 2024 Q1 =
% % 5.25, 2024 Q2 = 5.25, Q3 = 5.0, Q4 = 4.75)
% plotAdjust                  = [5.25 5.25 5.0 4.75];

% Experiment options (for swathe around lambda)
instrumentMnems             = 'ygap';
instrumentEqNames           = 'Taylor rule';
instrumentShockMnems        = 'etar';

objVarMnems                 = {...
                              {'picannual';'dr';'ddr'}
                              {'picannual';'dr';'ddr'}
                              {'picannual';'dr';'ddr'}
                              {'picannual';'dr';'ddr'} };
                   
objVarWeights               = {...
                              [1;dr_choose;0]          % Get the smoothing weights from [..._Find_Smoothing.m]
                              [1;dr_choose;0]
                              [1;dr_choose;0]
                              [1;dr_choose;0]};

%values for lambda (weight of instrumentMnems in loss function)                        
instrumentWeights           = [...
                               0.1
                               0.25
                               0.5
                               0];
                   
beta                        = 0.95;

% Specify whether you want to save results to excel]
saveToExcel                 = true;

if mode
    resultsFolderPath       = [pwd '\Results\' forecastAndMilestone '\'];    
else
    resultsFolderPath       = [pwd '\Results\' forecastAndMilestone '_Mean\'];
end

if saveToExcel
    excelWorkbookPath       = [resultsFolderPath 'OPP_dr'];
    excelMasterSheetName    = ['OPP_dr'];
end

%% LOAD BASE AND MODEL INFO
load(baseRunName,'BaseRunInfo');
BaseRun                 = BaseRunInfo.BaseRunData;
Model                   = BaseRunInfo.Model;

%% RUN OPTIMAL DISCRETION
PolicyAnalysisOutput.Model                  = Model;
PolicyAnalysisOutput.BASELINE.RunData       = BaseRun;
ExperInfo.instrumentMnems                   = instrumentMnems;
ExperInfo.instrumentEqNames                 = instrumentEqNames;
ExperInfo.instrumentShockMnems              = instrumentShockMnems;
ExperInfo.objVarMnems                       = objVarMnems;
ExperInfo.objVarWeights                     = objVarWeights;
ExperInfo.instrumentWeights                 = instrumentWeights;
ExperInfo.beta                              = beta;
PolicyAnalysisOutput.ExperInfo              = ExperInfo;

nODrules = size(objVarMnems,1);
for iOD = 1:nODrules
    
    ODinfo.instrumentMnems      = instrumentMnems;
    ODinfo.policyEqNames        = instrumentEqNames;
    ODinfo.policyShockMnems     = instrumentShockMnems;
    ODinfo.objVarMnems          = objVarMnems{iOD,1};
    ODinfo.objVarWeights        = objVarWeights{iOD,1};
    ODinfo.instrumentWeights    = instrumentWeights(iOD,1);
    ODinfo.beta                 = beta;
    
    % AP: made field names consistent with input fields required by execute_ODPP_forecast_run
    %       and its lower level functions
    [ODPPrun,ODmodel]           = execute_ODPP_forecast_run(Model,BaseRun,ODinfo);
    
    
    PolicyAnalysisOutput.DISCRETION(iOD,1).NewRunData = ODPPrun;
    PolicyAnalysisOutput.DISCRETION(iOD,1).BOD        = ODmodel.B; % AP: made these names consistent
    %       with output of lower lev. fns
    PolicyAnalysisOutput.DISCRETION(iOD,1).PHIOD      = ODmodel.PHI;
    PolicyAnalysisOutput.DISCRETION(iOD,1).FOD        = ODmodel.FODhandle;
end

% %% IMPOSE QE IMPACT TO BACK OUT RGA & ALTER BACK DATA FOR PLOTTING
% % Obtain rgawqe index 
% rgawqeInd = lookup_LSS_mnemonic_type_and_position(Model,{'rgawqe'});
% rgawqeInd = rgawqeInd{3};
% 
% % Import QE impact
% qeImpact = readtable(qeImpactFile,'Sheet','Import'); 
% 
% % Obtain size of past, constraint, and forecast series
% pastLength = size(PolicyAnalysisOutput.DISCRETION(1).NewRunData.Past.rawObservables,2);
% fcastLength = size(PolicyAnalysisOutput.DISCRETION(1).NewRunData.Forecast.rawObservables,2);
% 
% % Initiate loop through OPPs
% for i = 1:size(PolicyAnalysisOutput.DISCRETION,1)
%     
%     % Update back data for plotting
%     PolicyAnalysisOutput.DISCRETION(i).NewRunData.Past.rawObservables(rgawqeInd,end-3:end) = ...
%         plotAdjust;
%     
%     % Update forecast rgawqe series
%     PolicyAnalysisOutput.DISCRETION(i).NewRunData.Forecast.rawObservables(rgawqeInd,:) = ...
%         PolicyAnalysisOutput.DISCRETION(i).NewRunData.Forecast.rawObservables(rgawqeInd,:) - ...
%         qeImpact.shadowqe(pastLength+1:end)';
%     
% end

%% SAVE OUT
nameBaseOfFoldersForPolicyAnalysis          = ['OPP_VARCBase_dr' num2str(dr_choose) '_v'];
[nextDirFullPath,nextDirFiguresFullPath]    = generate_policy_analysis_results_folder_structure(...
                                                resultsFolderPath,nameBaseOfFoldersForPolicyAnalysis);

save([nextDirFullPath,'\Model'],'Model')
save([nextDirFullPath,'\PolicyAnalysisOutput'],'PolicyAnalysisOutput')

%% SAVE OUT TO EXCEL
if saveToExcel
    [zMnems,YtildeMnems,xMnems,Ymnems,etatMnems] = unpack_model(PolicyAnalysisOutput.Model,{'zMnems';'YtildeMnems';...
        'xMnems';'Ymnems';'etatMnems'});

    TforExport = 8;
    HforExport = 37;
    datesToExport = [BaseRunInfo.BaseRunDates.past(1,end-TforExport+1:end),...
        BaseRunInfo.BaseRunDates.forecast(1,1:HforExport)];
    datesToExport = datestr(datesToExport);
    datesToExport = mat2cell(datesToExport,ones(1,TforExport+HforExport),11);

    BaseRunData = PolicyAnalysisOutput.BASELINE.RunData;
    ODRunData = PolicyAnalysisOutput.DISCRETION(2).NewRunData; 
    ODRunData1 = PolicyAnalysisOutput.DISCRETION(1).NewRunData; 
    ODRunData3 = PolicyAnalysisOutput.DISCRETION(3).NewRunData;  
    ODRunData4 = PolicyAnalysisOutput.DISCRETION(4).NewRunData; 
    
    % OPPs
    roToExport = [BaseRunData.Past.rawObservables(:,end-TforExport+1:end)...
        ODRunData.Forecast.rawObservables(:,1:HforExport)]';
    policyRespExportCell = [cell(1,1) YtildeMnems'; datesToExport ...
        mat2cell(roToExport,ones(1,TforExport+HforExport),ones(1,size(YtildeMnems,1)))];
    
    roToExport1 = [BaseRunData.Past.rawObservables(:,end-TforExport+1:end)...
        ODRunData1.Forecast.rawObservables(:,1:HforExport)]';
    policyRespExportCell1 = [cell(1,1) YtildeMnems'; datesToExport ...
        mat2cell(roToExport1,ones(1,TforExport+HforExport),ones(1,size(YtildeMnems,1)))];

    roToExport3 = [BaseRunData.Past.rawObservables(:,end-TforExport+1:end)...
        ODRunData3.Forecast.rawObservables(:,1:HforExport)]';
    policyRespExportCell3 = [cell(1,1) YtildeMnems'; datesToExport ...
        mat2cell(roToExport3,ones(1,TforExport+HforExport),ones(1,size(YtildeMnems,1)))];

    roToExport4 = [BaseRunData.Past.rawObservables(:,end-TforExport+1:end)...
        ODRunData4.Forecast.rawObservables(:,1:HforExport)]';
    policyRespExportCell4 = [cell(1,1) YtildeMnems'; datesToExport ...
        mat2cell(roToExport4,ones(1,TforExport+HforExport),ones(1,size(YtildeMnems,1)))];

    % Forecast 
    roToExport0 = [BaseRunData.Past.rawObservables(:,end-TforExport+1:end)...
        BaseRunData.Forecast.rawObservables(:,1:HforExport)]';
    policyRespExportCell0 = [cell(1,1) YtildeMnems'; datesToExport ...
        mat2cell(roToExport0,ones(1,TforExport+HforExport),ones(1,size(YtildeMnems,1)))];

    workBook   = [excelWorkbookPath,num2str(dr_choose),'.xls'];
    workSheet0 = ['Forecast'];
    workSheet  = [excelMasterSheetName,num2str(dr_choose),'_025'];
    workSheet1 = [excelMasterSheetName,num2str(dr_choose),'_01'];
    workSheet3 = [excelMasterSheetName,num2str(dr_choose),'_05'];
    workSheet4 = [excelMasterSheetName,num2str(dr_choose),'_0'];

    xlswrite(workBook,policyRespExportCell0,workSheet0)
    xlswrite(workBook,policyRespExportCell,workSheet)
    xlswrite(workBook,policyRespExportCell1,workSheet1)
    xlswrite(workBook,policyRespExportCell3,workSheet3)
    xlswrite(workBook,policyRespExportCell4,workSheet4)
end

fprintf('***DONE!***\n');
