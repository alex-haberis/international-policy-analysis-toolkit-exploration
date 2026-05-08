function NewRunData = update_run_datasets_for_modified_model(...
    ModifiedModel,MAPSrunData,MAPSprovRunData)
% This function creates MAPS run datasets for a model that has been
% modified to include additional model variables.
%
% NOTE THAT BECAUSE OF NUMERICAL PRECISION, THE OUTPUT OF THIS FUNCTION
% WILL NOT NECESSARILY MATCHED THE INPUT WHEN THAT IS THE EXPECTED OUTCOME
% (E.G. IF THE ADDITIONAL MODEL VARIABLES ARE ONLY REPORTING VARIABLES).
%
% INPUTS:
%   -> Model: MAPS LSS model structure
%   -> MAPSrunData: MAPS run dataset.
%   -> MAPSrunData: MAPS provisional run dataset.
%   -> ModifiedModel: modified model being used.
%
% OUTPUTS
%   -> NewRunData:  MAPS run dataset consistent with the modified model.
%
% DETAILS
%   -> TBA
%
% NOTES:
%   -> See <> for more details of forecast run execution using linear state
%      space models.
%
% This version: 16/05/2014
% Author(s): Alex Haberis

%% CREATE PAST RUN DATA
RunData.Past.rawObservables      = MAPSrunData.Past.rawObservables;
RunData.Past.timeVaryingTrends   = MAPSrunData.Past.timeVaryingTrends;

%% CREATE FORECAST RUN DATA
[nz,H] = size(MAPSrunData.Forecast.Shocks.unanticipated);
RunData.Forecast.timeVaryingTrends       = ...
    MAPSrunData.Forecast.timeVaryingTrends;
RunData.Forecast.Shocks.unanticipated    = zeros(nz,H);
RunData.Forecast.Shocks.anticipated      = zeros(nz,H);

%% CREATE PROVISIONAL RUN DATA
ProvRunData.Past = RunData.Past;
if isfield(MAPSprovRunData.Forecast,'UnanticipatedFixes')
ProvRunData.Forecast.UnanticipatedFixes = ...
    MAPSprovRunData.Forecast.UnanticipatedFixes;
end
if isfield(MAPSprovRunData.Forecast,'AnticipatedFixes')
    ProvRunData.Forecast.AnticipatedFixes = ...
    MAPSprovRunData.Forecast.AnticipatedFixes;
end

%% FILTER DATA AND IMPOSE JUDGEMENT
NewRunData = filter_data_and_impose_judgement_using_LSS_model(...
        ModifiedModel,RunData,ProvRunData);

end

