%% MANAGE WORKSPACE, FILE SYSTEM AND PATH
clear;
clc;
close all;
delete('*.asv');
doPathManagement = true; 
if doPathManagement
    restoredefaultpath;
    MAPScodeDir = 'N:\PolicyAdvisors\RichardHarrison\MAPS2019';
    addpath(genpath(MAPScodeDir));
    addpath(genpath('N:\PolicyAdvisors\RichardHarrison\Research\zzzArchive\HarrisonWaldron\ReplicationCode\Toolkit'))
    addpath('ModelsAndAddOns');
    addpath('DiscretionCode_WorkingPrototype');
    addpath('Functions')
end

%% INPUTS
modelFileNameTR = 'Gali07bookSimpleNKwithIndexation.maps'; %'3eqNKexample.maps';

% Sim info
H = 100;
shocksToUse = {'etaa';'etau';'etag'};
shockSizes = [1;1;-1];

% Persistence of the shocks
rhoMnems = {'rhou';'rhog';'rhoa'};
rhoVals = [0.9;0.9;0.9];
% Indexation parameter
gammaVal = 0.5;

% Info for HW toolkit
policyEqName = 'TR'; 
policyVarMnem = 'r'; 
policyVarWeight = 0;
policyShockMnem = 'etamp'; 
objVarMnems = {'pinfqd';'yegap'}; 
optPolBeta = 0.99;

% Options for Fed algorithm
InfoStructure.objFunVariables =  objVarMnems;
InfoStructure.discFactor = optPolBeta;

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
ModelOD = modify_model_from_struct(ModelTR,...
    'ModifyDiscretionAnalyticalFOCzlb.maps');

% Modify to replace Taylor rule with analytical ODs for commitment,
% including subject to the ZLB:
ModelOC = modify_model_from_struct(ModelTR,...
    'ModifyCommitmentAnalyticalFOCzlb.maps');


%% UNPACK MODELS
[xMnemsTR,zMnemsTR,Btr,PHItr,Ftr] = unpack_model(ModelTR,...
    {'xMnems','zMnems','B','PHI','F'});
[nxtr,nztr] = size(PHItr);

[xMnemsOD,zMnemsOD,BOD,PHIOD,FOD,thetaMnemsOD,thetaOD,ssMnemsOD,...
    ssOD,HBOD,HCOD,HFOD,PSIOD,xEqNamesOD] = unpack_model(ModelOD,{...
    'xMnems','zMnems','B','PHI','F','thetaMnems','theta','ssMnems','ss',...
    'HB','HC','HF','PSI','xEqNames'});
[nxOD,nzOD] = size(PHIOD);

[xMnemsOC,zMnemsOC,BOC,PHIOC,FOC,thetaMnemsOC,thetaOC,ssMnemsOC,...
    ssOC,HBOC,HCOC,HFOC,PSIOC,xEqNamesOC] = unpack_model(ModelOC,{...
    'xMnems','zMnems','B','PHI','F','thetaMnems','theta','ssMnems','ss',...
    'HB','HC','HF','PSI','xEqNames'});
[nxOC,nzOC] = size(PHIOC);

%% Ex0RACT PARAM INFO FROM OD MODEL FOR USE IN FED ALGORITHM
paramMnemsOD = [thetaMnemsOD;ssMnemsOD];
paramsOD = [thetaOD;ssOD];
betaInd = lookup_index_numbers_in_string_array(paramMnemsOD,'beta');
kappaInd = lookup_index_numbers_in_string_array(paramMnemsOD,'kappa');
epsilonInd = lookup_index_numbers_in_string_array(paramMnemsOD,'epsilon');
beta = paramsOD(betaInd,1);
kappa = paramsOD(kappaInd,1);
epsilon = paramsOD(epsilonInd,1);

%% PRODUCE IRFS FOR SHOCKS
nShocksToUse = size(shocksToUse,1);

shockInd = lookup_index_numbers_in_string_array(zMnemsTR,shocksToUse);
shockODind = lookup_index_numbers_in_string_array(zMnemsOD,shocksToUse);
shockOCind = lookup_index_numbers_in_string_array(zMnemsOC,shocksToUse);

x0 = zeros(nxtr,1);
x0OD = zeros(nxOD,1);
x0OC = zeros(nxOC,1);

xirfTR = nan(nxtr,H,nShocksToUse);
xirfOD = nan(nxOD,H,nShocksToUse);
xirfOC = nan(nxOC,H,nShocksToUse);

for iShockToUse = 1:nShocksToUse
    Shocks.unanticipated = zeros(nztr,H);
    ShocksOD.unanticipated = zeros(nzOD,H);
    ShocksOC.unanticipated = zeros(nzOC,H);

    iShockInd = shockInd(iShockToUse,1);
    iShockODInd = shockODind(iShockToUse,1);
    iShockOCInd = shockOCind(iShockToUse,1);
    
    Shocks.unanticipated(iShockInd,1) = shockSizes(iShockToUse,1);
    ShocksOD.unanticipated(iShockInd,1) = shockSizes(iShockToUse,1);
    ShocksOC.unanticipated(iShockInd,1) = shockSizes(iShockToUse,1);
    
    xirfTR(:,:,iShockToUse) = project_LSS_model_variables(...
        Btr,PHItr,Ftr,x0,Shocks);
    xirfOD(:,:,iShockToUse) = project_LSS_model_variables(...
        BOD,PHIOD,FOD,x0OD,ShocksOD);
    xirfOC(:,:,iShockToUse) = project_LSS_model_variables(...
        BOC,PHIOC,FOC,x0OC,ShocksOC);
end


%% SOLVE AND PROJECT UNDER OPTIMAL DISCRETION USING HW TOOLKIT
% Opt pol info
OptPolInfoHW = struct;
OptPolInfoHW.policyEqNames = {policyEqName};
OptPolInfoHW.policyShockMnems = policyShockMnem;
OptPolInfoHW.instrumentMnems = {policyVarMnem};
OptPolInfoHW.instrumentWeights = policyVarWeight;
OptPolInfoHW.objVarMnems = objVarMnems;
OptPolInfoHW.objVarWeights = [1;kappa/epsilon];
OptPolInfoHW.beta = optPolBeta;

%% SOLVE UNDER OPTIMAL COMMITMENT
[ModelOC,OptPolInfo] = create_LSS_model_with_OC_policy(ModelTR,OptPolInfoHW);
[xMnemsOCHW,zMnemsOCHW,BOCHW,PHIOCHW,FOCHW] = unpack_model(ModelOC,{...
    'xMnems','zMnems','B','PHI','F'});
[nxOCHW,nzOCHW] = size(PHIOCHW);

% Set up stuff for IRFs
x0OCHW = zeros(nxOCHW,1);
ShocksOCHW = struct;
ShocksOCHW.anticipated = zeros(nzOCHW,H);
xirfOCHW = nan(nxOCHW,H,nShocksToUse);

% Compute IRFs
for iShockToUse = 1:nShocksToUse
    fprintf('Solving optimal commitment projection ... ');

    iShockInd = shockInd(iShockToUse,1);
    
    ShocksOCHW.unanticipated = zeros(nzOCHW,H);
    ShocksOCHW.unanticipated(iShockInd,1) = shockSizes(iShockToUse,1);
    
    xirfOCHW(:,:,iShockToUse) = project_LSS_model_variables(...
        BOCHW,PHIOCHW,FOCHW,x0OCHW,ShocksOCHW);

    fprintf('done! \n');
end


%% OD options
ODoptions.Projection.BPY.reportProgress = true;
ODoptions.Projection.BPY.useBestOnNonConvergence = true;
ODoptions.Solution.Algorithm.tol = 1e-10;
% Set up stuff for IRFs
x0ODHW = zeros(nxtr,1);
ShocksODHW = struct;
ShocksODHW.anticipated = zeros(nztr,H);
xirfODHW = nan(nxtr,H,nShocksToUse);
% Compute IRFs
for iShockToUse = 1:nShocksToUse
    iShockInd = shockInd(iShockToUse,1);
    ShocksODHW.unanticipated = zeros(nztr,H);
    ShocksODHW.unanticipated(iShockInd,1) = shockSizes(iShockToUse,1);
    fprintf('Solving optimal discretion projection ... ');
    if iShockToUse == nShocksToUse
        [xirfODHW(:,:,iShockToUse),ModelODHW] = compute_ODPP(...
            ModelTR,OptPolInfoHW,x0,ShocksODHW,ODoptions);
    else
        xirfODHW(:,:,iShockToUse) = compute_ODPP(...
            ModelTR,OptPolInfoHW,x0,ShocksODHW,ODoptions);
    end
    fprintf('done! \n');
end


%% CREATE WELFARE WEIGHTS MATRIX
xMnems = xMnemsTR;
welfVarMnems = OptPolInfoHW.objVarMnems;
welfVarWeights = OptPolInfoHW.objVarWeights;

nWelfVars = size(welfVarMnems,1);

% CONSTRUCT INSTANTANEOUS LAMBDA MATRIX
LAMBDAinst = diag(welfVarWeights);

% CONSTRUCT MATRIX FOR DISCOUNTING
bigBeta = (beta.^(0:H-1));
discountMat = diag(bigBeta);

% CONSTRUCT LAMDBA MATRIX FOR ALL t = 1,2,...,H
eyeH = eye(H);
LAMBDA = zeros(nWelfVars*H,nWelfVars*H);
for iWelfVar = 1:nWelfVars
    LAMBDA(1+(iWelfVar-1)*H:H*iWelfVar,1+(iWelfVar-1)*H:H*iWelfVar) = ...
        discountMat.*LAMBDAinst(iWelfVar,iWelfVar)*eyeH;
end

% IMPLEMENTATION 2
eyeNwelfVars = eye(nWelfVars);
LAMBDA_I2 = zeros(nWelfVars*H,nWelfVars*H);
for t = 1:H
    LAMBDA_I2(1+(t-1)*nWelfVars:nWelfVars*t,1+(t-1)*nWelfVars:nWelfVars*t) = ...
        discountMat(t,t).*LAMBDAinst;
end

%% ANTICIPATED SHOCKS MULTIPLIER MATRIX
aMultMat = create_ant_shock_mult_mat_for_specific_vars(ModelTR,'etamp',welfVarMnems,H); 
aMultMat_I2 = create_ant_shock_mult_mat_for_specific_vars_I2(ModelTR,'etamp',welfVarMnems,H); 
aMultMatT = aMultMat';
aMultMatAll = create_anticipated_shock_multiplier_mat(ModelTR,'etamp',H); 

etampInd = lookup_index_numbers_in_string_array(zMnemsTR,'etamp');
ShocksTR.anticipated = zeros(nztr,H);
ShocksTR.anticipated(etampInd,2) = 1;
ShocksTR.unanticipated = zeros(nztr,H);
x_MP_tPlus1 = project_LSS_model_variables(...
        Btr,PHItr,Ftr,x0,ShocksTR);
objVarInd = lookup_index_numbers_in_string_array(xMnemsTR,welfVarMnems);
x_MP_tPlus1_objVar = x_MP_tPlus1(objVarInd,:);

%% CREATE BASELINE PROJECTION
% Use markup shock in Taylor rule model
welfVarInd = lookup_index_numbers_in_string_array(xMnems,welfVarMnems);
xBaseline = xirfTR(:,:,2);
xBaselineT = xBaseline(welfVarInd,:)';
xbar = xBaselineT(:);

xBaseline_I2 = xBaseline(welfVarInd,:);
xbar_I2 = xBaseline_I2(:);



%% COMPUTE SHOCKS FOR COMMITMENT
D0 = -(aMultMat'*LAMBDA*aMultMat)\(aMultMat'*LAMBDA);
deltaStar = D0*xbar;

D0_I2 = -(aMultMat_I2'*LAMBDA_I2*aMultMat_I2)\(aMultMat_I2'*LAMBDA_I2);
deltaStar_I2 = D0_I2*xbar_I2;

% are_data_the_same(deltaStar,deltaStar_I2,1e-14)

%% CREATE PREFERENCE SHIFT MAP
DeltaD0_I2 = nan(H,nWelfVars*(H));
DeltaD0_I2(:,1:nWelfVars) = D0_I2(:,1:nWelfVars) - zeros(H,nWelfVars);
for t = 2:H
    DeltaD0_I2(:,nWelfVars*(t-1)+1:nWelfVars*(t-1)+nWelfVars) = ...
        D0_I2(:,nWelfVars*(t-1)+1:nWelfVars*(t-1)+nWelfVars)-...
        D0_I2(:,nWelfVars*(t-2)+1:nWelfVars*(t-2)+nWelfVars);
end

%% COMPUTE SHOCKS FOR DISCRETION
xWelfVarT = zeros(nWelfVars,1);
deltaStarTau_I2 = deltaStar_I2 + DeltaD0_I2*[xWelfVarT',xbar_I2(1:end-nWelfVars,:)']';


%% COMPUTE DISCRETION USING FED ALGORITHM
clc
% Options for Fed algorithm
lossInfo.lossVarMnems =  objVarMnems;
lossInfo.lossVarWeights = [1;kappa/epsilon];
lossInfo.beta = optPolBeta;
instrumentInfo.instMnem = policyVarMnem;
instrumentInfo.shockMnem = policyShockMnem;
solveOptions.M = 20;            % Number of periods at the "tail" of the simulation
solveOptions.vTol = 1e-10;      % 1e-05; % Tolerance for checking convergence of anticipated shocks
solveOptions.xTol = 1e-10;      % 1e-05; % Tolerance for checking convergence of endogenous vbls
solveOptions.lossTol = 1e-10;   % Tolerance for checking convergence of loss 
solveOptions.maxIter = 10000;   % 5000; % Max number of iterations
solveOptions.dampingFactor = 0; % Weight placed on last iteration guesses
verboseOutput = false;
% Project
xfFedOD_AH = nan(nxtr,H,nShocksToUse);
xfFedOD = nan(nxtr,H,nShocksToUse);
xfFedOD_SHOCKBASED = nan(nxtr,H,nShocksToUse);
Vtotals = nan(1,H,nShocksToUse);
for iShockToUse = 1:nShocksToUse
%     [xfFedOD_AH(:,:,iShockToUse),Vtotals(1,:,iShockToUse),~] = ...
%         produce_optimal_discretion_forecast_AH(...
%         ModelTR,xirfTR(:,:,iShockToUse),instrumentInfo,...
%         lossInfo,solveOptions,verboseOutput);
%     [xfFedOD(:,:,iShockToUse),Vtotals(1,:,iShockToUse),~] = ...
%         produce_optimal_discretion_forecast_AH(...
%         ModelTR,xirfTR(:,:,iShockToUse),instrumentInfo,...
%         lossInfo,solveOptions,verboseOutput);
    [xfFedOD_SHOCKBASED(:,:,iShockToUse),Vtotals(1,:,iShockToUse),~] = ...
        produce_optimal_discretion_forecast_AH(...
        ModelTR,xirfTR(:,:,iShockToUse),instrumentInfo,...
        lossInfo,solveOptions,verboseOutput);
%     FedAlg_AH_AndFOCirfsMatch = are_data_the_same(...
%         xfFedOD_AH(:,:,iShockToUse),xirfOD(1:nxtr,:,iShockToUse),1e-2)
%     FedAlg_AndFOCirfsMatch = are_data_the_same(...
%         xfFedOD(:,:,iShockToUse),xirfOD(1:nxtr,:,iShockToUse),1e-2)
    FedAlg_SHOCKBASED_AndFOCirfsMatch = are_data_the_same(...
        xfFedOD_SHOCKBASED(:,:,iShockToUse),xirfOD(1:nxtr,:,iShockToUse),1e-2)
end

%% PROJECT WITH POLICY SHOCKS
clear ShocksOD ShocksOC
x0 = zeros(nxtr,1);
polShkInd = lookup_index_numbers_in_string_array(zMnemsTR,'etamp');

ShocksOCSS.anticipated = zeros(nztr,H);
ShocksOCSS.anticipated(polShkInd,:) = deltaStar_I2';
xOCSS_marg = project_LSS_model_variables(Btr,PHItr,Ftr,x0,ShocksOCSS);
xOCSS = xBaseline + xOCSS_marg;
xOC = xirfOC(:,:,2);
xOCHW = xirfOCHW(:,:,2);

ShocksTCBM.anticipated = zeros(nztr,H);
ShocksTCBM.anticipated(polShkInd,:) = deltaStarTau_I2';
xODBM_marg = project_LSS_model_variables(Btr,PHItr,Ftr,x0,ShocksTCBM);
xODBM = xBaseline + xODBM_marg;
xOD = xirfOD(:,:,2);
xODHW = xirfODHW(:,:,2);

