function PolicyAnalysisOutput = project_under_alternative_policy(Model,...
    policyAnalysisInfoFileName)
% This high-level function calls the fnctions to perform the policy
% analysis
%
% INPUTS:
%   -> Model: MAPS LSS model
%   -> policyAnalysisInfoFileName: full path string name of the *.maps
%      policy analysis info file name
%
% OUTPUTS:
% -> PolicyAnalysisOutput: a structure of structure arrays corresponding to
%       the type of alternative policy being considered and the base: 
%           - BASELINE
%           - COMMITMENT
%           - EXOGENOUS_PATH
%       For the baseline, there are two fields:
%           - Experiment: just records the name of the baseline projection.
%           - RunData: MAPS run dataset for the baseline.
%       Within the alternative policy fields, there will be structures
%       for the number of alternative policies of the particular
%       alternative-policy type that is being considered. Each of these
%       will have two fields:
%           - Experiment: details about the experiment being considered.
%           - NewRunData: projection under the alternative policy
%
% DETAILS:
%   -> TBAdded.
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 29/04/2014
% Author(s): Alex Haberis and Francesca Monti 

%% CHECK INPUT
if nargin ~= 2
    error('This function needs 2 inputs')
elseif ~isstruct(Model)
    error('The first input to this function must be a MAPS model structure')
elseif ~ischar(policyAnalysisInfoFileName)
    error(['The second input to this function must be a MAPS policy analysis ',...
        'information file'])
end

%% CHECK MODEL IS LINEAR STATE SPACE
modelIsLinearStateSpace = unpack_model(Model,{'modelIsLinearStateSpace'});
if ~modelIsLinearStateSpace
    error('Model should be Linear State Space (LSS)')
end

%% PARSE POLICY ANALYSIS INFO FILE
fprintf('Parsing policy analysis info file model\n');
inputsForPolicyAnalysis = parse_policy_analysis_info_file(Model,...
    policyAnalysisInfoFileName);
inputFields = fieldnames(inputsForPolicyAnalysis);

%% GET BASELINE
fprintf('Loading baseline\n');
baselineInfo = inputsForPolicyAnalysis.BASELINE;
[RunData] = get_baseline(Model,baselineInfo);

%% ADD BASE TO POLICY ANALYSIS OUTPUT STRUCTURE
PolicyAnalysisOutput.BASELINE.Experiment.name = ...
    inputsForPolicyAnalysis.BASELINE.baseType{:};
PolicyAnalysisOutput.BASELINE.RunData = RunData;

%% POLICY ANALYSIS
% COMMITMENT
if any(strcmpi(inputFields,'commitment'))
    fprintf('Computing optimal commitment projection(s)\n');
    OptimalCommitmentInfo = inputsForPolicyAnalysis.COMMITMENT;
    AlgorithmOptions = inputsForPolicyAnalysis.OPTIMISATION_OPTIONS;
    [~,optCommOutput] = compute_optimal_commitment_projection(...
        Model,RunData,OptimalCommitmentInfo,AlgorithmOptions);
    PolicyAnalysisOutput.COMMITMENT =optCommOutput;
end
% EXOGENOUS PATH
if any(strcmpi(inputFields,'exogenous_path'));
    fprintf('Computing exogenous policy path projection(s)\n');
    ExogenousPathInfo = inputsForPolicyAnalysis.EXOGENOUS_PATH;
    ExogPathOutput = compute_exogenous_path_projection(...
        Model,RunData,ExogenousPathInfo);
    PolicyAnalysisOutput.EXOGENOUS_PATH = ExogPathOutput;
end

end
