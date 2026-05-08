function ExogPathOutput = compute_exogenous_path_projection(...
    Model,RunData,ExogenousPathInfo)
% This macro computes projections under alternative assumptions for
% different exogenous paths for policy. It first builds a structure with
% the information about the policy path(s) and shock(s) used to implement
% it. It the projects under the alternative policy based using the impose
% judgement module.
%
% INPUTS:
%   -> Model: MAPS LSS model
%   -> RunData: MAPS data including the baseline
%   -> ExogenousPathInfo: nSim x 1 structure array with info about the 
%   path(s) for policy being used in each sim. Each structure in the array
%   has the following fields:
%               -   pathName
%               -   pathInfoFileName
%               -   policyInstrumentMnem
%               -   policyShockMnem
%               -   implementation
% OUTPUTS:
%   -> ExogPathOutput: an nSim x 1 structure array, where each structure in
%   the array has two fields:
%               -   Experiment: a structure summarising the experiment
%               -   NewRunData: a MAPS run dataset with the projection
%                   under the alternative policy.
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% UPDATE POLICY INSTRUCTIONS WITH EXOGENOUS PATH
ExogenousPathInfo = update_policy_instructions_with_exogenous_path(...
    ExogenousPathInfo);

%% PROJECT UNDER EXOGENOUS POLICY PATHS
nExoPaths = size(ExogenousPathInfo,1);
ExogPathOutput = struct;
for iExoPath = 1:nExoPaths
    iExogenousPathInfo = ExogenousPathInfo(iExoPath);
    iNewRunData = project_under_exogenous_policy_path(Model,...
        RunData,iExogenousPathInfo);
    ExogPathOutput(iExoPath,1).Experiment = iExogenousPathInfo;
    ExogPathOutput(iExoPath,1).NewRunData = iNewRunData;
end
    
end