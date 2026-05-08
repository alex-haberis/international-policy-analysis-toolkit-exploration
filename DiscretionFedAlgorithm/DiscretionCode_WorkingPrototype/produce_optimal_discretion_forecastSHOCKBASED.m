function [ODforecast,diagnostics] = ...
    produce_optimal_discretion_forecastSHOCKBASED(Model,baseForecast,instrumentInfo,...
    lossInfo,solveOptions,verboseOutput)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here

% INPUTS
% Model         : MAPS LSS model
% baseForecast  : MAPS LSS forecast data structure containing baseline
%                   forecast
% instrumentInfo: structure with the following fields:
%               : instMnem: mnemonic of the policy instrument
%               : shockMnem: menmonic of the shock to the policy rule
%               : instLowerBound: value for lower bound on instrument
%               (optional)
% lossInfo      : structure with the following fields
%               : lossVarMnems: cell vector of mnemonics of variables in
%               loss function
%               : lossVarWeights: vector of weights on the variables
%               (conformable with lossVarMnems)
%               : beta: scalar discount factor
% solveOptions  : structure with the following fields
%               : M (positive integer) number of periods in the "tail" of
%               the forecast horizon
%               : vTol: scalar denoting tolerance for max change in shock
%               values
%               : xTol: scalar denoting tolerance for max change in 
%               endogenous variable values
%               : dampingFactor: optional scalar damping factor
% verboseOutput : optional logical dictating whether to display output for
%               each iteration
if nargin<5 || nargin>6
    error('Function requires 5 or 6 inputs.');
elseif nargin == 5
    verboseOutput = false;
end


%% UNPACK INPUTS
% Instrument information
instMnem = instrumentInfo.instMnem;
shockMnem = instrumentInfo.shockMnem;
if isfield(instrumentInfo,'instLowerBound')
    elb = instrumentInfo.instLowerBound;
    imposeELB = true;
else
    imposeELB = false;
end
% Loss function information
lossVarMnems = lossInfo.lossVarMnems;
lossVarWeights = lossInfo.lossVarWeights;
beta = lossInfo.beta;
% Solve options
M = solveOptions.M;
maxIter = solveOptions.maxIter;
vTol = solveOptions.vTol;
xTol = solveOptions.xTol;
if isfield(solveOptions,'dampingFactor')
    dampingFactor = solveOptions.dampingFactor;
    if dampingFactor < 0 || dampingFactor > 1
        error('solveOptions.dampingFactor must be between 0 and 1.');
    end
else
    dampingFactor = 0;
end


%% STEP 1: INTERROGATE MODEL AND BASELINE FORECAST
[xMnems,zMnems] = unpack_model(Model,{'xMnems';'zMnems'});
shockIndex = lookup_model_index_numbers(zMnems,shockMnem);

%% STEP 2: EXTRACT INFORMATION ABOUT BASELINE
%H = size(baseForecast.Forecast.modelVariables,2);
H = size(baseForecast,2);
T = H - M; % T is terminal point for computations
% Gather information about the variables we want to keep track of, these
% are the variables in the loss function and the instrument itself. 
vblMnems =[lossVarMnems; instMnem];
vblWeights = [lossVarWeights; 0]; % TODO: CHECK IF NEEDED
vblIndices = lookup_index_numbers_in_string_array(xMnems,vblMnems,false);
nv = size(vblMnems,1);
instIndex = nv;

%% STEP 3: BUILD OBJECTS THAT WILL BE USED WITHIN THE LOOPS
fprintf('Building multiplier matrices ... ');
% Only store information about the variables we care about, so xB is the
% baseline forecast.
%xB = baseForecast.Forecast.modelVariables(vblIndices,:);
xB = baseForecast(vblIndices,:);
[~,xPolIRF] = compute_impulse_responses(Model,H,0,shockMnem);
welfareWeights = cell(T,1);
antShockMultipliers = cell(T,1);
polIRFmultipliers = cell(T,1);
for s = 1:T
    Hs = H - s + 1;
    % Weight matrices for specific set of variables
    welfareWeights{s} = ...
        create_welfare_weights_matrix_for_selected_variables(lossVarMnems,...
        lossVarWeights,beta,vblMnems,Hs);
    antShockMultipliers{s} = ...
        create_ant_shock_mult_mat_for_specific_vars(Model,...
        shockMnem,vblMnems,Hs);
    % IRF to policy shock for specific set of variables
    sPolMultipliers = xPolIRF(vblIndices,1:Hs)';
    polIRFmultipliers{s} = sPolMultipliers(:);
end
fprintf('done. \n');

%% STEP 4: INITIALISE VARIABLES FOR THE LOOP
% Initialise variables that are used computed
Vmarginal = zeros(H,1); % Vector of anticipated policy shocks
xBbasePrime = xB';
Bbase = xBbasePrime(:); % Vectorised baseline forecast
if imposeELB
    elbPath = elb*ones(H,1);
end
lossValues = nan(maxIter,1);
vValues = nan(H,maxIter);
% Initialise "previous values of variables"
BOld = Bbase;
Vold = Vmarginal;
Vtotal = Vmarginal;
% Initialise variables used to count/check loop conditions
nIter = 0;
vAbsDiff = 100;
xAbsDiff = 100;
lossOld = 100;
lossAbsDiff = 100;

%% STEP 5: MAIN LOOP TO TRY TO FIND OPTIMAL POLICY PATH
while nIter<maxIter && (vAbsDiff>vTol || xAbsDiff>xTol) 
%         && lossAbsDiff>lossTol
    % Loop backwards over time
    for s = T:-1:1
        % Prepare inputs for the computations
        Hs = H - s + 1;
        B = xB(:,s:end)'; 
        B = B(:);
        C = polIRFmultipliers{s};
        W = welfareWeights{s};
        V = Vmarginal(s:end); % Anticipated shocks including current shock
        V(1) = 0; % Set current shock to zero (to be chosen below)
        D = antShockMultipliers{s};
        % Compute the optimal shock
        nuStar = -(C'*W*C)\((B+D*V)'*W*C);
        % Check the ZLB
        if imposeELB
            DV = D*V;
            newPaths = B+DV+C*nuStar;
            rValue = newPaths((instIndex-1)*Hs+1);
            if rValue < elb
                nuStar = (elb - B((instIndex-1)*Hs+1) - ...
                    DV((instIndex-1)*Hs+1))...
                    /sPolMultipliers(1,instIndex);
            end
        end
        % Load policy shock into the anticipated shock vector
        Vmarginal(s) = nuStar;
    end
    % Compute new projection
    Vtotal = Vtotal + (1-dampingFactor)*Vmarginal;
    Ball = Bbase + D*Vtotal;
    % Compute implications of full update of the guess
    if dampingFactor ~=0
        Vfull = Vtotal + Vmarginal;
        Bfull = Bbase + D*Vfull;
    else
        Vfull = Vtotal;
        Bfull = Ball;
    end
    % Impose ZLB on the projection
    if imposeELB
        Dinstrument = D(H*(instIndex-1)+1:end,:);
        Binstrument = Ball(H*(instIndex-1)+1:end,:);
        if min(Binstrument) < elb
            instPath = Binstrument;
            instPath(instPath<elb) = elb;
            Velb = Dinstrument\(instPath - Binstrument);
            Vtotal = Vtotal + Velb;
            Ball = Bbase+D*Vtotal;
        end
    end
    % Reshape to more straightforward format for next iteration
    xBprime = reshape(Ball,H,nv);
    xB = xBprime';
    % Compute loss 
    loss = 0.5*Ball'*W*Ball;
    lossValues(nIter+1) = loss;
    % Store shock values
    vValues(:,nIter+1) = Vtotal;
    % Compute measures relevant to convergence (these are based on the full
    % update of guesses)
    xAbsDiff = max(abs(Bfull-BOld));
    vAbsDiff = max(abs(Vfull-Vold));
    lossAbsDiff = abs(loss - lossOld);
    % Iteration counter update
    nIter = nIter + 1;
    % Prepare for next iteration
    BOld = Ball;
    Vold = Vtotal;
    lossOld = loss;
    Vmarginal = zeros(H,1);
    % Diagnostic information
    if verboseOutput
        diagStr = ['Iteration ' num2str(nIter) ': Dx = ' ...
            num2str(xAbsDiff) '; Dv = ' num2str(vAbsDiff) '; loss = ' ...
            num2str(loss) '; damping factor = ' num2str(dampingFactor)];
        disp(diagStr);
    end
end

%% ISSUE WARNING IF NON-CONVERGENCE
if nIter == maxIter && (vAbsDiff>vTol || xAbsDiff>xTol)
    diagnostics.Convergence = false;
    disp('Warning: maximum iterations reached without convergence');
else
    diagnostics.Convergence = true;
end

%% COLLECT OTHER DIAGNOSTICS
diagnostics.nIter = nIter;
diagnostics.lossValues = lossValues;

%% BUILD THE FINAL PROJECTION
% ODforecast = baseForecast;
% Voriginal = baseForecast.Forecast.Shocks.anticipated(shockIndex,:);
% ODforecast.Forecast.Shocks.anticipated(shockIndex,:) = ...
%     Voriginal + Vtotal';
% ODforecast = project_using_LSS_model(Model,ODforecast);
[B,PHI,F] = unpack_model(Model,{'B','PHI','F'});
[nx,nz] = size(PHI);
xT = zeros(nx,1);
Shocks.anticipated = zeros(nz,H);
Shocks.unanticipated = zeros(nz,H);
Vtotal = Vtotal';
Shocks.anticipated(shockIndex,:) = Vtotal;
xfMarginal = project_LSS_model_variables(B,PHI,F,xT,Shocks);
ODforecast = baseForecast+xfMarginal;

end

