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
modelFileName = 'FRBUSv2022mcap_withObservables_Dec25SEPss.maps'; %'3eqNKexample.maps';
polShkMnem = 'e0'; %'vm';
realShockMnem = 'fiscal_aerr';
H = 100;

% COUNTERFACTUAL RULE INFO
phir = 0.85;
phipi = 3;
phix = 1;

% MW implementation
ruleTildeMnems = {'rff';'rfflag';'picx4';'xgap2'};  
%{'rff';'picx4';'xgap2'}; 
%{'rff';'rfflag';'picx4';'xgap2'};  

ruleTildeCoeffs = [-1,phir,(1-phir)*phipi,(1-phir)*phix];   
%[-1,phipi,phix]; 
%[-1,phir,(1-phir)*phipi,(1-phir)*phix];   

% MAPS implementation
ruleTildeCoeffMnems = {'phir';'phipi';'phix'};
ruleTildeCoeffVals = [phir;phipi;phix];

%% CREATE MODEL
ModelBaseline = create_model(modelFileName);
[B,PHI,F,HC,xMnems,zMnems,xEqNames,theta,thetaMnems] = unpack_model(...
    ModelBaseline,...
    {'B','PHI','F','HC','xMnems','zMnems','xEqNames','theta','thetaMnems'});
[nx,nz] = size(PHI);

%% CREATE ANTICIPATED SHOCK MULTIPLIER MATRIX
aMultMatHat_I1 = create_ant_shock_mult_mat_for_specific_vars(ModelBaseline,...
    polShkMnem,ruleTildeMnems,H);
% aMultMatHat_I2 = create_ant_shock_mult_mat_for_specific_vars_I2(ModelBaseline,...
%     polShkMnem,ruleTildeMnems,H);

%% CREATE COUNTERFACTUAL RULE - PERIOD-t VECTOR
Atilde = ruleTildeCoeffs;

%% USEFUL RULE INFO
ruleVarInd = lookup_index_numbers_in_string_array(xMnems,ruleTildeMnems);
nRuleVars = size(ruleTildeMnems,1);

%% CREATE COUNTERFACTUAL RULE MATRIX - IMPLEMENTATION 1
AtildeMat_I1 = zeros(H,nRuleVars*H);
for t = 1:H
    for iRuleVar = 1:nRuleVars
        colInd = H*(iRuleVar-1)+t;
        AtildeMat_I1(t,colInd) = Atilde(1,iRuleVar);
    end
end

%% CREATE COUNTERFACTUAL RULE MATRIX - IMPLEMENTATION 2
% AtildeMat_I2 = zeros(H,nRuleVars*H);
% for t = 1:H
%     AtildeMat_I2(t,1+nRuleVars*(t-1):nRuleVars*t) = Atilde;
% end

%% COMPUTE IMPULSE RESPONSES
[~,xirf_base] =  compute_impulse_responses(ModelBaseline,H,0,realShockMnem);

%% VECTORISE THE IRFS - IMPLEMENTATION 1
xhatBaseT = xirf_base(ruleVarInd,:)';
xhatBaseVec_I1 = xhatBaseT(:);

%% VECTORISE THE IRFS - IMPLEMENTATION 2
% xhatBase = xirf_base(ruleVarInd,:);
% xhatBaseVec_I2 = xhatBase(:);

%% COMPUTE ANTICIPATED MONETARY POLICY SHOCKS
nu_I1 = -(AtildeMat_I1*aMultMatHat_I1)\AtildeMat_I1*xhatBaseVec_I1;
% nu_I2 = -(AtildeMat_I2*aMultMatHat_I2)\AtildeMat_I2*xhatBaseVec_I2;

%% COMPUTE COUNTERFACTUAL WITH ANTICIPATED POLICY SHOCKS
xT = zeros(nx,1);
shocksToUse = [1,H/2,H];
nShocksToUse = size(shocksToUse,2);
xirf_tilde_MW_I1 = cell(nShocksToUse,1);
% xirf_tilde_MW_I2 = cell(nShocksToUse,1);
polShkInd = lookup_index_numbers_in_string_array(zMnems,polShkMnem);
for iShocksToUse = 1:nShocksToUse
    shocksToUseInd = shocksToUse(1,iShocksToUse);
    Shocks_I1.anticipated = zeros(nz,H);
%     Shocks_I2.anticipated = zeros(nz,H);
    Shocks_I1.anticipated(polShkInd,1:shocksToUseInd) = nu_I1(1:shocksToUseInd,:)';
%     Shocks_I2.anticipated(polShkInd,1:shocksToUseInd) = nu_I2(1:shocksToUseInd,:)';
    xirf_tilde_MW_marg_I1 = project_LSS_model_variables(B,PHI,F,xT,Shocks_I1);
%     xirf_tilde_MW_marg_I2 = project_LSS_model_variables(B,PHI,F,xT,Shocks_I2);
    xirf_tilde_MW_I1{iShocksToUse,1} = xirf_base + xirf_tilde_MW_marg_I1;
%     xirf_tilde_MW_I2{iShocksToUse,1} = xirf_base + xirf_tilde_MW_marg_I2;
end


%% CREATE MODEL WITH COUNTERFACTUAL POLICY RULE
ModelTilde = update_parameters_and_resolve_LSS_model(...
    ModelBaseline,ruleTildeCoeffVals,ruleTildeCoeffMnems);
[~,xirf_tilde] =  compute_impulse_responses(...
    ModelTilde,H,0,realShockMnem);

%% PLOT IRFS
varsToPlotMnems = ruleTildeMnems;
nVarsToPlot = size(varsToPlotMnems,1);
varsToPlotInd = lookup_index_numbers_in_string_array(xMnems,varsToPlotMnems);
close all
figure
for iShocksToUse = 1:nShocksToUse
    for iVarToPlot = 1:nVarsToPlot
        subPlotInd = iVarToPlot+nVarsToPlot*(iShocksToUse-1);
        subplot(nShocksToUse,nVarsToPlot,subPlotInd)
        plot(0:H-1,xirf_base(varsToPlotInd(iVarToPlot,1),:),'g:'); hold on
        plot(0:H-1,xirf_tilde(varsToPlotInd(iVarToPlot,1),:),'ro-'); hold on
        plot(0:H-1,xirf_tilde_MW_I1{iShocksToUse,1}(varsToPlotInd(iVarToPlot,1),:),'bx'); hold on
%         plot(0:H-1,xirf_tilde_MW_I2{iShocksToUse,1}(varsToPlotInd(iVarToPlot,1),:),'cs'); hold on
        title([varsToPlotMnems{iVarToPlot,1},' : anticipated pol shocks used = ',num2str(shocksToUse(1,iShocksToUse))])
    end
end
legend({...
    'Baseline'
    'Exact counterfactual rule'
    'McKay & Wolf (2023) implementation 1 of counterfactual rule'
%     'McKay & Wolf (2023) implementation 2 of counterfactual rule' ...
    })