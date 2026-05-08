function [objWeights,OPPRunData] = minimise_smoothing_weight_to_allow_specified_reversal(Model, ...
                                      BaseRunData, ...
                                      nonSmoothingMnems, ...
                                      nonSmoothingWeights, ...
                                      SmoothingMnems, ...
                                      SmoothingInitWeights, ...
                                      instrEqNames, ...
                                      instrShkMnems, ...
                                      beta, ...
                                      NoRvslMnem, ...
                                      RvslLimits, ...
                                      RvslsAreNegative, ...
                                      nRvslsLimit, ...
                                      nSignificantDigits, ...
                                      SelectionCriteria)
%**************************************************************************
%* Find the smallest single weight to put against all of the specified
%* smoothing variables in the loss function in order to avoid planned
%* policy reversals in the given instrument variable when performaning
%* optimal discretion.
%* 
%* INPUTS:
%*  -> Model             : A MAPS model structure
%*  -> BaseRunData       : A base forecast run
%*  -> instrMnems        : Mnemonics for variables to use as instruments
%*  -> instrEqNames      : Identifying names for instrument equations
%*  -> instrShkMnems     : Mnemonics for shocks that hit instruments
%*  -> instrWeights      : Weights to use for instruments in the loss fn
%*  -> objVarMnems       : Mnemonics for non-instr variables in the loss fn
%*  -> objWeightsInit    : Default weights to use for non-instr variables
%*                         in the loss fn.  For the smoothing variables,
%*                         these are the initial values.
%*  -> beta              : The policymaker's discount factor
%*  -> objWeightsToVary  : Mnemonics for which objective weights should be
%*                         varied to ensure smoothness
%*  -> NoRvslMnem        : The variable in which we want to avoid reversals
%*  -> RvslLimits        : A vector indicating reversal tolerances for each
%*                         period into the future (use zero for absolutely
%*                         no reversals permitted)
%*  -> nSignificantDigits: The number of significant digits to find
%*
%* OUTPUTS:
%*  <- objWeights        : The final set of non-instr weights, including
%*                         the smoothing weights
%*  <- OPPRunData        : The corresponding OPP run under optimal discr
%*
%* META INFORMATION:
%*     Author(s)          : John, Olga, Jenny, Kate (latest update to new
%                       toolkit)
%*     Date              : 20 Aug 2020
%**************************************************************************
    
%     RvslsAreNegative;

    max_iter = 1000;
    TOLERANCE = 1e-5;
    
    if nargin <13; SelectionCriteria = 'RvslLimits'; end;
    
    SmoothingWeights = nan(max_iter,1);
    Losses           = nan(max_iter,1);
    DevsFrNS         = nan(max_iter,1);
    RvslCnts         = nan(max_iter,1);
    MaxRvsls         = nan(max_iter,1);
    OPPs             = cell(max_iter,1);
    
    RvslHorizon = length(RvslLimits);
    nNS = length(nonSmoothingMnems);
    nS  = length(SmoothingMnems);
    H   = size(BaseRunData.Forecast.modelVariables,2);
    
    instrMnems   = nonSmoothingMnems{end};
    objVarMnems  = [ {nonSmoothingMnems{1:end-1}}' ; SmoothingMnems ];
    instrWeights = nonSmoothingWeights(end);
    
    objWeightsToVaryIdx = nan(1,nS);
    for i = 1:nS
        objWeightsToVaryIdx(i) = find(strcmp(objVarMnems,SmoothingMnems{i}));
    end
    
    objWeights = [ nonSmoothingWeights(1:end-1) ; SmoothingInitWeights ];

    nonSmoothingVarInfo = lookup_LSS_mnemonic_type_and_position(Model,nonSmoothingMnems);
    NoRvslVarInfo = lookup_LSS_mnemonic_type_and_position(Model,NoRvslMnem);

    ODinfo.instrumentMnems = instrMnems; 
    ODinfo.policyEqNames = instrEqNames; 
    ODinfo.policyShockMnems = instrShkMnems; 
    ODinfo.objVarMnems = objVarMnems; 
    ODinfo.objVarWeights = objWeights; 
    ODinfo.instrumentWeights = instrWeights; 
    ODinfo.beta = beta;
    
    LossVars_Base = nan(nNS,H);
    for i = 1:nNS
        varType = nonSmoothingVarInfo{i,2};
        varIdx  = nonSmoothingVarInfo{i,3};
        
        LossVars_Base(i,:)        = BaseRunData.Forecast.(varType)(varIdx,1:H);
    end
    Loss_Base = nonSmoothingWeights' * ( LossVars_Base .^ 2) * (beta .^ (0:H-1))';

    
    %----------------------------------------------------------------------
    % Step 1: Find the OPP with no smoothing as a reference.
    Smoothing = 0;
    ODinfo.objVarWeights(objWeightsToVaryIdx) = Smoothing;
    
    OPP_NS = execute_ODPP_forecast_run(Model, ...
                                           BaseRunData, ...
                                           ODinfo);
    
    [Loss, DevFrNS, RvslCnt, MaxRvsl, RvslDetail] = ...
        EvaluateOPP(OPP_NS, OPP_NS, beta, nonSmoothingWeights, ...
        nonSmoothingVarInfo, NoRvslVarInfo, RvslHorizon, RvslsAreNegative);
    
    iter = 1;
    
	SmoothingWeights(iter) = Smoothing;
    Losses(iter)           = Loss;
    DevsFrNS(iter)         = DevFrNS;
    RvslCnts(iter)         = RvslCnt;
    MaxRvsls(iter)         = MaxRvsl;
    RvslDetails(iter,:)    = RvslDetail;
    OPPs{iter}             = OPP_NS;
    

    %----------------------------------------------------------------------
    % Step 1: Find the order of magnitude that we need, multiplying by 10
    %         each time
    Finished = false;
    Smoothing = SmoothingInitWeights(1);
    UpdateByOrderOfMagnitude = true;
    signifDigit = 0;
    
    while ~Finished
        iter = iter + 1;

        if iter >= 3
            if UpdateByOrderOfMagnitude
                Smoothing = Smoothing*10;
            else
                Smoothing = Smoothing + SmoothingStep;
            end
        end

        ODinfo.objVarWeights(objWeightsToVaryIdx) = Smoothing;

    OPP = execute_ODPP_forecast_run(Model, ...
                                               BaseRunData, ...
                                               ODinfo);

        [Loss, DevFrNS, RvslCnt, MaxRvsl, RvslDetail] = ...
            EvaluateOPP(OPP, OPP_NS, beta, nonSmoothingWeights, ...
            nonSmoothingVarInfo, NoRvslVarInfo, RvslHorizon, RvslsAreNegative);  

        SmoothingWeights(iter) = Smoothing;
        Losses(iter)           = Loss;
        DevsFrNS(iter)         = DevFrNS;
        RvslCnts(iter)         = RvslCnt;
        MaxRvsls(iter)         = MaxRvsl;
        RvslDetails(iter,:)    = RvslDetail;
        OPPs{iter}             = OPP;

        if strcmp(SelectionCriteria,'RvslLimits')
            ChangeScale = and((RvslDetail <= RvslLimits),(RvslCnt <= nRvslsLimit));

            if ChangeScale
                if UpdateByOrderOfMagnitude
                    UpdateByOrderOfMagnitude = false;
                    signifDigit = signifDigit + 1;
                    Smoothing = Smoothing / 10;
                    SmoothingStep = Smoothing;

                elseif signifDigit < nSignificantDigits
                    Smoothing = Smoothing - SmoothingStep;
                    signifDigit = signifDigit + 1;
                    SmoothingStep = SmoothingStep / 10;

                else
                    OPPRunData = OPP;
                    objWeights(objWeightsToVaryIdx) = Smoothing;
                    Finished = true;
                end
            end

        elseif strcmp(SelectionCriteria,'MinimiseLoss')
            if UpdateByOrderOfMagnitude && (Loss > Losses(iter-1))
                UpdateByOrderOfMagnitude = false;
            end

            if ~UpdateByOrderOfMagnitude
                Smoothing = SmoothingWeights(Losses == min(Losses));
                SmoothingBelow = max(SmoothingWeights(SmoothingWeights < Smoothing));
                SmoothingAbove = min(SmoothingWeights(SmoothingWeights > Smoothing));

                if SmoothingAbove - Smoothing > Smoothing - SmoothingBelow
                    SmoothingStep = (SmoothingAbove - Smoothing)/2;
                else
                    SmoothingStep = (SmoothingBelow - Smoothing)/2;
                end

                if iter >= max_iter || abs(SmoothingStep) < TOLERANCE
                    OPPRunData = OPPs{SmoothingWeights == Smoothing};
                    objWeights(objWeightsToVaryIdx) = Smoothing;
                    Finished = true;
                end
            end
            
        elseif strcmp(SelectionCriteria,'DiffFrNS')
        end
    end
    
end


function [Loss, DevFrNS, RvslCnt, MaxRvsl, RvslDetails] = EvaluateOPP(...
    OPP, OPP_NS, beta, nonSmoothingWeights, nonSmoothingVarInfo,...
    RvslVarInfo, RvslHorizon, RvslsAreNegative)

    nNS = length(nonSmoothingWeights);
    H   = size(OPP.Forecast.modelVariables,2);
    
    % What is the true loss (excluding that incurred from smoothing)
    LossVars = nan(nNS,H);
    LossVars_NS = nan(nNS,H);
    for i = 1:nNS
        varType = nonSmoothingVarInfo{i,2};
        varIdx  = nonSmoothingVarInfo{i,3};
        
        LossVars(i,:) = OPP.Forecast.(varType)(varIdx,1:H);
        LossVars_NS(i,:) = OPP_NS.Forecast.(varType)(varIdx,1:H);
    end
    Loss = nonSmoothingWeights' * ( LossVars .^ 2) * (beta .^ (0:H-1))';
    
    % How far are the loss variables in this OPP from those in the no-smoothing OPP?
    DevFrNS = nonSmoothingWeights' * ( (LossVars-LossVars_NS) .^ 2) * (beta .^ (0:H-1))';

    % How many reversals are there and how large are they?
    RvslVarType = RvslVarInfo{1,2};
    RvslVarIdx  = RvslVarInfo{1,3};
    
    % Path for Bank Rate in OPP
    varpathForecast = OPP.Forecast.(RvslVarType)(RvslVarIdx,1:RvslHorizon+1);
    varpathPast = OPP.Constraint.(RvslVarType)(RvslVarIdx,1);
    varpath = [varpathPast, varpathForecast];
    
    % Quarterly changes in path for Bank Rate in OPP
    changes = ceil((varpath(2:end) - varpath(1:end-1))*100000)/100000;
        
    % Check if initial move is up or down and note level of Bank Rate at
    % this point
    if changes(1)<0
        nNegativeMoves = 1;
        nPositiveMoves = 0;
        rateAtNegativeTP = varpath(1);
    elseif changes(1)>0
        nPositiveMoves = 1;
        nNegativeMoves = 0;
        rateAtPositiveTP = varpath(1);
    end
    
    % Set up arrays for reversal details
    cumPositiveMoves = zeros(1,length(changes)-1);
    cumNegativeMoves = zeros(1,length(changes)-1);
    PositiveTPs = zeros(1,length(changes)-1);
    NegativeTPs = zeros(1,length(changes)-1);
           
    % Check for reversals and their details in quarter 2 onwards
    for h = 2:length(changes)
        if changes(h-1)<0 % If change in previous quarter was negative
            if changes(h)<=0 % and if change in this quarter is also negative
                % Cumulative downward move is difference between BR now
                % and its level at the previous negative TP
                cumNegativeMoves(h-1) = varpath(h)-rateAtNegativeTP; 
            else % if the change in this quarter is postive
                PositiveTPs(h) = true; % classify current quarter as positive TP
                rateAtPositiveTP = varpath(h); % note level of BR at the postive TP
                nPositiveMoves = nPositiveMoves + 1; % add 1 to number of positive moves
                % Cumulative downward move is difference between BR now
                % and its level at the previous negative TP
                % (despite it being a positive turning point, the actual
                % move to get there was negative)
                cumNegativeMoves(h-1) = varpath(h)-rateAtNegativeTP;
            end
        else % Repeat the same but for positive moves instead
            if changes(h)>=0
                cumPositiveMoves(h-1) = varpath(h)-rateAtPositiveTP;
            else
                NegativeTPs(h) = true;
                rateAtNegativeTP = varpath(h);
                nNegativeMoves = nNegativeMoves + 1;
                cumPositiveMoves(h-1) = varpath(h)-rateAtPositiveTP;
            end
        end
    end
      
    % Prepare outputs, depending on whether the reversals are moves up
    % or down in Bank Rate
    
    if RvslsAreNegative % if reversals are classed as downward moves
        MaxRvsl = abs(min(cumNegativeMoves)); % calculate the max reversal
        RvslCnt = nNegativeMoves; % count number of reversals
        RvslDetails = abs(cumNegativeMoves(1,:)); % provide details of cumulative moves
    else % same for if reversals are classed as upward moves
        MaxRvsl = abs(min(cumPositiveMoves));
        RvslCnt = nPositiveMoves;
        RvslDetails = abs(cumPositiveMoves(1,:));
    end
    
end