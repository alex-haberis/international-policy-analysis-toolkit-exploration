function inputsForPolicyAnalysis = parse_policy_analysis_info_file(Model,...
    policyAnalysisInfoFileName)
% This function parses & validates policy analysis info file content.
% It creates one structure of information about the policy analysis options
%
% INPUTS:
%   -> Model: MAPS LSS model
%   -> policyAnalysisInfoFileName: full path string name of the *.maps
%      policy analysis info file name
%
% OUTPUTS:
% -> InputsAndOptions: struture of inputs & options for policy analysis  
%      exercise
%
% DETAILS:
%   -> This parser scans in information from a MAPS LSS model policy
%      analysis info file.
%   -> It then checks that the syntax in the file meets all syntax rules
%      around policy analysis info files.
%   -> If this check is successful, it generates a  structure containing 
%      inputs and options for estimation execution.
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 20/04/2014
% Author(s): Francesca Monti 

%% CHECK INPUT
if nargin ~= 2
    errId = [mfilename,':BadNargin'];
    ME = MException(errId,'This function needs 2 inputs');
    throw(ME)
elseif ~isstruct(Model)
    errId = ['MAPS:',mfilename,':BadInput1'];
    generate_and_throw_MAPS_exception(errId);
elseif ~ischar(policyAnalysisInfoFileName)
    errId = ['MAPS:',mfilename,':BadInput2'];
    generate_and_throw_MAPS_exception(errId);
end

%% CHECK MODEL IS LINEAR STATE SPACE
modelIsLinearStateSpace = unpack_model(Model,{'modelIsLinearStateSpace'});
if ~modelIsLinearStateSpace
    errId = ['MAPS:',mfilename,':BadModelClass'];
    generate_and_throw_MAPS_exception(errId);
end

%% READ POLICY ANALYSIS FILE CONTENTS INTO MATLAB
% Call the generic MAPS model parser to scan the add-on file information
% into MAPS as dictated by the information in the configuration file passed
% as input. This returns three strcutures - one containing the file 
% contents, one containing the keywords used in the file, and one 
% containing the line numbers on which each separate piece of information
% appeared.
policyAnalysisInfoFileConfig = get_policy_analysis_info_file_config;
[FileContents,FileKeywords,FileLineNumbers] = ...
    parse_MAPS_model_text_info(...
    policyAnalysisInfoFileConfig,policyAnalysisInfoFileName);
   
    
%% VALIDATE INFO FILE SYNTAX
% errId = ['MAPS:',mfilename,':InfoFileSyntaxErrors'];
% ModelFileSyntaxE = generate_MAPS_exception(errId,{policyAnalysisInfoFileName});
% check_policy_analysis_info_file_syntax(...
%     FileContents,FileKeywords,FileLineNumbers,ModelFileSyntaxE,Model);
% 
%% CONSTRUCT OUTPUT STRUCTURE
inputsForPolicyAnalysis = struct;
fieldNames = fieldnames(FileContents);
nFileContents = size(fieldNames,1);
iFileContents = 1;

while iFileContents<= nFileContents,
    FirstLayer = regexprep(FileKeywords.(fieldNames{iFileContents}),' ','_');
    
    if strcmpi(deblank(FirstLayer),'metadata')
        % DEAL WITH THE METADATA
        metadataFields = FileContents.(fieldNames{iFileContents});
        metadataDescriptors = FileContents.(fieldNames{iFileContents+1});
        nMetadata = size(metadataFields);
        for iM = 1:nMetadata, 
            inputsForPolicyAnalysis.(deblank(FirstLayer)).(metadataFields{iM}) =...
                metadataDescriptors{iM};
        end
        iFileContents = iFileContents+1;
    elseif strcmpi(deblank(FirstLayer),'optimisation_options')
        % DEAL WITH THE OPTIMISATION OPTIONS
        optNames = FileContents.(fieldNames{iFileContents});
        optVals = FileContents.(fieldNames{iFileContents+1});
        optVals = transform_options_format(optVals);
        nOptions = size(optNames);
        for iOptions = 1:nOptions, 
            inputsForPolicyAnalysis.(deblank(FirstLayer)).(optNames{iOptions}) =...
                optVals{iOptions};
        end
        iFileContents = iFileContents+1;
    else
        % OTHER FIELDS
        valuesToAssign = FileContents.(fieldNames{iFileContents});
        nOther = size(valuesToAssign,1);
        for iOther = 1:nOther,
            inputsForPolicyAnalysis.(deblank(FirstLayer))(iOther,1).(...
                fieldNames{iFileContents})= valuesToAssign(iOther);
        end
    end
    iFileContents = iFileContents+1;
end

end

function optVals = transform_options_format(optVals)
% This subroutine transforms the options to the correct format
% INPUTS:
%   -> OptVals: cell array of options values
%               
% OUTPUTS:
%   -> OptVals: cell array of options values
%
%% IDENTIFY ROWS OF NUMERIC VALUES
numIndex = cellfun('isempty',strfind(optVals,''''));

numVals = optVals(numIndex);
numVals = cellfun(@str2num,numVals);
optVals(numIndex) = num2cell(numVals);

strVals = optVals(~numIndex);
optVals(~numIndex) = regexprep(strVals,'''','');

end
