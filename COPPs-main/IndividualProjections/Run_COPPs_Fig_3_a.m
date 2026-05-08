%% ########################################################################
%% ################ Constrained Optimal Policy Projections ################
%% ########################################################################
%
% **de Groot, O., F. Mazelis, R. Motto, A. Ristiniemi**
% "A Toolkit for Computing Constrained Optimal Policy Projections (COPPs)"
% This  version: 1.0
%__________________________________________________________________________
%% ########################################################################
%% ##################             Preamble               ##################
%% ########################################################################
%% 
clear;
clc;

% Add toolkit to matlab path 
addpath('C:\dynare\4.5.6\matlab')
addpath('..\Toolkit');

%% ########################################################################
%% ##################        Required user input         ##################
%% ########################################################################
%% 

% Model details
params.ModelDirectory         = '..\Models\GaliNK3';
params.ModelFilename          = 'GaliNK3_costpush_per';
params.PlannerDiscountFactor  = 'beta';

% Target variables and policy variables
params.LossFunctionVariables       = {'pinf';'og'};
params.PolicyInstrumentsAndShocks  = {'r','er'};

% Timeseries
params.PastPeriods                 = 50;  

%% ########################################################################
%% ##################        Optional user input         ##################
%% ########################################################################
%%
% Forward guidance
params.alpha    = 1;

params.T_loss   = 60;
params.H_policy = 60;

beta    = 0.99;
sigma   = 1;
phi     = 1;
alpha   = 1/3;
epsilon = 6;
eta     = 4;
theta   = 2/3;
phi_pi  = 1.5;
phi_y   = 0.5/4;
PSI_yan = (1+phi)/(sigma*(1-alpha)+phi+alpha);
THETA   = (1-alpha)/(1-alpha+alpha*epsilon);
lambda  = (1-theta)*(1-beta*theta)*THETA/theta;
kappa   = lambda*(sigma+(phi+alpha)/(1-alpha));

epsilon = 6;
alpha_x = kappa/epsilon;

params.LossFunctionWeights = [1,alpha_x];

params.plotting.NoPlot     = 1;
params.plotting.VarsToPlot = {...
    'pinf_ann',[-2,10],'Inflation'  ;...
    'og'      ,[-8,2] ,'Output gap' ;...
    'r_ann'   ,[-4,12],'Policy rate';...
    };

%% ########################################################################
%% #########        No user input required below this line        #########
%% ########################################################################
%% Set non-user defined values to default
params = SetRemainingParameters(params);

%% Solve for the policy projections
projections = SolveCOPPs(params);

%% Plot everything
params.plotting.P_past   = 4;
params.plotting.P_future = 25;
PlotCOPPs(projections, params);
