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
    addpath('ModelsAndAddOns');
    addpath('Functions');
end

%% INPUTS
modelFileName = 'Gali07bookSimpleNK.maps';
polShkMnem = 'etamp';
TFPshockMnem = 'etaa';
H = 100;
polRuleName = 'TR';
phipiMnem =  'phipinf';
phipinfScaling = 2;


%% CREATE MODEL
ModelBaseline = create_model(modelFileName);
[B,PHI,F,HC,xMnems,zMnems,xEqNames,theta,thetaMnems] = unpack_model(...
    ModelBaseline,...
    {'B','PHI','F','HC','xMnems','zMnems','xEqNames','theta','thetaMnems'});
[nx,nz] = size(PHI);

%% CREATE BASELINE POLICY RULE COEFFICIENTS VECTOR
polRuleInd = lookup_index_numbers_in_string_array(xEqNames,polRuleName);
AbaseAll = HC(polRuleInd,:);
polRuleVarInd = find(not(AbaseAll==0));
AbaseMin = HC(polRuleInd,polRuleVarInd);
nRuleVars = size(AbaseMin',1);

%% COMPUTE IMPULSE RESPONSES
[~,xirf_base] =  compute_impulse_responses(ModelBaseline,H,0,TFPshockMnem);

%% VECTORISE THE IRFS
xBaseMinT = xirf_base(polRuleVarInd,:)';
xBaseMin = xirf_base(polRuleVarInd,:);
xBaseMinVec = xBaseMin(:);

%% CREATE IRFS TO SEQUENCE OF ANTICIPATED MONETARY POLICY SHOCKS
polRuleVarIndVec = nan(nRuleVars*H,1);
thetaNu_alt = create_anticipated_shock_multiplier_mat_alt(...
    ModelBaseline,polShkMnem,H);
for t = 1:H
    tpolRuleVarInd = polRuleVarInd'+nx*(t-1);
    polRuleVarIndVec(1+nRuleVars*(t-1):nRuleVars*t) = tpolRuleVarInd;
end
thetaNuMin = thetaNu_alt(polRuleVarIndVec,:);

%% CREATE COUNTERFACTUAL POLICY RULE EFFICIENTS VECTOR
polRuleVarMnems = xMnems(polRuleVarInd,1);
pinfInd = lookup_index_numbers_in_string_array(...
    polRuleVarMnems,'pinf');
ACFmin = AbaseMin;
ACFmin(1,pinfInd) = phipinfScaling*AbaseMin(1,pinfInd);

%% CREATE COUNTERFACTUAL RULE COEFFICIENTS MATRIX
ACFminMat = zeros(H,nRuleVars*H);
for t = 1:H
    ACFminMat(t,1+nRuleVars*(t-1):nRuleVars*t) = ...
        ACFmin;
end

%% COMPUTE ANTICIPATED MONETARY POLICY SHOCKS
nu = -(ACFminMat*thetaNuMin)\ACFminMat*xBaseMinVec;

%% COMPUTE COUNTERFACTUAL WITH ANTICIPATED POLICY SHOCKS
xT = zeros(nx,1);
shocksToUse = [1,30,H];
nShocksToUse = size(shocksToUse,2);
xirf_countFact_MW = cell(nShocksToUse,1);
xirf_countFact_MW_min = cell(nShocksToUse,1);
xirf_countFact_MW_min_direct = cell(nShocksToUse,1);
for iShocksToUse = 1:nShocksToUse
    Shocks.anticipated = zeros(nz,H);
    polShkInd = lookup_index_numbers_in_string_array(zMnems,polShkMnem);
    shocksToUseInd = shocksToUse(1,iShocksToUse);
    Shocks.anticipated(polShkInd,1:shocksToUseInd) = nu(1:shocksToUseInd,:)';
    xirf_countFact_MW_marg = project_LSS_model_variables(B,PHI,F,xT,Shocks);
    xirf_countFact_MW{iShocksToUse,1} = xirf_base+xirf_countFact_MW_marg;
    xirf_countFact_MW_min{iShocksToUse,1} = xirf_base(polRuleVarInd,:)+xirf_countFact_MW_marg(polRuleVarInd,:);
    xirf_countFact_MW_min_direct_vec = xBaseMinVec + thetaNuMin(:,1:shocksToUseInd)*nu(1:shocksToUseInd,1);
    xirf_countFact_MW_min_direct{iShocksToUse,1} = reshape(xirf_countFact_MW_min_direct_vec',nRuleVars,H);
end


%% CREATE MODEL WITH COUNTERFACTUAL POLICY RULE
phipinfInd = lookup_index_numbers_in_string_array(thetaMnems,phipiMnem);
phipinfBase = theta(phipinfInd,1);
phipinfCounterfactual = phipinfScaling*phipinfBase;
ModelCounterfactual = update_parameters_and_resolve_LSS_model(...
    ModelBaseline,phipinfCounterfactual,phipiMnem);
[~,xirf_counterfactual] =  compute_impulse_responses(...
    ModelCounterfactual,H,0,TFPshockMnem);

%% PLOT IRFS
varsToPlotMnems = {'pinf';'yngap';'r'};
nVarsToPlot = size(varsToPlotMnems,1);
varsToPlotInd = lookup_index_numbers_in_string_array(xMnems,varsToPlotMnems);
close all
figure
for iShocksToUse = 1:nShocksToUse
    for iVarToPlot = 1:nVarsToPlot
        subPlotInd = iVarToPlot+nVarsToPlot*(iShocksToUse-1);
        subplot(nShocksToUse,nVarsToPlot,subPlotInd)
        plot(0:H-1,xirf_base(varsToPlotInd(iVarToPlot,1),:),'gs:'); hold on
        plot(0:H-1,xirf_counterfactual(varsToPlotInd(iVarToPlot,1),:),'ro-'); hold on
        plot(0:H-1,xirf_countFact_MW{iShocksToUse,1}(varsToPlotInd(iVarToPlot,1),:),'bx'); hold on
        title([varsToPlotMnems{iVarToPlot,1},' : anticipated pol shocks used = ',num2str(shocksToUse(1,iShocksToUse))])
    end
end
legend({...
    'Baseline', ...
    'Exact counterfactual rule', ...
    'McKay & Wolf (2023) implementation of counterfactual rule'})