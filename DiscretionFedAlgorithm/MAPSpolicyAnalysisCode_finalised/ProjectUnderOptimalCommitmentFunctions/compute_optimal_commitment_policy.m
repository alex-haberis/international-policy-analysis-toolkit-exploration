function [aStarMP] = compute_optimal_commitment_policy(...
    Model,Baseline,OptimalCommitmentInfo,AlgorithmOptions)
% This function compute the sequence of anticipated shocks that are used by
% the policymaker to obtain optimal policy under commitment. The code uses
% the Svensson and Tetlow (2005) algorithm.
%
%
% INPUTS:
%   -> Model: MAPS LSS model
%   -> Baseline: Path the model would follw without the optimal
%                committment. It is a (nx x H) matrix
%   -> OptimalCommittmentInfo: structure array containing the relevant
%                information regarding all the rules to be implemented
%   -> AlgorithmOptions: Options for the quadprog Optimisation
%
% OUTPUTS:
%   -> aStarMP: matrix of anticipated shocks that delivers the optimal
%               policy
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 20/04/2014
% Author(s): Francesca Monti
%% CHECK INPUT
if nargin ~= 4
    error('This function needs 4 inputs')
elseif ~isstruct(Model)
    error('The first input to this function must be a MAPS model structure')
elseif  ~is_finite_real_two_dimensional_numeric_matrix(Baseline)
    error(['The second input to this matrix containing the baseline for ',...
        'the model variables'])
elseif ~isstruct(OptimalCommitmentInfo)
    error(['The third input to this function must be a structure ',...
        'that contains the information about the optimal policy under ',...
        'committment that you want to simulate'])
elseif ~isstruct(AlgorithmOptions)
    error(['The fourth input to this function must be a structure ',...
        'that contains the options for the optimisation alogrithm'])
end

%% OTHER VALIDATION AND INITIALISATION
xMnems = unpack_model(Model,{'xMnems'});
[nx,H] = size(Baseline);
if size(xMnems,1)~=nx
    error(['The baseline should have the same number of rows as ',...
        'the number of model variables in the model'])
end

nRules = size(OptimalCommitmentInfo,1);
aStarMP = cell(nRules,1);

%% PREPARE INPUTS THAT ARE NOT RULES SPECIFIC
% Vectorise baseline
xBaselineT = Baseline';
xbar = xBaselineT(:);

%% LOOP WITH REST TO DIFFERENT RULES
for iRules = 1:nRules,
    % Generate the matrix of weights for the objective function
    [LAMBDA] = create_welfare_weights_matrix(OptimalCommitmentInfo(iRules),xMnems,H);
    
    % Generate response matrix of observales to the anticipated deviations
    shockMnems = eval(OptimalCommitmentInfo(iRules).policyShocks{:});
    %     H = OptimalCommittmentInfo(iRules).H;
    aMultMat = create_anticipated_shock_multiplier_mat(Model,shockMnems,H);
    
    % Constraint Information
    ConstraintLogical = eval(OptimalCommitmentInfo(iRules).constraintLogicals{:});
    
    %% IMPLEMENT OPTIMAL POLICY UNDER COMMITTMENT FOR THE GIVEN LOSS FUN
    if ConstraintLogical == false
        aStarMP{iRules,1} = (-(xbar'*LAMBDA*aMultMat)*pinv(aMultMat'*LAMBDA*aMultMat))';
    elseif ConstraintLogical ==true
        % Unpack constraint info
        Values = str2num(OptimalCommitmentInfo(iRules).constraintValues{:});
        constrainedVariables = eval(OptimalCommitmentInfo(iRules).constraintMnems{:});
        constrainedVarIndex = lookup_index_numbers_in_string_array(xMnems,constrainedVariables);
        
        % CALCULATE MATRICES NEEDED FOR QUADRATIC PROGRAMMING PROBLEM
        nConstraints = size(constrainedVarIndex,1);
        ZLB = zeros(H*nConstraints,1);
        xbarConstr = zeros(H*nConstraints,1);
        aMultMatConstr = zeros(nConstraints*H);

        for iConstraints = 1:nConstraints,
            aMultMatConstr((iConstraints-1)*H+1:iConstraints*H,:) =...
                -aMultMat((constrainedVarIndex(iConstraints)-1)*H+1:constrainedVarIndex(iConstraints)*H,:);
            xbarConstr((iConstraints-1)*H+1:iConstraints*H,1) = ...
                xbar((constrainedVarIndex(iConstraints)-1)*H+1:constrainedVarIndex(iConstraints)*H,1);
            ZLB((iConstraints-1)*H+1:iConstraints*H,1) = xbarConstr((iConstraints-1)*H+1:iConstraints*H,1) + Values(iConstraints)*ones(H,1);
        end
        
        % SET UP THE QUADRATIC PROGRAMMING PROBLEM
        OptFields = fieldnames(AlgorithmOptions);
        nOpt =size(OptFields,1);
        OptValue = cell(nOpt,1);
        for iOpt = 1:nOpt,
            OptValue{iOpt} = AlgorithmOptions.(OptFields{iOpt});         
        end
        OptionsInput = [OptFields'; OptValue'];
        OptionsInput = (OptionsInput(:))';
        options = optimset(OptionsInput{:});

        problem.H      = aMultMat'*LAMBDA*aMultMat;
        problem.f      = (xbar'*LAMBDA*aMultMat)';
        problem.Aineq  = aMultMatConstr;
        problem.bineq  = ZLB;
        problem.x0     = ones(nConstraints*H,1);
        problem.solver = 'quadprog';
        problem.options = options;
        
        [aStarMP{iRules,1},~,exitflag,OUTPUT,~] = quadprog(problem);
        
        if exitflag ~=1
            ME = MException('QuadprogIssue:ExitFlagNotOne', ...
                ['The first order optimality conditions were not satisfied: ',...
                OUTPUT.message]);
            throw(ME);
        end
        
    else
        ME = MException('ConstraintLogical', ...
            'Constraint must be a logical valued true or false');
        throw(ME);
    end
    
end
end

function [LAMBDA] = create_welfare_weights_matrix(InfoStructure,xMnems,H)
% This subroutine creates the welfare weights mmatrix for a given optimal
% committment problem
% INPUTS:
%   -> InfoStructure: Structure containing relevant information for the
%   construction of the welfare weights matrix
%   -> xMnems: Mnemonics, in order to pick out the variables to put wiehgt
%               on
% OUTPUTS:
%   -> LAMBDA: Welfare weights matrix
%   -> H: Forecast horizon
%
%% UNPACK INFOSTRUCTURE AND INITIALISE
welfVarMnems = eval(InfoStructure.objFunVariables{:});
welfVarWeights = str2num(InfoStructure.objFunWeights{:});
beta = str2double(InfoStructure.discFactor);

nx = size(xMnems,1);
nWelfVars = size(welfVarMnems,1);

%% POSITION OF VARIABLES WITH NON-ZERO WEIGHT IN LOSS FUNCTION
welfVarsInd = lookup_index_numbers_in_string_array(xMnems,welfVarMnems);

%% CONSTRUCT INSTANTANEOUS LAMBDA MATRIX
LAMBDAinst = zeros(nx,nx);
for iWelfVar = 1:nWelfVars
    ind = welfVarsInd(iWelfVar,1);
    LAMBDAinst(ind,ind) = welfVarWeights(iWelfVar,1);
end

%% CONSTRUCT MATRIX FOR DISCOUNTING
bigBeta = (beta.^(0:H-1));
discountMat = diag(bigBeta);

%% CONSTRUCT LAMDBA MATRIX FOR ALL t = 1,2,...,H
eyeH = eye(H);
LAMBDA = zeros(nx*H,nx*H);
for ix = 1:nx
    LAMBDA(1+(ix-1)*H:H*ix,1+(ix-1)*H:H*ix) = ...
        discountMat.*LAMBDAinst(ix,ix)*eyeH;
end

end

