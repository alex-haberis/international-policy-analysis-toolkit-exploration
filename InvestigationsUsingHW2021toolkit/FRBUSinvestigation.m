%% MANAGE WORKSPACE, FILE SYSTEM AND PATH
clear;
clc;
close all;
delete('*.asv');
doPathManagement = true; 
% Setting to false gives big speed improvements if running code from home...
% ... obviously it has to be set to true for the first run!
if doPathManagement
    restoredefaultpath;
    MAPScodeDir = 'N:\PolicyAdvisors\RichardHarrison\MAPS2019';
    addpath(genpath(MAPScodeDir));
    addpath('Helpers')
    addpath('ModelsAndAddOns');
end

%% INPUTS

FRBUSfileName = 'FRBUS.maps';
FRBUSv2022fileName = 'FRBUSv2022mcap_withObservables_Dec25SEPss.maps';

H = 20;
S = 0;

%% CREATE MODELS
FRBUS = create_model(FRBUSfileName);
FRBUSv2022 = create_model(FRBUSv2022fileName);
% clc
% FRBUSv2022_withObs = create_model('FRBUSv2022_withObservables.maps');

%% VARIABLE AND SHOCK INFO
% rff         	federal funds rate
% lur         	civilian unemployment rate (break adjusted)
% picnia      	inflation rate, personal consumption expenditures, cw
% xgdp_l      	log of gdp, cw 2012$

% e0            monetary policy shock
[xMnems,zMnems] = unpack_model(FRBUSv2022,{'xMnems';'zMnems'});

%% COMPUTE MAPS IRFS
zImpulseMnems = 'e0';
[~,xir] = compute_impulse_responses(FRBUSv2022,H,S,zImpulseMnems);

%% LOAD DYNARE IRFS
load('Results/FRBUSe0irf_Dynare.mat')

%% PLOT IRF
varsToPlot = {'rff';'lur';'picnia';'xgdp_l'};
nVarsToPlot = size(varsToPlot,1);
varsToPlotInd = lookup_index_numbers_in_string_array(xMnems,varsToPlot);
close all
figure
for iVarToPlot = 1:nVarsToPlot
    subplot(2,2,iVarToPlot)
    MAPSplotData = xir(varsToPlotInd(iVarToPlot,1),:);
    DYNAREplotData = xDynare(iVarToPlot,1:20);
    plot(0:H-1,MAPSplotData,'-bx'); hold on
    plot(0:H-1,DYNAREplotData,'r'); hold on
    title(varsToPlot(iVarToPlot,1))
end
legend({'MAPS';'Dynare'})