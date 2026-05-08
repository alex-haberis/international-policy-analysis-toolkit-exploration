%% TIDY WORKSPACE AND SET PATHS FOR CODE
% This script prepares the workspace and MATLAB path for the main codes.

%% TIDY UP THE WORKING FOLDER & SCREEN
clear variables;
close all;
delete('*.asv');
clc;

%% PATH MANAGEMENT
% Clear path and add MAPS
restoredefaultpath;
MAPScodeDir = '\\researchhub\files\NewNormalProject\MAPS2019'; 
addpath(genpath(MAPScodeDir));

%% SPECIFY THE FULL SERVER NAMED PATH OF THE DIRECTORIES
localDriveAlias = 'N:';
localDriveServerName = '\\MAFP-NWSRV\DATA'; % 

%% ADD DIRECTORIES
ToolkitCodeDir = [localDriveServerName '\DIV1\STRATEGYTEAM\'...
    'POLICYANALYSIS\2022_1_Feb\BankRateOnHold\ToolkitExtension\'];

thisFileFullPathName = mfilename('fullpath');
rootPath = split_file_name_into_consituent_parts(thisFileFullPathName);
rootPath = strrep(rootPath,localDriveAlias,localDriveServerName);

% FunctionsDir = [rootPath 'Functions'];
% ModelsDir = [rootPath 'Models'];
% ModifiersDir = [rootPath 'Modifiers'];

addpath(genpath(ToolkitCodeDir));
% addpath(genpath(FunctionsDir));
% addpath(ModelsDir);
% addpath(ModifiersDir);

HelpersCodeDir = [localDriveServerName '\DIV1\STRATEGYTEAM\'...
    'POLICYANALYSIS\Toolkit\Forecast round helpers\'];
addpath(genpath(HelpersCodeDir));

