% Function to run OPP, given specified objectives

% Author: Olga Maizels
% Date: November 2018


function OPPs = run_OPP_given_objectives(objectivesMatrix,Model,currentBaseRunData,...
    instrumentMnems,instrumentEqNames,instrumentShockMnems,...
    iObjVarMnems,beta)

% OPP function
nOPPvariants = size(objectivesMatrix,2);

for iOPPvariants = 1:nOPPvariants
    
    % Define objective weights
    lambdaValueToUse = objectivesMatrix(1,iOPPvariants);
    InflationAndSmoothingWeightsToUse = objectivesMatrix(2:end,iOPPvariants);
    % Run OPP
    
    % JC (July 6, 2020): made field names consistent with input fields required by execute_ODPP_forecast_run
    %       and its lower level functions, following AP comments in OptDisc
%     [ODPPrun] = execute_ODPP_forecast_run(Model,currentBaseRunData,...
%         instrumentMnems, instrumentEqNames,instrumentShockMnems,...
%         iObjVarMnems,InflationAndSmoothingWeightsToUse,lambdaValueToUse,beta);
    ODinfo.instrumentMnems = instrumentMnems; 
    ODinfo.policyEqNames = instrumentEqNames; 
    ODinfo.policyShockMnems = instrumentShockMnems; 
    ODinfo.objVarMnems = iObjVarMnems; 
    ODinfo.objVarWeights = InflationAndSmoothingWeightsToUse; 
    ODinfo.instrumentWeights = lambdaValueToUse; % to confirm
    ODinfo.beta = beta;

    [ODPPrun] = execute_ODPP_forecast_run(Model,currentBaseRunData,ODinfo);

    % Save line for charting later
    OPPs{iOPPvariants,1} = ODPPrun;
    
end

end