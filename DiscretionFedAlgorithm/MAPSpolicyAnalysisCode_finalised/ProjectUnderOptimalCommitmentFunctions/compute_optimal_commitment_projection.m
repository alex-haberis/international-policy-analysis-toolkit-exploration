function [aStarMP,policyAnalysisOutput] = compute_optimal_commitment_projection(...
    Model,RunData,OptimalCommitmentInfo,AlgorithmOptions)
% This function compute the sequence of anticipated shocks that are used by
% the policymaker to obtain optimal policy under commitment. The code uses
% the Svensson and Tetlow (2005) algorithm.
%
%
% INPUTS:
%   -> Model: MAPS LSS model
%   -> RunData: MAPS data including the baseline, i.e. path the model would
%   have without committment
%   -> OptimalCommittmentInfo: structure array containing the relevant
%                information regarding all the rules to be implemented
%   -> AlgorithmOptions: Options for the quadprog Optimisation
%
% OUTPUTS:
%   -> aStarMP: matrix of anticipated shocks that delivers the optimal
%               policy
%   -> OptMPprojection: projection with optimal policy under committment
%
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
elseif ~isstruct(RunData)
    error('The second input to this function must be a MAPS Data structure')
elseif ~isstruct(OptimalCommitmentInfo)
    error(['The third input to this function must be a structure ',...
        'that contains the information about the optimal policy under ',...
        'committment that you want to simulate'])
elseif ~isstruct(AlgorithmOptions)
    error(['The fourth input to this function must be a structure ',...
        'that contains the options for the optimisation alogrithm'])
end

%% OTHER VALIDATION AND INITIALISATION
zMnems = unpack_model(Model,{'zMnems'});

Baseline = RunData.Forecast.modelVariables;
H = size(Baseline,2);
nz = size(zMnems,1);

%%  COMPUTE OOPTIMAL POLICY UNDER COMMITMENT IN TERMS OF SHOCKS
[aStarMP] = compute_optimal_commitment_policy(...
    Model,Baseline,OptimalCommitmentInfo,AlgorithmOptions);

%% GENERATE PROJECTIONS WITH OPTIMAL POLICY UNDER COMMITTMENT
nOCRules = size(aStarMP);
policyAnalysisOutput = struct;
for iOC = 1:nOCRules,
    % set up shocks matrix
    OptRunData = RunData;
    shockMnems = eval(OptimalCommitmentInfo(iOC).policyShocks{:});
    ShockInd =  lookup_index_numbers_in_string_array(zMnems,shockMnems);
    a = zeros(nz,H);
    for iShocks = 1:size(ShockInd,1),
        a(ShockInd(iShocks),:) = aStarMP{iOC,1}((iShocks-1)*H +1:iShocks*H,1);
    end
    % project
    OptRunData.Forecast.Shocks.anticipated = RunData.Forecast.Shocks.anticipated+a;
    policyAnalysisOutput(iOC,1).Experiment = OptimalCommitmentInfo(iOC);
    policyAnalysisOutput(iOC,1).NewRunData = project_using_LSS_model(Model,OptRunData);
    
end
end