%% MANAGE WORKSPACE, FILE SYSTEM AND PATH
clear;
clc;
close all;
delete('*.asv');
doPathManagement = true; 
if doPathManagement
    restoredefaultpath;
    MAPScodeDir = 'N:\PolicyAdvisors\RichardHarrison\MAPS2019';
%     MAPScodeDir = 'C:\Users\932731\Inner_small';
    addpath(genpath(MAPScodeDir));
    addpath('ModelsAndAddOns');
    addpath('DiscretionCode_WorkingPrototype');
    addpath('Functions')
end

%% INPUTS
modelFileNameTR = 'Gali07bookSimpleNKwithIndexation.maps'; %'3eqNKexample.maps';

% Sim info
H = 200;
shocksToUse = {'etaa';'etau';'etag'};
shockSizes = [1;1;-2];

% Persistence of the shocks
rhoMnems = {'rhou';'rhog';'rhoa'};
rhoVals = [0.9;0.9;0.9];
% Indexation parameter
gammaVal = 0.5;

% Options for Fed algorithm
lossInfo.lossVarMnems =  {'pinfqd';'yegap'};
lossInfo.beta = 0.99;
instrumentInfo.instMnem = 'r';
instrumentInfo.shockMnem = 'etamp';
solveOptions.M = 20;            % Number of periods at the "tail" of the simulation
solveOptions.vTol = 1e-10;      % 1e-05; % Tolerance for checking convergence of anticipated shocks
solveOptions.xTol = 1e-10;      % 1e-05; % Tolerance for checking convergence of endogenous vbls
solveOptions.lossTol = 1e-10;   % Tolerance for checking convergence of loss 
solveOptions.maxIter = 10000;   % 5000; % Max number of iterations
solveOptions.dampingFactor = 0; % Weight placed on last iteration guesses
verboseOutput = true;

%% CREATE MODELS
% Creates a base model in which policy is set under the Taylor rule (*TR), 
% and modify it to create other models with discretion.
ModelTR = create_model(modelFileNameTR);
% Update indexation:
ModelTR = update_parameters_and_resolve_LSS_model(ModelTR,gammaVal,'gamma');
% Update persistence of shocks:
ModelTR = update_parameters_and_resolve_LSS_model(ModelTR,rhoVals,rhoMnems);

% Modify to replace Taylor rule with analytical ODs for discretion,
% including subject to the ZLB:
ModelOD = modify_model_from_struct(ModelTR,'ModifyGali07bookModelTargetingRuleForDisc.maps');

%% UNPACK MODELS
[xMnemsTR,zMnemsTR,Btr,PHItr,Ftr] = unpack_model(ModelTR,...
    {'xMnems','zMnems','B','PHI','F'});
[nxtr,nztr] = size(PHItr);

[xMnemsOD,zMnemsOD,BOD,PHIOD,FOD,thetaMnemsOD,thetaOD,ssMnemsOD,...
    ssOD,HBOD,HCOD,HFOD,PSIOD,xEqNamesOD] = unpack_model(ModelOD,{'xMnems','zMnems',...
    'B','PHI','F','thetaMnems','theta','ssMnems','ss','HB','HC','HF','PSI','xEqNames'});
[nxOD,nzOD] = size(PHIOD);

%% EXTRACT PARAM INFO FROM OD MODEL FOR USE IN FED ALGORITHM
paramMnemsOD = [thetaMnemsOD;ssMnemsOD];
paramsOD = [thetaOD;ssOD];
betaInd = lookup_index_numbers_in_string_array(paramMnemsOD,'beta');
kappaInd = lookup_index_numbers_in_string_array(paramMnemsOD,'kappa');
epsilonInd = lookup_index_numbers_in_string_array(paramMnemsOD,'epsilon');
beta = paramsOD(betaInd,1);
kappa = paramsOD(kappaInd,1);
epsilon = paramsOD(epsilonInd,1);

%% MONETARY POLCY SHOCK FOR OD MODEL
etampInd = lookup_index_numbers_in_string_array(zMnemsOD,'etamp');
ShocksOD_MP.anticipated = zeros(nzOD,H);
ShocksOD_MP.unanticipated = zeros(nzOD,H);
ShocksOD_MP.unanticipated(etampInd,1) = 1;
xOD_MP = project_LSS_model_variables(BOD,PHIOD,FOD,zeros(nxOD,1),ShocksOD_MP);

%% PRODUCE IRFS FOR SHOCKS
nShocksToUse = size(shocksToUse,1);
shockInd = lookup_index_numbers_in_string_array(zMnemsTR,shocksToUse);
shockODind = lookup_index_numbers_in_string_array(zMnemsOD,shocksToUse);
Shocks.unanticipated = zeros(nztr,H);
Shocks.anticipated = zeros(nztr,H);
ShocksOD.unanticipated = zeros(nzOD,H);
ShocksOD.anticipated = zeros(nzOD,H);
xT = zeros(nxtr,1);
xTOD = zeros(nxOD,1);
xirfTR = nan(nxtr,H,nShocksToUse);
xirfOD = nan(nxOD,H,nShocksToUse);
for iShockToUse = 1:nShocksToUse
    Shocks.unanticipated = zeros(nztr,H);
    ShocksOD.unanticipated = zeros(nzOD,H);
    iShockInd = shockInd(iShockToUse,1);
    iShockODInd = shockODind(iShockToUse,1);
    Shocks.unanticipated(iShockInd,1) = shockSizes(iShockToUse,1);
    ShocksOD.unanticipated(iShockInd,1) = shockSizes(iShockToUse,1);
    xirfTR(:,:,iShockToUse) = project_LSS_model_variables(Btr,PHItr,Ftr,xT,Shocks);
    xirfOD(:,:,iShockToUse) = project_LSS_model_variables(BOD,PHIOD,FOD,xTOD,ShocksOD);
end

%% COMPUTE DISCRETION USING FED ALGORITHM
lossInfo.lossVarWeights = [1;kappa/epsilon];
% Project
xfFedOD_AH = nan(nxtr,H,nShocksToUse);
xfFedOD = nan(nxtr,H,nShocksToUse);
xfFedOD_SHOCKBASED = nan(nxtr,H,nShocksToUse);
Vtotals = nan(1,H,nShocksToUse);
for iShockToUse = 1:nShocksToUse
    iShockToUse = 2;
    [xfFedOD_AH(:,:,iShockToUse)] = ...
        produce_optimal_discretion_forecast_AH(...
        ModelOD,xirfTR(:,:,iShockToUse),instrumentInfo,...
        lossInfo,solveOptions,verboseOutput);
    
%     [xfFedOD(:,:,iShockToUse)] = ...
%         produce_optimal_discretion_forecast(...
%         ModelOD,xirfTR(:,:,iShockToUse),instrumentInfo,...
%         lossInfo,solveOptions,verboseOutput);
%     
%     [xfFedOD_SHOCKBASED(:,:,iShockToUse)] = ...
%         produce_optimal_discretion_forecastSHOCKBASED(...
%         ModelOD,xirfTR(:,:,iShockToUse),instrumentInfo,...
%         lossInfo,solveOptions,verboseOutput);
    
    FedAlg_AH_AndFOCirfsMatch = are_data_the_same(...
        xfFedOD_AH(:,:,iShockToUse),xirfOD(1:nxtr,:,iShockToUse),1e-2);
%     FedAlg_AndFOCirfsMatch = are_data_the_same(...
%         xfFedOD(:,:,iShockToUse),xirfOD(1:nxtr,:,iShockToUse),1e-2);
    FedAlg_SHOCKBASED_AndFOCirfsMatch = are_data_the_same(...
        xfFedOD_SHOCKBASED(:,:,iShockToUse),xirfOD(1:nxtr,:,iShockToUse),1e-2);
end

%% PLOT IMPULSE RESPONSES
close all
varsToPlot = {'pinf';'pinfqd';'yegap';'yngap';'r';'rr';'re';'rn'};
nVarsToPlot = size(varsToPlot,1);
Hplot = 20;
for iShocksToUse = 1:nShocksToUse
    figure
    for iVarToPlot = 1:nVarsToPlot
        subplot(3,3,iVarToPlot)
        iVarToPlotInd = lookup_index_numbers_in_string_array(xMnemsOD,...
            varsToPlot{iVarToPlot,1});
        plot(0:Hplot-1,xirfTR(iVarToPlotInd,1:Hplot,iShocksToUse),'k-'); hold on
        plot(0:Hplot-1,xirfOD(iVarToPlotInd,1:Hplot,iShocksToUse),'rs-'); hold on
%         plot(0:Hplot-1,xfFedOD_SHOCKBASED(iVarToPlotInd,1:Hplot,iShocksToUse),'bd-'); hold on
        plot(0:Hplot-1,xfFedOD_AH(iVarToPlotInd,1:Hplot,iShocksToUse),'c+-'); hold on
%         plot(0:Hplot-1,xfFedOD(iVarToPlotInd,1:Hplot,iShocksToUse),'gv-'); hold on
        title([varsToPlot{iVarToPlot,1},' - ',shocksToUse{iShocksToUse,1}])
    end
    legendEntries = {...
        'Taylor rule'
        'Discretion analytical OD'
%         'Discretion - Fed algorithm shock based'
        'Discretion - Fed algorithm AH'
%         'Discretion - Fed algorithm'
        };
    legend(legendEntries,'Location','SouthEast')
end