function lossContributions = ...
    compute_losses_over_policymakers_loss_function(Model,...
    objFunVariables, objVarWeights, discFactor, RunData)

    % This function computes quadratic losses for objFunVariables (typically,
    % inflation-output gap-dr) over the entire simulation horizon. 
    % More precisely, it computes separately and puts into a vector the
    % discounted sum of squared deviations for: annual inflation from
    % target, the output gap from zero (with a choice of weight to apply
    % to output), the change in the policy rate from zero (with a choice
    % of weightto apply to it). Weights are stored in the vector objVarWeights
    %
    % Author: Matt Waldron (edits made when comparing paths with different dr weights: Alberto Polo)
    % This version: 8/11/2019
    
    %% EXTRACT THE FORECASTS FOR THE VARIABLES OF RELEVANCE

    xMnems = unpack_model(Model,'xMnems');
    varInd = lookup_model_index_numbers(xMnems,objFunVariables);
    varForecasts = RunData.Forecast.modelVariables(varInd,:)';

    %% COMPUTE FORECAST HORIZON & NUMBER OF FORECAST PATHS
    [H,nVar] = size(varForecasts);
    lossContributions = zeros(nVar,1);

    weights = repmat(objVarWeights,[1,H])';
    discountVector = repmat((discFactor.^(0:H-1))',[1,nVar]);
    weightMatDiag = discountVector.*weights;
    
    %% COMPUTE LOSSES
    % This just computes the discounted sum of squared deviations of annual
    % inflation from target (which is 0 in model variable space), the output
    % gap from zero with some weight, and policy rate changes relative to 0
    % with some weight
    for iVar = 1:nVar
        lossContributions(iVar,1)=varForecasts(:,iVar)'*diag(weightMatDiag(:,iVar))*varForecasts(:,iVar);
    end
    
end