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
    addpath('C:\dynare\4.5.6\matlab')
end

%% RUN DYNARE MODEL
dynare runmod_mcap

%% GATHER IRF
xDynare = [...
    rff_e0'
    lur_e0'
    picnia_e0'
    xgdp_l_e0'];

%% SAVE DYNARE IRF
save('N:\Users\932731\InternationalOptimalPolicy\FRBUSe0irf_Dynare.mat','xDynare')