function ExogenousPathInfo = ...
    update_policy_instructions_with_exogenous_path(ExogenousPathInfo)
% This function loads the exogenous path and the shock weights from a
% spreadsheet or *.mat file and add it to the ExogenousPathInfo structure.
%
% INPUTS:
%   -> ExogenousPathInfo: nSim x 1 structure array with info about the 
%   path(s) for policy being used in each sim. Each structure in the array
%   has the following fields:
%               -   pathName
%               -   pathInfoFileName
%               -   policyInstrumentMnem
%               -   policyShockMnem
%               -   implementation
%
% OUTPUTS:
%   -> ExogenousPathInfo: nSim x 1 structure array with info about the 
%   path(s) for policy being used in each sim. Each structure in the array
%   has the following fields:
%               -   pathName
%               -   pathInfoFileName
%               -   policyInstrumentMnem
%               -   policyShockMnem
%               -   implementation
%               -   PathInfo: a structure with two fields:
%                                   o   mnem, of policy variable(s).
%                                   o   values, of policy variable(s) on
%                                       fix path.
%               -   ShockInfo: a structure with two fields:
%                                   o   implementation: anticipated or
%                                       unanticipated.
%                                   o   mnem, of shock usage(s).
%                                   o   weights, for shocks.
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% NUMBER OF EXOGENOUS PATHS
nExogPathSims = size(ExogenousPathInfo,1);

%% UPDATE POLICY ANALYSIS STRUCTURE FOR EXOGENOUS PATHS
for iExogPath = 1:nExogPathSims
    polInstMnems = eval(...
        ExogenousPathInfo(iExogPath).policyInstrumentMnem{:});
    polShockMnems = eval(ExogenousPathInfo(iExogPath).policyShockMnem{:});
    fixImplementations = ...
        eval(ExogenousPathInfo(iExogPath).implementation{:});
    nPaths = size(polInstMnems,1);
    PathInfo = struct;
    ShockInfo = struct;
    for iPath = 1:nPaths
        PathInfo(iPath,1).mnem = polInstMnems{iPath,1};
        ShockInfo(iPath,1).implementation = fixImplementations{iPath,1};
        ShockInfo(iPath,1).mnem = polShockMnems{iPath,1};
    end
    pathInfoFileName = ...
        eval(ExogenousPathInfo(iExogPath).pathInfoFileName{:});
    [PathInfo,ShockInfo] = load_exogenous_path_info(pathInfoFileName,...
        PathInfo,ShockInfo);
    ExogenousPathInfo(iExogPath).PathInfo = PathInfo;
    ExogenousPathInfo(iExogPath).ShockInfo = ShockInfo;
end

end

function [PathInfo,ShockInfo] = load_exogenous_path_info(...
    pathInfoFileName,PathInfo,ShockInfo)

%% FIND FILE TYPE
splitFileName = regexp(pathInfoFileName,'[.]','split');
fileType = splitFileName{1,2};

%% NUMBER OF EXOGENOUS PATHS BEING IMPOSED
nPaths = size(PathInfo,1);

%% POLICY INSTRUMENT MNEMS
polInstMnems = cell(nPaths,1);
polShockMnems = cell(nPaths,1);
for iPath = 1:nPaths
    polInstMnems{iPath,1} = PathInfo(iPath).mnem;
    polShockMnems{iPath,1} = ShockInfo(iPath).mnem;
end

%% LOAD EXOGENOUS PATH INFO FROM EXCEL FILE
if strcmp(fileType,'xlsx') || strcmp(fileType,'xls')
    [PathInfo,ShockInfo] = load_exogenous_path_info_from_excel(...
    pathInfoFileName,PathInfo,ShockInfo,polInstMnems,polShockMnems,nPaths);
end

%% LOAD EXOGENOUS PATH INFO FROMFROM *.MAT FILE
if strcmp(fileType,'mat')
    load(pathInfoFileName)
end

end

function [PathInfo,ShockInfo] = load_exogenous_path_info_from_excel(...
    pathInfoFileName,PathInfo,ShockInfo,polInstMnems,polShockMnems,nPaths)

%% LOAD INFO ABOUT TARGET PATHS FOR POLICY VARIABLES
[pathValues,strings] = xlsread(pathInfoFileName,'path');
pathMnems = strings(1,2:end)';
pathValues = pathValues(:,2:end)';

%% VALIDATE SPREADSHEET PATH INPUTS
validate_exogenous_path_spreadsheet_path_var_inputs(...
    polInstMnems,pathMnems,pathValues)

%% UPDATE PATH INFO
for iPath = 1:nPaths
    polInstInd = lookup_index_numbers_in_string_array(...
        pathMnems,polInstMnems{iPath,1});
    PathInfo(iPath).values = pathValues(polInstInd,:);
end

%% LOAD INFO ABOUT SHOCK WEIGHTS
[shockWeights,strings] = xlsread(pathInfoFileName,'shockWeights');
xlsZmnems = strings(1,2:end)';
shockWeights = shockWeights(:,2:end)';

%% VALIDATE SPREADSHEET SHOCK INPUTS
validate_exogenous_path_spreadsheet_shock_inputs(...
    polShockMnems,xlsZmnems,shockWeights)

%% UPDATE SHOCK INFO
for iPath = 1:nPaths
    shockInd = lookup_index_numbers_in_string_array(...
        xlsZmnems,polShockMnems{iPath,1});
    ShockInfo(iPath).weights = shockWeights(shockInd,:);
end

end

function validate_exogenous_path_spreadsheet_path_var_inputs(...
    polInstMnems,pathMnems,pathValues)

%% CHECK CORRECT VARIABLES HAVE BEEN INPUT
correctPathVarsInput = all(ismember(polInstMnems,pathMnems));
if ~correctPathVarsInput
    error([...
        'The VARIABLES entered in the input spreadsheet are ',...
        'incorrect. The variable mnemonics in the input spreadsheet '...
        'must be the same as those in the policy analysis *.maps ',...
        'file.'])
end

%% CHECK ENOUGH PATH VALUES HAVE BEEN ENTERED
nRequiredPaths = size(polInstMnems,1);
nEnteredPaths = size(pathValues,1);
if nRequiredPaths>nEnteredPaths
    error(['Too few exogenous policy paths have been entered. The number ',...
        'of required paths is ',num2str(nRequiredPaths),'; the ',...
        'number that has been entered is ',num2str(nEnteredPaths),'.'])
end

end

function validate_exogenous_path_spreadsheet_shock_inputs(...
    polShockMnems,xlsZmnems,shockWeights)

%% CHECK CORRECT VARIABLES HAVE BEEN INPUT
correctShockVarsInput = all(ismember(polShockMnems,xlsZmnems));
if ~correctShockVarsInput
    error([...
        'The SHOCKS entered in the input spreadsheet are ',...
        'incorrect. The shock mnemonics in the input spreadsheet must ',...
        'be the same as those in the policy analysis *.maps ',...
        'file.'])
end

%% CHECK ENOUGH PATH VALUES HAVE BEEN ENTERED
nRequiredShocks = size(polShockMnems,1);
nEnteredShocks = size(shockWeights,1);
if nRequiredShocks>nEnteredShocks
    error(['Too few shock weights series have been entered. The number',...
        'of required shock weights series is ',num2str(nRequiredShocks),...
        '; the number that has been entered is ',...
        num2str(nEnteredShocks),'.'])
end


end