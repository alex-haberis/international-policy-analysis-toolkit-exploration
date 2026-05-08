
%% ########################################################################
% ################ Constrained Optimal Policy Projections ################
% ########################################################################
%
% **de Groot, O., F. Mazelis, R. Motto, A. Ristiniemi**
% "A Toolkit for Computing Constrained Optimal Policy Projections (COPPs)"
% This  version: 1.0
%__________________________________________________________________________
%% ########################################################################
% ##################             Preamble               ##################
% ########################################################################
 
clear;
clc;

% Add toolkit to matlab path
restoredefaultpath;
addpath('Toolkit');
addpath('C:/dynare/4.5.6/matlab')



%% ########################################################################
% ##################        Required user input         ##################
% ########################################################################
 
% Model details
params.ModelDirectory         = 'Models/Gali07bookSimpleNKwithIndexation'; %'Models/FRBUS_mcap';
params.ModelFilename          = 'Gali07bookSimpleNKwithIndexation'; %'FRBUS_mcap';
params.PlannerDiscountFactor  = 'beta';

% Target variables and policy variables
params.LossFunctionVariables       = {'pinfqd';'yegap'}; % {'core';'urate';'delrff'};
params.PolicyInstrumentsAndShocks  = {'r','etamp'}; % {'rff' ,'eradd'};

% Timeseries
params.PastPeriods          = 1;  
% pramas.T_full               = 100; % How far into the future to roll the forecast forward.
% params.plotting.first_date  = datetime(2001,01,01); % Set the first date of the series
% params.plotting.freq        = 'quarter'; % Frequency of data (month/quarter/year)


%% ########################################################################
% ##################        Optional user input         ##################
% ########################################################################
 

% Loss function weights
beta = 0.99; % Discount factor
phi = 1; % Frisch elasticity of labour supply
theta = 0.666; % Price stickiness
alpha = 0.3333; % Capital share
epsilon = 6; % Elasticity of subst across different products
sigma = 1; % Intertemporal elasticity of substitution
phipinf = 1.5; % TR weight on inflation
phiygap = 0.125; % TR weight on output gap
rhou = 0.9; % eps persistence
rhog = 0.9; % g persistence
rhoa = 0.9; % mu persistence
phir = 0; % TR smoothing
TFP = 1; % SS TFP
gs = 0.2; % Gov spending in Y
gamma = 0; % Price indexation
bigtheta = (1-alpha)/(1-alpha+alpha*epsilon);
lambda = (((1-theta*beta)*(1-theta))/theta)*bigtheta;
mubar = epsilon/(epsilon-1);
tau = (mubar-1)/mubar;
Yss = TFP*(((1-alpha)*(1-gs)^(-sigma))/(mubar*(1-tau)))^((phi+alpha)/(phi+alpha+sigma*(1-alpha)));
Gss = gs*Yss;
Css = Yss-Gss;
kappa =  lambda*(sigma*(Yss/Css)+(phi+alpha)/(1-alpha));

params.LossFunctionWeights = [1,kappa/epsilon];

params.T_loss = 100;

% Discretion
%params.PolicyType = 'DIS';


% Time series and plotting
params.plotting.P_past = 1;


%% ########################################################################
% #########        No user input required below this line        #########
% ########################################################################

%% Set non-user defined values to default
params = SetRemainingParameters(params);

%% Solve for the policy projections
projections = SolveCOPPs(params);

%% Plot everything
PlotCOPPs(projections, params);
