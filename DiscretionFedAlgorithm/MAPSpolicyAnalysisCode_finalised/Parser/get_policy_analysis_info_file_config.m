function policyAnalysisInfoFileConfig = get_policy_analysis_info_file_config()
% This config contains info about the format of estimation info files. 
% In particular, it details the file keyword for each block of the file and 
% the layout of information under each block. It also details whether the
% particular block is compulsory and which of the components of it in the 
% file layout are compulsory.
%
% INPUTS:   
%   -> none
%
% OUTPUTS:  
%   -> estimationInfoFileConfig: a 4-column string cell array detailing the
%      configuration of MAPS linear state space estimation info files
%
% DETAILS:
%   -> The output cell array has as many rows as there are LSS model
%      estimation info file components.
%   -> It has four columns containing the following information:
%       - model file keyword for the object (eg METADATA)
%       - compulsory flag for that object (i.e. 'compulsory', 'optional')
%       - structure of and MAPS names for the info under that object
%       - compulsory flags for each of those bits of info
%
% NOTES:
%   -> See the MAPS user guide for more information on estimation
%
% This version: 10/03/2013
% Author(s): Francesca Monti & Matt Waldron

%% LIST ESTIMATION INFO FILE CONFIGURATION
policyAnalysisInfoFileConfig = {
    'METADATA'                          'compulsory'    'policyAddOnMetadataFields:estimationAddOnMetadataDescriptors'                               'compulsory:compulsory'
    'BASELINE'                          'compulsory'    'baseType:baseSource,baseInput1,baseInput2,baseInput3'                                      'compulsory:compulsory,optional,optional,optional'
    'COMMITMENT'                       'optional'      'ruleName:objFunVariables,objFunWeights,discFactor,policyInstruments,policyShocks,constraintLogicals,constraintValues,constraintMnems'                 'compulsory:compulsory,compulsory,compulsory,compulsory,compulsory,compulsory,optional,optional'
    'EXOGENOUS PATH'                    'optional'      'pathName:pathInfoFileName,policyInstrumentMnem,policyShockMnem,implementation'                      'compulsory:compulsory,compulsory,compulsory,compulsory'
    'OPTIMISATION OPTIONS'              'optional'      'optOptionNames:optOptionVals'                                                              'compulsory:compulsory'
    };

end