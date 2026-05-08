function UpdatedRunDataset = update_forecasts_for_observables(...
    RunDataset,Model)
% Helper to avoid repetition of code in updating forecast observables.
%
% INPUTS:
%   -> Model: MAPS LSS model structure
%   -> RunData: forecast run data structure
%
% OUTPUTS:
%   -> UpdatedRunDataset: forecast run data structure with observable
%      forecasts updated
%
% DETAILS:
%   -> None
%
% NOTES:
%   -> There is no validation or input checking.
%
% This version: 19/04/2017
% Author(s): Matt Waldron

%% UNPACK INFO ABOUT THE MODEL
[modelHasMeasurementEqs,modelHasDataTransformationEqs] = unpack_model(...
    Model,{'modelHasMeasurementEqs','modelHasDataTransformationEqs'});

%% SETUP OUTPUT
UpdatedRunDataset = RunDataset;

%% PROJECT MODEL OBSERVABLES
% If the model has measurement equations unpack the measurement equation 
% matrices and compute the model observables consistent with the model 
% variable projection from above.
if modelHasMeasurementEqs
    xf = RunDataset.Forecast.modelVariables;
    [D,G] = unpack_model(Model,{'D','G'});
    Yf = compute_observables_from_model_variables(xf,D,G);
    UpdatedRunDataset.Forecast.modelObservables = Yf;
end

%% PROJECT RAW OBSERVABLES
if modelHasDataTransformationEqs
    [RTfunHandle,modelHasTimeVaryingTrends] = unpack_model(...
        Model,{'RTfunHandle','modelHasTimeVaryingTrends'});
    YtildeT = RunDataset.Constraint.rawObservables;
    if modelHasTimeVaryingTrends
        etatT = RunDataset.Constraint.timeVaryingTrends;
        etatf = RunDataset.Forecast.timeVaryingTrends;
        Ytildef = transform_observables_from_model_to_raw_space(...
            RTfunHandle,Yf,YtildeT,etatf,etatT);
    else
        Ytildef = transform_observables_from_model_to_raw_space(...
            RTfunHandle,Yf,YtildeT);  
    end
    UpdatedRunDataset.Forecast.rawObservables = Ytildef;
end

end