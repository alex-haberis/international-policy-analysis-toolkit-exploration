function SplicedRunData = splice_past_and_forecast_data(RunData)
% This function splices past and forecast data together in MAPS run
% datasets.
%
% INPUTS:
%   -> RunData: MAPS run dataset.
%
% OUTPUTS:
%   -> SplicedRunData: a spliced MAPS run dataset.
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% SPLICE RUN DATA
SplicedRunData = struct;

%% SPLICE MODEL VARIABLES
SplicedRunData.modelVariables = [RunData.Past.modelVariables,...
    RunData.Forecast.modelVariables];

%% SPLICE SHOCKS
SplicedRunData.Shocks.unanticipated = [RunData.Past.Shocks.unanticipated,...
    RunData.Forecast.Shocks.unanticipated];
if isfield(RunData.Forecast.Shocks,'anticipated')
    [nz,Tshock] = size(RunData.Past.Shocks.unanticipated);
    SplicedRunData.Shocks.anticipated = [nan(nz,Tshock),...
        RunData.Forecast.Shocks.anticipated];
end

%% SPLICE MODEL OBSERVABLES
if isfield(RunData.Past,'modelObservables')
    SplicedRunData.modelObservables = [RunData.Past.modelObservables,...
        RunData.Forecast.modelObservables];
end

%% SPLICE RAW OBSERVABLES
if isfield(RunData.Past,'rawObservables')
    SplicedRunData.rawObservables = [RunData.Past.rawObservables,...
        RunData.Forecast.rawObservables];
end

%% SPLICE TIME VARYING TRENDS
if isfield(RunData.Past,'timeVaryingTrends')
    SplicedRunData.timeVaryingTrends = [RunData.Past.timeVaryingTrends,...
        RunData.Forecast.timeVaryingTrends];
end

end