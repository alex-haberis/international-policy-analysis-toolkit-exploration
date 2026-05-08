function NewRunData = project_under_exogenous_policy_path(Model,...
    RunData,ExogenousPathInfo)
% This function projects under alternative paths for policy.
%
% INPUTS:
%   -> Model: LSS model structure.
%   -> RunData: a MAPS run dataset for the baseline.
%   -> ExogenousPathInfo: a structure with info about the path(s) for 
%   policy being used in the sim, with the following fields:
%               -   pathName
%               -   pathInfoFileName
%               -   policyInstrumentMnem
%               -   policyShockMnem
%               -   implementation
%               -   PathInfo: a structure with two fields:
%                                   o   mnem, of policy variable(s).
%                                   o   values, of policy variable(s) on
%                                       fix path.
%               -   ShockInfo: a structure with two fields:
%                                   o   implementation: anticipated or
%                                       unanticipated.
%                                   o   mnem, of shock usage(s).
%                                   o   weights, for shocks.
%
% OUTPUTS:
%   -> NewRunData: a MAPS run dataset in which the projection is based on
%   the specified alternative policy path.
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis


%% FORECAST HORIZON
H = size(RunData.Forecast.modelVariables,2);

%% POLICY INSTRUMENTS
polInstMnems = eval(ExogenousPathInfo.policyInstrumentMnem{:});
nPaths = size(polInstMnems,1);

%% CREATE JUDGEMENTS OBJECT
iInstructionsObj = Judgements.Instructions(Model,RunData);

%% ADD CONDITIONING INFO TO JUDGEMENTS OBJECT
for iPath = 1:nPaths
    polInstMnem = ExogenousPathInfo.PathInfo(iPath).mnem;
    targetPath =  ExogenousPathInfo.PathInfo(iPath).values;
    iInstructionsObj.Conditioning.Targets.add(polInstMnem,targetPath);
end

%% ADD SHOCKS (AKA 'INSTRUMENTS') INFO TO JUDGEMENTS OBJECT
for iPath = 1:nPaths
    fixImplementation = ExogenousPathInfo.ShockInfo(iPath).implementation;
    polShockMnem = ExogenousPathInfo.ShockInfo(iPath).mnem;
    fixLogical = ~isnan(ExogenousPathInfo.ShockInfo(iPath).weights);
    if strcmpi(fixImplementation,'unanticipated')
        iInstructionsObj.Conditioning.Instruments.Unanticipated.add(...
            polShockMnem,fixLogical);
    elseif strcmpi(fixImplementation,'anticipated')
        iInstructionsObj.Conditioning.Instruments.Anticipated.add(...
            polShockMnem,fixLogical);
    end
    iInversionObj = ...
        iInstructionsObj.Conditioning.createInversionInstructions(...
        Model,RunData);
end

%% ADD WEIGHTS INFO
if strcmp(iInversionObj.inversionType,'over-identified')
    % STACK ALL WEIGHTS
    allWeights = nan(nPaths,H);
    implementations = cell(nPaths,1);
    for iPath = 1:nPaths
        allWeights(iPath,:) = ExogenousPathInfo.ShockInfo(iPath).weights;
        implementations{iPath,1} = ...
            ExogenousPathInfo.ShockInfo(iPath).implementation;
    end
    % ADD ANTICIPATED SHOCK WEIGHTS
    if any(ismember(implementations,'anticipated'))
        ind = find(ismember(implementations,'anticipated'));
        aWeightsCell = create_weights_cell(allWeights,ind);
        iInversionObj.Instruments.Anticipated.weights = aWeightsCell;
    end
    % ADD UNANTICIPATED SHOCK WEIGHTS
    if  any(ismember(implementations,'unanticipated'))
        ind = find(ismember(implementations,'unanticipated'));
        uWeightsCell = create_weights_cell(allWeights,ind);
        iInversionObj.Instruments.Unanticipated.weights = uWeightsCell;
    end
end

%% VALIDATE OBJECT
iInversionObj.validate

%% CALCULATE NEW SHOCKS
NewRunData = RunData;
[B,PHI,F] = unpack_model(Model,{'B';'PHI';'F'});
xT = NewRunData.Constraint.modelVariables;
NewShocks = invert_LSS_model_new(iInversionObj,B,PHI,F,xT);

%% PROJECT WITH NEW SHOCKS
NewRunData.Forecast.Shocks = NewShocks;
NewRunData = project_using_LSS_model(Model,NewRunData);

end

%% CREATE WEIGHTS CELL FOR INVERSION OBJECT
function weightsCell = create_weights_cell(allWeights,zInd)
nz = size(zInd,1);
H = size(allWeights,2);
weightValues = nan(nz,H);
for iz = 1:nz
    ind = zInd(iz,1);
    weightValues(iz,:) = allWeights(ind,:);
end
weightsCell = cell(1,H);
for t = 1:H
    tWeightsAreNonEmpty = ~isnan(weightValues(:,t));
    if any(tWeightsAreNonEmpty)
        weightsCell{1,t} = weightValues(tWeightsAreNonEmpty,t);
    else
        weightsCell{1,t} = zeros(0,1);
    end
end
end