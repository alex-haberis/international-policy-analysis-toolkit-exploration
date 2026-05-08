function [nextDirFullPath,nextDirFiguresFullPath] = ...
    generate_policy_analysis_results_folder_structure(resultsFolderPath,...
    nameBaseOfFoldersForPolicyAnalysis)
% This function creates directory extensions for the folders where the
% results *.mat files and figures are to be saved.
%
% INPUTS:
%   -> resultsFolderPath: name of results folder.
%   -> nameBaseOfFoldersForPolicyAnalysis: name of sub-folder within
%       results folder.
% OUTPUTS:
%   -> nextDirFullPath: name of full directory extension for results folder.
%   -> nextDirFiguresFullPath: name of full directory extension for 
%       sub-folder within results folder.
%
% DETAILS:
%   -> TBAdded.
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 15/05/2014
% Author(s): Alex Haberis, Francesca Monti, and Matt Waldron


%% FIND LATEST ESTIMATION RUN NUMBER
ResultsFolderInfo = dir(resultsFolderPath);
itemsInResultsFolder = {ResultsFolderInfo.name}';
isItemDirInResultsFolder = [ResultsFolderInfo.isdir]';
dirsInResultsFolder = itemsInResultsFolder(isItemDirInResultsFolder);
matchedDirsCell = regexp(dirsInResultsFolder,...
    [nameBaseOfFoldersForPolicyAnalysis,'\d+'],'match');
isDirMatch = ~cellfun(@(x) isempty(x),matchedDirsCell);
if ~any(isDirMatch)
    nextDirNumberAsStr = '0';
else
    matchedDirs = dirsInResultsFolder(isDirMatch);
    numbersMatchedInMatchedDirs = regexp(matchedDirs,'\d+','match');
    runNumbersToDateAsStrs = [numbersMatchedInMatchedDirs{:}]';
    runNumbersToDate = ...
        convert_column_string_array_to_numeric_equivalent(...
        runNumbersToDateAsStrs);
    nextDirNumber = max(runNumbersToDate)+1;
    nextDirNumberAsStr = num2str(nextDirNumber);
end

%% CREATE ESTIMATION RUN FOLDER NAME/PATH & SET OUTPUT FILE NAME
nextDirName = [nameBaseOfFoldersForPolicyAnalysis,nextDirNumberAsStr];
nextDirFullPath = [resultsFolderPath,nextDirName];
nextDirFiguresFullPath = [nextDirFullPath,'\Figures'];

%% GENERATE NEW DIRECTORY
mkdir(nextDirFullPath);
mkdir(nextDirFiguresFullPath);

end