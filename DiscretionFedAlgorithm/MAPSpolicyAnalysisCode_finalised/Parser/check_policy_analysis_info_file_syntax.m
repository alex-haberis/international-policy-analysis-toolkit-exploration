function check_policy_analysis_info_file_syntax(...
    FileContents,FileKeywords,FileLineNumbers,InfoFileSyntaxE,Model)
% This function validates the content of an estimation info file.
% It checks that the info file content meets all of the MAPS linear state
% space (LSS) model estimation info file rules. It throws an exception 
% detailing the cause of any failure if the content does not.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the info
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the info file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> InfoFileSyntaxE: exception to add causes to
%   -> Model: MAPS LSS model which the estimation info file is associated
%
% OUTPUTS:
%   -> none
%
% DETAILS:
%   -> This estimation info file creation utility validates an estimation
%      info file against all documented estimation info file syntax rules. 
%   -> If it finds any syntax errors, it throws an exception detailing the
%      causes of the error(s) so that users can go into their info files 
%      and fix them.
%   -> The syntax checks are split into two parts: those that relate to
%      metadata syntax which apply to any model file (like all mnemonics 
%      must be unique etc) and those that relate specifically to estimation 
%      info files.
%   -> The content of the shared metadata syntax checking is controlled by
%      a configuration file, which contains information about which fields
%      to check and any parameters required for the checks.
%   -> The content for the estimation info file specific checks is 
%      controlled by a mixture of configuration and rules which are hard-
%      coded in the functions below. 
%   -> These estimation info file specific rules relate to the options
%      around choice of priors, posterior optimisation inputs/options and 
%      posterior simulation inputs/options. 
%
% NOTES:
%   -> See <> for an estimation info file user guide (which details all
%      options and rules)
%
% This version: 20/09/2012
% Author(s): Matt Waldron

%% CHECK INPUTS
if nargin < 5
    errId = ['MAPS:',mfilename,':BadNargin'];
    generate_and_throw_MAPS_exception(errId,{num2str(nargin)});
elseif ~isstruct(FileContents)
    errId = ['MAPS:',mfilename,':BadInput1'];
    generate_and_throw_MAPS_exception(errId);
elseif ~isstruct(FileKeywords)
    errId = ['MAPS:',mfilename,':BadInput2'];
    generate_and_throw_MAPS_exception(errId);
elseif ~isstruct(FileLineNumbers)
    errId = ['MAPS:',mfilename,':BadInput3'];
    generate_and_throw_MAPS_exception(errId);
elseif ~strcmp(class(InfoFileSyntaxE),'MException')
    errId = ['MAPS:',mfilename,':BadInput4'];
    generate_and_throw_MAPS_exception(errId);
elseif ~isstruct(Model)
    errId = ['MAPS:',mfilename,':BadInput5'];
    generate_and_throw_MAPS_exception(errId);    
end

%% GET ESTIMATION INFO FILE SYNTAX CHECKS CONFIGS
% These are split into metadata syntax checks which apply to all model 
% files and estimation info specific checks.
[metadataSyntaxChecksConfig,estimationInfoSyntaxChecksConfig] = ...
    get_estimation_info_file_syntax_checks_configs;

%% CHECK METADATA
% Call the shared MAPS model file metadata syntax checker to check all of
% the standard MAPS model file metadata syntax rules (like mnemonics must 
% be unique etc). This function will add causes to the exception passed in
% if any are found.
InfoFileSyntaxE = check_MAPS_model_file_metadata_syntax(...
    InfoFileSyntaxE,FileContents,FileKeywords,FileLineNumbers,...
    metadataSyntaxChecksConfig);

%% CHECK ESTIMATION INFO FILE SPECIFIC SYNTAX
% Run through each of the estimation info file specific syntax checks 
% (which are coded as sub-functions below) and catch any exceptions 
% encountered as causes in the master exception input.
nChecks = size(estimationInfoSyntaxChecksConfig,1);
for iCheck = 1:nChecks
    try
        iCheckFun = str2func(estimationInfoSyntaxChecksConfig{iCheck,1});
        iCheckFun(FileContents,FileKeywords,FileLineNumbers,...
            estimationInfoSyntaxChecksConfig{iCheck,2}{:},Model);
    catch SyntaxFunE
        InfoFileSyntaxE = addCause(InfoFileSyntaxE,SyntaxFunE);
    end
end

%% THROW MASTER EXCEPTION IF ANY CHECKS FAILED
if ~isempty(InfoFileSyntaxE.cause)
    throw(InfoFileSyntaxE)
end

end

%% FUNCTION TO CHECK PARAMETER MNEMONICS OVERLAP WITH MODEL
function check_parameters_overlap_with_model(FileContents,...
    FileKeywords,FileLineNumbers,thetaFieldNameInAddOn,...
    thetaFieldNameInModel,Model)                                            %#ok<DEFNU>
% This function validates metadata overlaps between the model & info file.
% It validates that the mnemonics of the parameters for which priors are 
% specified in the info file form part of the associated LSS model (i.e. 
% that the association is valid).
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> thetaFieldNameInAddOn: field name of the parameters in the add-on
%   -> thetaFieldNameInModel: field name of the parameters in the model
%   -> Model: LSS model
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NECESSARY
if ~isfield(FileContents,thetaFieldNameInAddOn)
    return
end

%% UNPACK INPUTS
thetaMnemsInFile = FileContents.(thetaFieldNameInAddOn);
thetaMnemsInFileLines = FileLineNumbers.(thetaFieldNameInAddOn);
thetaMnemsInFileKeyword = FileKeywords.(thetaFieldNameInAddOn);
thetaMnemsInModel = unpack_model(Model,{thetaFieldNameInModel});
    
%% CHECK PARAMETERS IN ESTIMATION FILE APPEAR IN MODEL
% Check that the parameter mnemonics of priors in the estimation info
% file appear within the model being associated. If they don't throw an 
% exception detailing causes of errors.
nonOverlapLogicals = ~ismember(thetaMnemsInFile,thetaMnemsInModel);
if any(nonOverlapLogicals)
    masterErrId = ['MAPS:',mfilename,':ParameterNonOverlapE'];
    masterErrArgs = {thetaMnemsInFileKeyword};
    errArgsList = [thetaMnemsInFile ...
        convert_numeric_column_vector_to_string_equivalent(...
        thetaMnemsInFileLines)];
    generate_MAPS_exception_add_causes_and_throw(...
        masterErrId,errArgsList,nonOverlapLogicals,masterErrArgs);
end
    
end

%% FUNCTION TO CHECK PRIOR DISTRIBUTIONS ARE VALID
function check_prior_distributions_are_valid(FileContents,...
    FileKeywords,FileLineNumbers,priorDistrField,~)                         %#ok<DEFNU>
% This function validates the names of the prior distributions.
% It validates that the prior distributions specified by the user are among
% those that can be used in the MAPS Bayesian estimation toolkit.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> priorDistrField: field name of the prior distribution names
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NECESSARY
if ~isfield(FileContents,priorDistrField)
    return
end

%% UNPACK INPUTS & GET CONFIG
priorDistrInFile = FileContents.(priorDistrField);
priorDistrKeyword = FileKeywords.(priorDistrField);
priorDistrLineNumbers = FileLineNumbers.(priorDistrField);
priorDistrConfig = get_prior_distributions_config;

%% CHECK PRIOR DISTRIBUTIONS EXIST IN LIST
invalidPriorDistrLogicals = ~ismember(priorDistrInFile,priorDistrConfig);
if any(invalidPriorDistrLogicals)    
    masterErrId = ['MAPS:',mfilename,':InvalidDistrE'];
    masterErrArgs = {priorDistrKeyword ...
        create_comma_separated_list(priorDistrConfig)};
    errArgsList = [priorDistrInFile ...
        convert_numeric_column_vector_to_string_equivalent(...
        priorDistrLineNumbers)];
    generate_MAPS_exception_add_causes_and_throw(...
        masterErrId,errArgsList,invalidPriorDistrLogicals,masterErrArgs);
end

end

%% FUNCTION TO CHECK PARAMETER BOUNDS ARE VALID
function check_parameter_bounds_are_valid(FileContents,...
    FileKeywords,FileLineNumbers,thetaEstLBfield,thetaEstUBfield,~)         %#ok<DEFNU>
% This function validates the parameter bounds.
% It validates that the parameter lower bounds specified are strictly 
% smaller than the parameter upper bounds.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> thetaEstLBfield: field names of the parameter lower bounds
%   -> thetaEstUBfield: field names of the parameter upper bounds
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NECESSARY
if ~isfield(FileContents,thetaEstLBfield) || ...
        ~isfield(FileContents,thetaEstUBfield)
    return
end

%% SETUP EXCEPTION
errId = ['MAPS:',mfilename,':InvalidParamBoundsE'];
priorsKeyword = FileKeywords.(thetaEstLBfield);
InvalidBoundsE = generate_MAPS_exception(errId,{priorsKeyword});

%% CALL HELPER FUNCTION
InvalidBoundsE = check_bounds_are_well_specified(InvalidBoundsE,...
    errId,FileContents,FileLineNumbers,thetaEstLBfield,thetaEstUBfield);

%% THROW EXCEPTION AS APPROPRIATE
if ~isempty(InvalidBoundsE.cause)
    throw(InvalidBoundsE);
end
    
end

%% FUNCTION TO CHECK BETA DISTRIBUTION PARAMETERS
function check_beta_parameters_are_valid(FileContents,...
    FileKeywords,FileLineNumbers,priorDistrField,priorDistrMeanField,...
    priorDistrStdField,thetaEstLBField,thetaEstUBField,~)                   %#ok<DEFNU>
% This function validates the parameters of beta distributions.
% It validates that the standard deviations are strictly positive, and that 
% the means and bounds are in the unit interval.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> priorDistrField: field name of the prior distribution
%   -> priorDistrMeanField: field name of the mean parameter
%   -> priorDistrStdField: field name of the std parameter
%   -> thetaEstLBField: field name of the lower bound for estimation
%   -> thetaEstUBField: field name of the upper bound for estimation
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,priorDistrField)
    return
end

%% CHECK FOR BETA DISTRIBUTION USE
priorDistrs = FileContents.(priorDistrField);
isBeta = (strcmp('beta',priorDistrs));
if ~any(isBeta)
    return
end

%% SETUP MASTER EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidBetaParamsE'];
priorsKeyword = FileKeywords.(priorDistrField);
BetaParamsE = generate_MAPS_exception(masterErrId,{priorsKeyword});

%% CHECK MEANS
if isfield(FileContents,priorDistrMeanField)
    errId = [masterErrId,':BadMean'];
    BetaParamsE = check_beta_parameters_are_in_unit_interval(...
        BetaParamsE,FileContents,FileLineNumbers,priorDistrMeanField,...
        isBeta,errId);
end    

%% CHECK STDS
if isfield(FileContents,priorDistrStdField)
    BetaParamsE = check_prior_standard_deviations_are_valid(BetaParamsE,...
        FileContents,FileLineNumbers,priorDistrStdField,isBeta);
end

%% CHECK BOUNDS
if isfield(FileContents,thetaEstLBField)
    errId = [masterErrId,':BadLB'];
    BetaParamsE = check_beta_parameters_are_in_unit_interval(...
        BetaParamsE,FileContents,FileLineNumbers,thetaEstLBField,...
        isBeta,errId);
end
if isfield(FileContents,thetaEstUBField)
    errId = [masterErrId,':BadUB'];
    BetaParamsE = check_beta_parameters_are_in_unit_interval(...
        BetaParamsE,FileContents,FileLineNumbers,thetaEstUBField,...
        isBeta,errId);
end

%% THROW MASTER EXCEPTION IF ANY CHECKS FAILED
if ~isempty(BetaParamsE.cause)
    throw(BetaParamsE)
end

end

%% FUNCTION TO CHECK GAMMA & INVERSE GAMMA DISTRIBUTION PARAMETERS
function check_gamma_parameters_are_valid(FileContents,...
    FileKeywords,FileLineNumbers,priorDistrField,priorDistrMeanField,...
    priorDistrStdField,thetaEstLBField,thetaEstUBField,~)                   %#ok<DEFNU>
% This function validates the parameters of gamma distributions.
% It validates that the standard deviations are strictly positive, the
% means are positive and that any lower bound specified is positive.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> priorDistrField: field name of the prior distribution
%   -> priorDistrMeanField: field name of the mean parameter
%   -> priorDistrStdField: field name of the std parameter
%   -> thetaEstLBField: field name of the lower bound for estimation
%   -> thetaEstUBField: field name of the upper bound for estimation
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,priorDistrField)
    return
end

%% CHECK FOR GAMMA & INVERSE GAMMA DISTRIBUTION USE
priorDistrs = FileContents.(priorDistrField);
isGammaOrInvGamma = ...
    (strcmp('gamma',priorDistrs)|strcmp('invgamma',priorDistrs));
if ~any(isGammaOrInvGamma)
    return
end

%% SETUP MASTER EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidGammaParamsE'];
priorsKeyword = FileKeywords.(priorDistrField);
GammaParamsE = generate_MAPS_exception(masterErrId,{priorsKeyword});

%% CHECK MEANS
if isfield(FileContents,priorDistrMeanField)
    errId = [masterErrId,':BadMean'];
    GammaParamsE = check_gamma_parameters_are_positive(...
        GammaParamsE,FileContents,FileLineNumbers,priorDistrMeanField,...
        isGammaOrInvGamma,errId);
end

%% CHECK STDS
if isfield(FileContents,priorDistrStdField)
    GammaParamsE = check_prior_standard_deviations_are_valid(...
        GammaParamsE,FileContents,FileLineNumbers,priorDistrStdField,...
        isGammaOrInvGamma);
end

%% CHECK BOUNDS
if isfield(FileContents,thetaEstLBField)
    errId = [masterErrId,':BadLB'];
    GammaParamsE = check_gamma_parameters_are_positive(...
        GammaParamsE,FileContents,FileLineNumbers,thetaEstLBField,...
        isGammaOrInvGamma,errId);
end
if isfield(FileContents,thetaEstUBField)
    errId = [masterErrId,':BadUB'];
    GammaParamsE = check_gamma_parameters_are_positive(...
        GammaParamsE,FileContents,FileLineNumbers,thetaEstUBField,...
        isGammaOrInvGamma,errId);
end

%% THROW MASTER EXCEPTION IF ANY CHECKS FAILED
if ~isempty(GammaParamsE.cause)
    throw(GammaParamsE)
end

end

%% FUNCTION TO CHECK NORMAL DISTRIBUTION PARAMETERS
function check_normal_parameters_are_valid(FileContents,...
    FileKeywords,FileLineNumbers,priorDistrField,priorDistrStdField,~)      %#ok<DEFNU>
% This function validates the parameters of normal distributions.
% It validates that the standard deviations are strictly positive.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> priorDistrField: field name of the prior distribution
%   -> priorDistrStdField: field name of the std parameter
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,priorDistrField)
    return
end

%% CHECK FOR NORMAL DISTRIBUTION USE
priorDistrs = FileContents.(priorDistrField);
isNormal = (strcmp('normal',priorDistrs));
if ~any(isNormal)
    return
end

%% SETUP MASTER EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidNormalParamsE'];
priorsKeyword = FileKeywords.(priorDistrField);
NormalParamsE = generate_MAPS_exception(masterErrId,{priorsKeyword});   

%% CHECK STDS
if isfield(FileContents,priorDistrStdField)
    NormalParamsE = check_prior_standard_deviations_are_valid(...
        NormalParamsE,FileContents,FileLineNumbers,priorDistrStdField,...
        isNormal);
end

%% THROW MASTER EXCEPTION IF ANY CHECKS FAILED
if ~isempty(NormalParamsE.cause)
    throw(NormalParamsE)
end

end

%% FUNCTION TO CHECK UNIFORM DISTRIBUTION PARAMETERS
function check_uniform_parameters_are_valid(FileContents,FileKeywords,...
    FileLineNumbers,priorDistrField,priorDistrLowerSupportField,...
    priorDistrUpperSupportField,thetaEstLBField,thetaEstUBField,~)          %#ok<DEFNU>
% This function validates the parameters of uniform distributions.
% It validates that the lower support is strictly smaller than the upper 
% support and that no additional bounds were supplied.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> priorDistrField: field name of the prior distribution
%   -> priorDistrLowerSupportField: field name of the lower support param
%   -> priorDistrUpperSupportField: field name of the upper support param
%   -> thetaEstLBField: field name of the lower bound for estimation
%   -> thetaEstUBField: field name of the upper bound for estimation
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,priorDistrField)
    return
end

%% CHECK FOR UNIFORM DISTRIBUTION USE
priorDistrs = FileContents.(priorDistrField);
isUniform = (strcmp('uniform',priorDistrs));
if ~any(isUniform)
    return
end

%% SETUP MASTER EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidUniformParamsE'];
priorsKeyword = FileKeywords.(priorDistrField);
UniformParamsE = generate_MAPS_exception(masterErrId,{priorsKeyword});   

%% CHECK LOWER SUPPORT IS STRICTLY SMALLER THAN UPPER SUPPORT
errId = [masterErrId,':InvalidSupport'];
UniformParamsE = check_bounds_are_well_specified(UniformParamsE,...
    errId,FileContents,FileLineNumbers,...
    priorDistrLowerSupportField,priorDistrUpperSupportField,isUniform);

%% CHECK LOWER BOUND IS INSIDE LOWER SUPPORT
errId = [masterErrId,':InvalidLowerBound'];
UniformParamsE = check_bounds_are_well_specified(UniformParamsE,...
    errId,FileContents,FileLineNumbers,...
    priorDistrLowerSupportField,thetaEstLBField,isUniform);

%% CHECK UPPER BOUND IS INSIDE UPPER SUPPORT
errId = [masterErrId,':InvalidUpperBound'];
UniformParamsE = check_bounds_are_well_specified(UniformParamsE,...
    errId,FileContents,FileLineNumbers,...
    thetaEstUBField,priorDistrUpperSupportField,isUniform);

%% THROW MASTER EXCEPTION IF ANY CHECKS FAILED
if ~isempty(UniformParamsE.cause)
    throw(UniformParamsE)
end

end

%% HELPER FUNCTION TO CHECK OPTIMISATION & SIMULATION OPTIONS
function check_optimisation_and_simulation_options_are_valid(...
    FileContents,FileKeywords,FileLineNumbers,optionNamesField,...
    optionValsField,~)                                                      %#ok<DEFNU>
% This helper validates posterior optimisation and simulation joint opts.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> optionNamesField: name of the field containing the option names
%   -> optionValsField: name of the field containing the option values
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,optionNamesField)
   return
end

%% UNPACK FILE CONTENTS AND CORRESPONDING LINE NUMBERS
optionNamesToCheck = FileContents.(optionNamesField);
optionValsToCheck = FileContents.(optionValsField);
optionLinesToCheck = FileLineNumbers.(optionNamesField);

%% CONSTRUCT EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidOptimAndSimOptions'];
optimAndSimOptionsKeyword = FileKeywords.(optionNamesField);
OptimAndSimOptionsE = generate_MAPS_exception(...
    masterErrId,{optimAndSimOptionsKeyword}); 

%% GET OPTIMISATION INPUTS VALIDATION CONFIG & UNPACK REQUIRED CONTENT
OptimAndSimOptionsConfig = ...
    compile_posterior_optim_and_sim_options_info_struct();
validOptionNames = OptimAndSimOptionsConfig.names;
validOptionDataTypes = OptimAndSimOptionsConfig.dataTypes;

%% CALL HELPER FUNCTION BELOW TO CHECK OPTION NAMES AND DATA TYPES
check_option_names_and_value_data_types_are_valid(OptimAndSimOptionsE,...
    optionNamesToCheck,optionValsToCheck,optionLinesToCheck,...
    validOptionNames,validOptionDataTypes);

end

%% HELPER FUNCTION TO CHECK OPTIMISATION INPUTS
function check_optimisation_inputs_are_valid(FileContents,FileKeywords,...
    FileLineNumbers,optimInputNameField,optimInputSourceField,...
    optimInputParam1Field,optimInputParam2Field,~)                          %#ok<DEFNU>
% This helper validates posterior optimisation inputs in the info file.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> optimInputNameField: field name of the optimisation input types
%   -> optimInputSourceField: field name of the optimisation input sources
%   -> optimInputParam1Field: field name of first parameter for source
%   -> optimInputParam2Field: field name of second parameter for source
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,optimInputNameField)
   return
end

%% CONSTRUCT EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidOptimInputs'];
optimInputsKeyword = FileKeywords.(optimInputNameField);
OptimInputsE = generate_MAPS_exception(masterErrId,{optimInputsKeyword}); 

%% GET OPTIMISATION INPUTS VALIDATION CONFIG
OptimInputsConfig = get_posterior_optimisation_inputs_config;

%% CALL GENERIC FUNCTION TO CHECK OPTIMISATION AND SIMULATION INPUTS
check_inputs_for_optimisation_or_simulation(OptimInputsE,...
    OptimInputsConfig,FileContents,FileLineNumbers,optimInputNameField,...
    optimInputSourceField,optimInputParam1Field,optimInputParam2Field);

end

%% HELPER FUNCTION TO CHECK SIMULATION INPUTS
function check_simulation_inputs_are_valid(FileContents,FileKeywords,...
    FileLineNumbers,simInputNameField,simInputSourceField,...
    simInputParam1Field,simInputParam2Field,~)                              %#ok<DEFNU>
% This helper validates posterior simulation inputs in the info file.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> simInputNameField: field name of the optimisation input types
%   -> simInputSourceField: field name of the optimisation input sources
%   -> simInputParam1Field: field name of first parameter for source
%   -> simInputParam2Field: field name of second parameter for source
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,simInputNameField)
   return
end

%% CONSTRUCT EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidSimInputs'];
simInputsKeyword = FileKeywords.(simInputNameField);
SimInputsE = generate_MAPS_exception(masterErrId,{simInputsKeyword}); 

%% GET OPTIMISATION INPUTS VALIDATION CONFIG
SimInputsConfig = get_posterior_simulation_inputs_config;

%% CALL GENERIC FUNCTION TO CHECK OPTIMISATION OR SIMULATION INPUTS
check_inputs_for_optimisation_or_simulation(SimInputsE,...
    SimInputsConfig,FileContents,FileLineNumbers,simInputNameField,...
    simInputSourceField,simInputParam1Field,simInputParam2Field);

end

%% HELPER FUNCTION TO CHECK OPTIMISATION OPTIONS
function check_optimisation_options_are_valid(FileContents,FileKeywords,...
    FileLineNumbers,optOptionNames,optOptionVals,~)                         %#ok<DEFNU>
% This helper validates posterior optimisation options in the info file.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> optOptionNames: field name of the optimisation option names
%   -> optOptionVals: field name of the corresponding optim options
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,optOptionNames) && ...
        ~isfield(FileContents,optOptionVals)
   return
end

%% CONSTRUCT EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidOptimOptions'];
optimOptionsKeyword = FileKeywords.(optOptionNames);
OptimOptionsE = generate_MAPS_exception(masterErrId,{optimOptionsKeyword}); 

%% GET OPTIMISATION OPTIONS CONFIGS
OptimOptionsConfig = ...
    compile_posterior_optimisation_and_routine_options_info_struct();
validOptimRoutines = get_posterior_optimisation_routines_config();

%% CALL GENERIC FUNCTION TO CHECK OPTIMISATION AND SIMULATION OPTIONS
check_options_for_optimisation_or_simulation(OptimOptionsE,...
    FileContents,FileLineNumbers,optOptionNames,optOptionVals,...
    OptimOptionsConfig,validOptimRoutines);

end

%% HELPER FUNCTION TO CHECK SIMULATION OPTIONS
function check_simulation_options_are_valid(FileContents,FileKeywords,...
    FileLineNumbers,simOptionNames,simOptionVals,~)                         %#ok<DEFNU>
% This helper validates posterior simulation options in the info file.
%
% INPUTS:
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileKeywords: structure (with the same fields as the above) 
%      containing the keywords used in the model file
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> simOptionNames: field name of the simulation option names
%   -> simOptionVals: field name of the corresponding sim options
%
% OUTPUTS:
%   -> none

%% CHECK IF CHECK IS NEEDED
if ~isfield(FileContents,simOptionNames) && ...
        ~isfield(FileContents,simOptionVals)
   return
end

%% CONSTRUCT EXCEPTION
masterErrId = ['MAPS:',mfilename,':InvalidSimOptions'];
simOptionsKeyword = FileKeywords.(simOptionNames);
SimOptionsE = generate_MAPS_exception(masterErrId,{simOptionsKeyword}); 

%% GET SIMULATION OPTIONS CONFIGS
SimOptionsConfig = ...
    compile_posterior_simulation_and_routine_options_info_struct();
validSimRoutines = get_simulation_routines_config();

%% CALL GENERIC FUNCTION TO CHECK OPTIMISATION AND SIMULATION OPTIONS
check_options_for_optimisation_or_simulation(SimOptionsE,...
    FileContents,FileLineNumbers,simOptionNames,simOptionVals,...
    SimOptionsConfig,validSimRoutines);

end

%% HELPER FUNCTION TO CHECK OPTIMISATION AND SIMULATION INPUTS
function check_inputs_for_optimisation_or_simulation(...
    InputsE,InputsConfig,FileContents,FileLineNumbers,...
    inputNameField,inputSourceField,inputParam1Field,inputParam2Field)
% This helper validates optimisation & simulation input instructions.
% It uses configuration information and helper functions below to check
% that users have provided valid optimisation and simulation inputs.
%
% INPUTS:
%   -> InputsE: exception to add causes to if necessary
%   -> InputsConfig: structure detailing configuration info for the input
%   -> FileContents: structure of estimation info file contents
%   -> FileLineNumbers: structure of same fields with info line numbers
%   -> inputNameField: field name of the input names
%   -> inputSourceField: field name of the input sources
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> none

%% UNPACK INPUTS
% If first condition isn't true, then there is nothing to check - this
% should already have been caught on the info file config info which
% describes whether particular fields are compulsory or not.
if ~isfield(FileContents,inputNameField) && ...
        ~isfield(FileContents,inputSourceField)
    return
else
    inputNames = FileContents.(inputNameField);
    inputSources = FileContents.(inputSourceField);
    inputLines = FileLineNumbers.(inputNameField); 
end

%% CHECK INPUT NAME FIELDS ARE VALID
validInputNames = fieldnames(InputsConfig);
unknownNameLogicals = ~ismember(inputNames,validInputNames);
if any(unknownNameLogicals)
    masterErrId = ['MAPS:',mfilename,':UnknownInputNames'];
    masterErrArgs = validInputNames';
    errArgs = [inputNames ...
        convert_numeric_column_vector_to_string_equivalent(inputLines)];
    BadInputNameE = generate_MAPS_exception_and_add_causes_from_list(...
        masterErrId,errArgs,unknownNameLogicals,masterErrArgs);
    InputsE = addCause(InputsE,BadInputNameE);
end
missingNameLogicals = ~ismember(validInputNames,inputNames); 
if any(missingNameLogicals)
    masterErrId = ['MAPS:',mfilename,':MissingInputNames'];
    errArgs = validInputNames;
    BadInputNameE = generate_MAPS_exception_and_add_causes_from_list(...
        masterErrId,errArgs,missingNameLogicals);
    InputsE = addCause(InputsE,BadInputNameE);
end

%% CHECK INPUT SOURCES & PARAMETERS FOR THOSE SOURCES ARE VALID
nInputNames = size(inputNames,1);
for iInput = 1:nInputNames
    if ~unknownNameLogicals(iInput)
        iInputName = inputNames{iInput};
        iInputSource = inputSources{iInput};
        iInputLine = inputLines(iInput);
        iInputConfig = InputsConfig.(iInputName);
        iNameValidSources = fieldnames(iInputConfig);
        if ~strcmp(iNameValidSources,iInputSource)
            errId = ['MAPS:',mfilename,':BadInputSource'];
            errArgs = {iInputSource iInputName ...
                 num2str(iInputLine) iNameValidSources'};
            InputsE = generate_MAPS_exception_and_add_as_cause(...
                InputsE,errId,errArgs);
        else
            iInputParamCheckFuncStr = ...
                iInputConfig.(iInputSource).checkerFunction;
            iInputParamCheckFunc = str2func(iInputParamCheckFuncStr);
            InputsE = iInputParamCheckFunc(InputsE,iInputSource,...
                num2str(iInputLine),iInput,FileContents,...
                inputParam1Field,inputParam2Field);
        end
    end
end

%% THROW EXCEPTION
if ~isempty(InputsE.cause)
    throw(InputsE)
end

end

%% HELPER FUNCTION TO CHECK OPTIMISATION & SIMULATION OPTIONS
function check_options_for_optimisation_or_simulation(...
    OptionsE,FileContents,FileLineNumbers,optionNamesField,...
    optionValsField,OptionsConfig,validRoutines)                  
% This helper validates optimisation & simulation options in the info file.
%
% INPUTS:
%   -> OptionsE: Exception to add causes to
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> optionNamesField: field name of the option names
%   -> optionValsField: field name of the corresponding options
%   -> OptionsConfig: structure of information about the options
%   -> validRoutines: valid routines for optimisation/simulation
%
% OUTPUTS:
%   -> none

%% UNPACK OPTION NAMES, VALUES & LINE NUMBERS IN INFO FILE
optionNames = FileContents.(optionNamesField);
optionVals = FileContents.(optionValsField);
optionLineNumbers = FileLineNumbers.(optionNamesField);

%% UNPACK OPTION CONFIGURATION INFORMATION
validOptionNames = OptionsConfig.names;
validOptionDataTypes = OptionsConfig.dataTypes;
validOptionIsRoutineSpecific = OptionsConfig.isRoutineSpecific;
validOptionIsRoutineName = OptionsConfig.isRoutineName;
validOptionAssociatedRoutines = OptionsConfig.associatedRoutines;

%% DETERMINE WHICH OPTIONS RELATE TO SPECIFIC ROUTINES
% Create two sets of logicals: one indicating the options that are
% associated with specific routines; one indicating the options that are
% associated with the option to specify what a particular routine is below.
[validOptionNameLogicals,optionNameInds] = ismember(...
    optionNames,validOptionNames);
validOptionNameInds = optionNameInds(validOptionNameLogicals);
routineSpecificLogicals = false(size(validOptionNameLogicals,1),1);
routineSpecificLogicals(validOptionNameLogicals) = ...
    validOptionIsRoutineSpecific(validOptionNameInds);
routineNameFieldName = validOptionNames{validOptionIsRoutineName};
routineNameLogicals = strcmp(optionNames,routineNameFieldName);

%% VALIDATE ROUTINE NAME IF ANY ROUTINE SPECIFIC OPTIONS WERE PROVIDED
% If any of the options are associated with a specific optimisation or
% simulation routine, then a valid routine name must be provided as part of
% the set of options. Throw an exception, if not.
if any(routineSpecificLogicals)
    routineSpecificOptionsProvided = true;
    if ~any(routineNameLogicals)
        routineNameProvided = false;
        errId = ['MAPS:',mfilename,':MissingRoutineNameOption'];
        OptionsE = generate_MAPS_exception_and_add_as_cause(...
            OptionsE,errId);
    elseif sum(routineNameLogicals) > 1
        routineNameProvided = false;
        errId = ['MAPS:',mfilename,':MultipleRoutineNameOptions'];
        OptionsE = generate_MAPS_exception_and_add_as_cause(...
            OptionsE,errId);
    else
        routineName = optionVals{routineNameLogicals};
        if ~any(strcmp(routineName,validRoutines))
            routineNameProvided = false;
            errId = ['MAPS:',mfilename,':BadRoutineNameOption'];
            errArgs = {routineName ...
                num2str(optionLineNumbers(routineNameLogicals)) ...
                validRoutines};
            OptionsE = generate_MAPS_exception_and_add_as_cause(...
                OptionsE,errId,errArgs);
        else
            routineNameProvided = true;
        end
    end
else
    routineSpecificOptionsProvided = false;
end

%% ADJUST SET OF OPTIONS TO CHECK BELOW
% If routine specific options were included in the estimation info file, 
% but a valid routine name were not then it is not possible to do any
% further meanignful checks on the options so remove them from the list.
if routineSpecificOptionsProvided && ~routineNameProvided
    optsToCheck = ~(routineNameLogicals|routineSpecificLogicals);
    optionNamesToCheck = optionNames(optsToCheck);
    optionValsToCheck = optionVals(optsToCheck);
    optionLinesToCheck = optionLineNumbers(optsToCheck);
else
    optionNamesToCheck = optionNames;
    optionValsToCheck = optionVals;
    optionLinesToCheck = optionLineNumbers;
end

%% ADJUST DEFAULT SET TO INCLUDE ONLY OPTIONS SPECIFIC TO ROUTINE CHOSEN
% Remove options in the config that re not applicable to the specific
% routine being used. The reason for doing this is to ensure that the check
% below is a check of whether valid options have been provided given the 
% routine selected. This will also stop the validation of option value 
% checks from breaking is the same option were provided in more than on 
% routine, but with a different meaning and assumption. The extra
% complexity here will allow routines to be added in the future without
% having to have unique names for the options associated with them.
if routineSpecificOptionsProvided && routineNameProvided
    associatedRoutineLogicals = strcmp(...
        routineName,validOptionAssociatedRoutines);
    optsToRetain = (...
        associatedRoutineLogicals|~validOptionIsRoutineSpecific);
    validOptionNamesGivenRoutine = validOptionNames(optsToRetain);
    validOptionDataTypesGivenRoutine = validOptionDataTypes(optsToRetain);
else
    validOptionNamesGivenRoutine = validOptionNames;
    validOptionDataTypesGivenRoutine = validOptionDataTypes;
end

%% CALL HELPER FUNCTION TO CHECK THE NAMES AND VALUES OF THE OPTIONS
check_option_names_and_value_data_types_are_valid(OptionsE,...
    optionNamesToCheck,optionValsToCheck,optionLinesToCheck,...
    validOptionNamesGivenRoutine,validOptionDataTypesGivenRoutine);

end

%% HELPER FUNCTION TO CHECK OPTION NAMES & VALUE DATA TYPES ARE VALID
function check_option_names_and_value_data_types_are_valid(OptionsE,...
    optionNamesToCheck,optionValsToCheck,optionsToCheckLineNumbers,...
    validOptionNames,validOptionValDataTypes) 
% This helper validates the names and value data types of a set of options.
%
% INPUTS:
%   -> OptionsE: Exception to add causes to
%   -> optionNamesToCheck: names of options in info file
%   -> optionValsToCheck: values for those options
%   -> optionsToCheckLineNumbers: line numbers on which the options appear
%   -> validOptionNames: list of valid option names
%   -> validOptionValDataTypes: list of valid option values
%
% OUTPUTS:
%   -> none (throws an exception if any found)

%% CHECK OPTION NAMES ARE VALID
invalidNameLogicals = ~ismember(optionNamesToCheck,validOptionNames);
if any(invalidNameLogicals)
    errId = ['MAPS:',mfilename,':BadOptionNames'];
    errArgsList = [optionNamesToCheck ...
        convert_numeric_column_vector_to_string_equivalent(...
        optionsToCheckLineNumbers)];
    BadOptionNamesE = generate_MAPS_exception_and_add_causes_from_list(...
        errId,errArgsList,invalidNameLogicals);
    OptionsE = addCause(OptionsE,BadOptionNamesE);
end

%% CHECK OPTION VALUE DATA TYPES ARE VALID
masterErrId = ['MAPS:',mfilename,':BadOptionDataTypes'];
InvalidDataTypesE = generate_MAPS_exception(masterErrId);
nOptionsToCheck = size(optionNamesToCheck,1);
for iOpt = 1:nOptionsToCheck
    if ~invalidNameLogicals(iOpt)
        iOptName = optionNamesToCheck{iOpt};
        iOptVal = optionValsToCheck{iOpt};
        iOptLogicals = ismember(validOptionNames,iOptName);
        iOptValDataType = validOptionValDataTypes{iOptLogicals};
        try
            convert_string_to_alternative_data_type(...
                iOptVal,iOptValDataType,true);
        catch StringConversionE
            errId = [masterErrId,':Instance'];
            errArgs = {iOptName num2str(optionsToCheckLineNumbers(iOpt))};
            InvalidDataTypesEi = generate_MAPS_exception_and_add_cause(...
                StringConversionE,errId,errArgs);
            InvalidDataTypesE = addCause(...
                InvalidDataTypesE,InvalidDataTypesEi);
        end
    end
end
if ~isempty(InvalidDataTypesE.cause)
    OptionsE = addCause(OptionsE,InvalidDataTypesE);
end

%% THROW EXCEPTION AS APPROPRIATE
if ~isempty(OptionsE.cause)
    throw(OptionsE);
end

end

%% HELPER FUNCTION TO CHECK THAT NO INPUT SOURCE PARAMS EXIST
function InputsE = check_no_input_source_parameters_exist(InputsE,...
    inputSourceName,inputLineNumberStr,inputIndex,FileContents,...
    inputParam1Field,inputParam2Field)
% This helper validates that no input source parameters exist.
% Some optimisation and simulation input sources require no additional
% parameters. This function checks that none indeed were provided by the
% user in the estimation info file. If they were it creates an exception.
%
% INPUTS:
%   -> InputsE: exception to add causes to if necessary
%   -> inputSourceName: input source name
%   -> inputLineNumberStr: input source line number (as a string)
%   -> inputIndex: input index number
%   -> FileContents: structure of file contents
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> InputsE: updated exception

%% CHECK SOURCE PARAMETERS DO NOT EXIST
paramFieldsExist = unpack_input_source_parameters(...
    FileContents,inputIndex,inputParam1Field,inputParam2Field);

%% CONSTRUCT EXCEPTION AS NECESSARY
if any(paramFieldsExist)
    errId = ['MAPS:',mfilename,':SourceParamsShouldNotExist'];
    errArgs = {inputSourceName inputLineNumberStr};
    InputsE = generate_MAPS_exception_and_add_as_cause(...
        InputsE,errId,errArgs);
end

end

%% HELPER FUNCTION TO CHECK THAT INPUT COULD BE LOADED FROM A MAT FILE
function InputsE = check_inputs_can_be_loaded_from_mat_file(InputsE,...
    inputSourceName,inputLineNumberStr,inputIndex,FileContents,...
    inputParam1Field,inputParam2Field)                                      %#ok<DEFNU>
% This helper validates that a load input from mat file source is valid.
% It checks that the input can in fact be loaded (i.e. exists) in the mat
% file on the relevant search path.
%
% INPUTS:
%   -> InputsE: exception to add causes to if necessary
%   -> inputSourceName: input source name
%   -> inputLineNumberStr: input source line number (as a string)
%   -> inputIndex: input index number
%   -> FileContents: structure of file contents
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> InputsE: updated exception

%% CHECK SOURCE PARAMETERS EXIST
[inputParamFieldsExist,inputParams] = unpack_input_source_parameters(...
    FileContents,inputIndex,inputParam1Field,inputParam2Field);

%% ADD EXCEPTION
% Add an exception if either of the file name and variable name parameters
% were not provided or if the variable could not be loaded from the file.
if ~all(inputParamFieldsExist)
    errId = ['MAPS:',mfilename,':MissingFileVarParam'];
    errArgs = {inputSourceName inputLineNumberStr};
    InputsE = generate_MAPS_exception_and_add_as_cause(...
        InputsE,errId,errArgs);
else
    fileName = inputParams{1};
    varName = inputParams{2};
    try
        var = load_variables_from_mat_file(fileName,varName);               %#ok<NASGU>
    catch LoadE
        errId = ['MAPS:',mfilename,':BadMatLoadInstruction'];
        LoadInstructionE = generate_MAPS_exception_and_add_cause(...
            LoadE,errId,{inputLineNumberStr});
        InputsE = addCause(InputsE,LoadInstructionE);
    end
end

end

%% HELPER FUNCTION TO CHECK THAT PARAMS COULD BE LOADED FROM EXCEL
function InputsE = check_parameters_can_be_loaded_from_excel(InputsE,...
    inputSourceName,inputLineNumberStr,inputIndex,FileContents,...
    inputParam1Field,inputParam2Field)                                      %#ok<DEFNU>
% This helper validates that a load from Excel source is valid.
% It checks that the parameters can in fact be loaded (i.e. exist) in the
% sepcified sheet of the specified Excel file.
%
% INPUTS:
%   -> InputsE: exception to add causes to if necessary
%   -> inputSourceName: input source name
%   -> inputLineNumberStr: input source line number (as a string)
%   -> inputIndex: input index number
%   -> FileContents: structure of file contents
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> InputsE: updated exception

%% CHECK SOURCE PARAMETERS EXIST
[inputParamFieldsExist,inputParams] = unpack_input_source_parameters(...
    FileContents,inputIndex,inputParam1Field,inputParam2Field);

%% ADD EXCEPTION
% Add an exception if either of the file name and sheet name parameters
% were not provided or if the variable could not be loaded from Excel.
% Note that this check does not rule out the possibility that the
% parameters specified in the Excel sheet do not match the parameters being
% estimated - this is checked in the execution code on loading.
if ~all(inputParamFieldsExist)
    errId = ['MAPS:',mfilename,':MissingFileSheetParam'];
    errArgs = {inputSourceName inputLineNumberStr};
    InputsE = generate_MAPS_exception_and_add_as_cause(...
        InputsE,errId,errArgs);
else
    fileName = inputParams{1};
    sheetName = inputParams{2};
    try
        load_parameters_and_or_bounds_from_excel(fileName,sheetName);
    catch LoadE
        errId = ['MAPS:',mfilename,':BadExcelLoadInstruction'];
        LoadInstructionE = generate_MAPS_exception_and_add_cause(...
            LoadE,errId,{inputLineNumberStr});
        InputsE = addCause(InputsE,LoadInstructionE);
    end
end

end

%% HELPER FUNCTION TO CHECK GET INPUT FROM OPTIMISATION INSTRUCTION
function InputsE = check_get_parameters_from_optimisation_instruction(...
    InputsE,inputSourceName,inputLineNumberStr,inputIndex,FileContents,...
    inputParam1Field,inputParam2Field)                                      %#ok<DEFNU>
% This helper validates a get params from optimisation instruction.
% It checks that the right number of parameters have been provided using 
% another helper and then it checks that the optimiser used will in fact 
% be run (i.e. that optimisation inputs have been provided).
%
% INPUTS:
%   -> InputsE: exception to add causes to if necessary
%   -> inputSourceName: input source name
%   -> inputLineNumberStr: input source line number (as a string)
%   -> inputIndex: input index number
%   -> FileContents: structure of file contents
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> InputsE: updated exception

%% CHECK SOURCE PARAMETERS DO NOT EXIST
InputsE = check_no_input_source_parameters_exist(InputsE,...
    inputSourceName,inputLineNumberStr,inputIndex,FileContents,...
    inputParam1Field,inputParam2Field);

%% CHECK OPTIMISATION INPUTS PROVIDED
% If no optimisation inputs were provided, then it is not possible to run a
% posterior optimisation so the inputs for a posterior simulation cannot be
% derived from optimisation.
if ~isfield(FileContents,'optInputNames')
    errId = ['MAPS:',mfilename,':NoOptimisationForSimInput'];
    errArgs = {inputSourceName inputLineNumberStr};
    InputsE = generate_MAPS_exception_and_add_as_cause(...
        InputsE,errId,errArgs);
end

end

%% HELPER FUNCTION TO CHECK GET INPUT FROM PRIORS INSTRUCTION
function InputsE = check_get_parameters_from_priors_instruction(...
    InputsE,inputSourceName,inputLineNumberStr,inputIndex,FileContents,...
    inputParam1Field,inputParam2Field)                                      %#ok<DEFNU>
% This helper validates a get params from priors instruction.
% It checks that the right number of parameters have been provided using 
% another helper and then it checks that the type parameter is valid.
%
% INPUTS:
%   -> InputsE: exception to add causes to if necessary
%   -> inputSourceName: input source name
%   -> inputLineNumberStr: input source line number (as a string)
%   -> inputIndex: input index number
%   -> FileContents: structure of file contents
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> InputsE: updated exception

%% CHECK SOURCE PARAMETERS EXIST
[inputParamFieldsExist,inputParams] = unpack_input_source_parameters(...
    FileContents,inputIndex,inputParam1Field,inputParam2Field);

%% ADD EXCEPTION
% Add an exception if too few or too many parameters were provided or if
% the parameter detailing the numerical routine to use is not in the list
% of valid MAPS routines.
if ~(inputParamFieldsExist(1)) || inputParamFieldsExist(2)
    errId = ['MAPS:',mfilename,':WrongNumberOfParamsForGetFromPriors'];
    errArgs = {inputSourceName inputLineNumberStr};
    InputsE = generate_MAPS_exception_and_add_as_cause(...
        InputsE,errId,errArgs);
else
    distributionStatType = inputParams{1};
    handledStatTypes = {'mean','mode'};
    if ~any(strcmp(distributionStatType,handledStatTypes))
        errId = ['MAPS:',mfilename,':InvalidStatTypeFromPriorsOption'];
        errArgs = {...
            distributionStatType inputLineNumberStr handledStatTypes};
        InputsE = generate_MAPS_exception_and_add_as_cause(InputsE,...
            errId,errArgs);
    end
end

end

%% HELPER FUNCTION TO CHECK NUMERICAL COMPUTATION OF HESSIAN INSTRUCTION
function InputsE = ...
    check_instruction_for_numerical_computation_of_hessian_is_valid(...
    InputsE,inputSourceName,inputLineNumberStr,inputIndex,FileContents,...
    inputParam1Field,inputParam2Field)                                      %#ok<DEFNU>
% This helper validates a numerical computation of hessian instruction.
%
% INPUTS:
%   -> InputsE: exception to add causes to if necessary
%   -> inputSourceName: input source name
%   -> inputLineNumberStr: input source line number (as a string)
%   -> inputIndex: input index number
%   -> FileContents: structure of file contents
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> InputsE: updated exception

%% CHECK SOURCE PARAMETERS EXIST
[inputParamFieldsExist,inputParams] = unpack_input_source_parameters(...
    FileContents,inputIndex,inputParam1Field,inputParam2Field);

%% ADD EXCEPTION
% Add an exception if too few or too many parameters were provided or if
% the parameter detailing the numerical routine to use is not in the list
% of valid MAPS routines.
if ~(inputParamFieldsExist(1)) || inputParamFieldsExist(2)
    errId = ['MAPS:',mfilename,':WrongNumberOfParamsForHess'];
    errArgs = {inputSourceName inputLineNumberStr};
    InputsE = generate_MAPS_exception_and_add_as_cause(...
        InputsE,errId,errArgs);
else
    orderStr = inputParams{1};
    handledOrderTypes = {'first-order','second-order'};
    if ~any(strcmp(orderStr,handledOrderTypes))
        errId = ['MAPS:',mfilename,':InvalidNumericalInvHessOption'];
        errArgs = {orderStr inputLineNumberStr handledOrderTypes};
        InputsE = generate_MAPS_exception_and_add_as_cause(InputsE,...
            errId,errArgs);
    end
end

end

%% HELPER FUNCTION TO UNPACK INPUT SOURCE PARAMETERS
function [inputParamFieldsExist,inputParams] = ...
    unpack_input_source_parameters(...
    FileContents,inputIndex,inputParam1Field,inputParam2Field)
% This helper unpacks input source parameters for checker functions.
%
% INPUTS:
%   -> FileContents: structure of file contents
%   -> inputIndex: input index number
%   -> inputParam1Field: field name of the first source parameter
%   -> inputParam2Field: field name of the second source parameter
%
% OUTPUTS:
%   -> inputParamFieldsExist: logical array
%   -> inputParams: cell array

%% SETUP OUTPUTS
paramFields = {inputParam1Field inputParam2Field};
nParamFields = size(paramFields,2);
inputParamFieldsExist = false(1,nParamFields);
inputParams = cell(1,nParamFields);

%% LOOP THROUGH PARAMETER FIELDS
for iParam = 1:nParamFields
    if isfield(FileContents,paramFields{iParam})
        allInputParams = FileContents.(paramFields{iParam});
        inputParams{iParam} = allInputParams{inputIndex};
        if ~isempty(inputParams{iParam})
            inputParamFieldsExist(iParam) = true;
        end
    end
end

end

%% HELPER FUNCTION TO CHECK BOUNDS
function DistrParamsE = check_bounds_are_well_specified(DistrParamsE,...
    masterErrId,FileContents,FileLineNumbers,lbField,...
    ubField,distrLogicals)
% This helper validates bounds in a variety of different contexts.
%
% INPUTS:
%   -> DistrParamsE: exception to add causes to if necessary
%   -> masterErrId: identifier for an exception to add if necessary
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> lbField: field name of the lower bound
%   -> ubField: field name of the upper bound
%   -> distrLogicals: logicals for the distribution being checked
%
% OUTPUTS:
%   -> DistrParamsE: updated exception

%% CHECK IF CHECK IS NEEDED  
if ~isfield(FileContents,lbField) || ~isfield(FileContents,ubField)
    return
end

%% UNPACK INPUTS
lbStrs = FileContents.(lbField);
ubStrs = FileContents.(ubField);
lbLineNumbers = FileLineNumbers.(lbField);
ubLineNumbers = FileLineNumbers.(ubField);
if ~isequal(lbLineNumbers,ubLineNumbers)
    errId = ['MAPS:',mfilename,'UnexpectedFileFormat'];
    generate_and_throw_MAPS_exception(errId);
end  

%% EXTRACT THE CONTENT TO BE CHECKED
if nargin > 6
    distrLBstrs = lbStrs(distrLogicals);
    distrUBstrs = ubStrs(distrLogicals);
    distrLBlineNumbers = lbLineNumbers(distrLogicals);
else
    distrLBstrs = lbStrs;
    distrUBstrs = ubStrs;
    distrLBlineNumbers = lbLineNumbers;
end

%% OVERWRITE BOUNDS NOT INPUT
% If the user did not input a lower or upper bound (or they did but the 
% input does not constitute a valid MATLAB double representation of a 
% numeric), then the lower bound is set to -inf and the upper bound to +inf
% (this ensures that this check is orthogonal to other validity checks like
% the validity of the numbers themselves).
distrLBs = convert_column_string_array_to_numeric_equivalent(distrLBstrs);
distrUBs = convert_column_string_array_to_numeric_equivalent(distrUBstrs);
distrLBs(isnan(distrLBs)) = -inf;
distrUBs(isnan(distrUBs)) = inf;

%% CHECK BOUNDS 
invalidBoundLogicals = (distrLBs>=distrUBs);
if any(invalidBoundLogicals)
    errArgsList = convert_numeric_column_vector_to_string_equivalent(...
        distrLBlineNumbers);
    InvalidBoundsE = generate_MAPS_exception_and_add_causes_from_list(...
        masterErrId,errArgsList,invalidBoundLogicals);
    DistrParamsE = addCause(DistrParamsE,InvalidBoundsE);
end

end

%% HELPER FUNCTION TO CHECK STANDARD DEVIATIONS OF PRIOR DISTRIBUTIONS
function DistrParamsE = check_prior_standard_deviations_are_valid(...
    DistrParamsE,FileContents,FileLineNumbers,priorDistrStdField,...
    distrLogicals)
% This helper validates that std parameters are strictly positive.
%
% INPUTS:
%   -> DistrParamsE: exception to add causes to
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> priorDistrStdField: field name of the std parameter
%   -> distrLogicals: logicals for the distribution being checked
%
% OUTPUTS:
%   -> DistrParamsE: updated exception

%% DEFINE BOUNDS OF PARAMETERS
stdLB = eps;
stdUB = inf;

%% CALL HELPER FUNCTION TO CHECK
masterErrId = ['MAPS:',mfilename,':InvalidStdE'];
DistrParamsE = check_parameters_fall_between_bounds(...
    DistrParamsE,FileContents,FileLineNumbers,priorDistrStdField,...
    distrLogicals,stdLB,stdUB,masterErrId);

end

%% HELPER FUNCTION TO CHECK BETA PARAMS ARE IN UNIT INTERVAL
function BetaParamsE = check_beta_parameters_are_in_unit_interval(...
    BetaParamsE,FileContents,FileLineNumbers,distrParamField,...
    betaLogicals,masterErrId)
% This helper validates that beta params are in unit circle.
%
% INPUTS:
%   -> BetaParamsE: exception to add causes to
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> distrParamField: field name of the parameter
%   -> betaLogicals: logicals for the distribution being checked
%   -> masterErrId: exception identifier
%
% OUTPUTS:
%   -> BetaParamsE: updated exception

%% DEFINE BOUNDS OF PARAMETERS
betaParamsLB = 0;
betaParamsUB = 1;

%% CALL HELPER FUNCTION TO CHECK
BetaParamsE = check_parameters_fall_between_bounds(...
    BetaParamsE,FileContents,FileLineNumbers,distrParamField,...
    betaLogicals,betaParamsLB,betaParamsUB,masterErrId);

end

%% HELPER FUNCTION TO CHECK GAMMA PARAMS ARE POSITIVE
function GammaParamsE = check_gamma_parameters_are_positive(...
    GammaParamsE,FileContents,FileLineNumbers,distrParamField,...
    gammaOrInvGammaLogicals,masterErrId)
% This helper validates that gamma params are positive.
%
% INPUTS:
%   -> GammaParamsE: exception to add causes to
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> distrParamField: field name of the parameter
%   -> gammaOrInvGammaLogicals: logicals for the distribution being checked
%   -> masterErrId: exception identifier
%
% OUTPUTS:
%   -> GammaParamsE: updated exception

%% DEFINE BOUNDS OF PARAMETERS
gammaParamsLB = 0;
gammaParamsUB = inf;

%% CALL HELPER FUNCTION TO CHECK
GammaParamsE = check_parameters_fall_between_bounds(...
    GammaParamsE,FileContents,FileLineNumbers,distrParamField,...
    gammaOrInvGammaLogicals,gammaParamsLB,gammaParamsUB,masterErrId);

end

%% HELPER FUNCTION TO CHECK PARAMETERS FALL BETWEEN BOUNDS
function DistrParamsE = check_parameters_fall_between_bounds(...
    DistrParamsE,FileContents,FileLineNumbers,distrParamField,...
    distrLogicals,lb,ub,masterErrId)
% This helper validates that gamma params are positive.
%
% INPUTS:
%   -> DistrParamsE: exception to add causes to
%   -> FileContents: structure containing all the information in the model
%      file deconstructed into its constituent parts
%   -> FileLineNumbers: structure (with the same fields as the above) 
%      containing the line numbers in the file from which the information
%      was taken
%   -> distrParamField: field name of the parameter
%   -> distrLogicals: logicals for the distribution being checked
%   -> lb: lower bound
%   -> ub: upper bound
%   -> masterErrId: exception identifier
%
% OUTPUTS:
%   -> DistrParamsE: updated exception

%% UNPACK INPUT
allDistrParamStrs = FileContents.(distrParamField);
allDistrParamLineNumbers = FileLineNumbers.(distrParamField);

%% EXTRACT RELEVANT PARAMETERS GIVEN DISTRIBUTION BEING CHECKED
distrParamStrs = allDistrParamStrs(distrLogicals);
distrParamLineNumbers = allDistrParamLineNumbers(distrLogicals);

%% CONVERT DATA TYPES
distParams = convert_column_string_array_to_numeric_equivalent(...
    distrParamStrs);
distrParamLineNumberStrs = ...
    convert_numeric_column_vector_to_string_equivalent(...
    distrParamLineNumbers);

%% CHECK FOR INVALID PAPARMS
badParamLogicals = (distParams<lb|distParams>ub);
if any(badParamLogicals)
    ParamE = generate_MAPS_exception_and_add_causes_from_list(...
        masterErrId,distrParamLineNumberStrs,badParamLogicals);
    DistrParamsE = addCause(DistrParamsE,ParamE);
end

end