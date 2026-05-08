function [PolicyAnalysisOutput,figHandle,axisHandles] = ...
    generate_and_save_altenative_policy_projections_results(...
    Model,...
    policyAnalysisInfoFileName,...
    nameBaseOfFoldersForPolicyAnalysis,...
    outputFileName,...
    resultsFolderPath,...
    plotOptionsFileName,...
    chartFormatOptionsFileName)
% This macro runs the alternative policy projections code, constructs a
% folder to save the results and any figures in, and saves them.
%
% INPUTS:
%   -> Model: LSS model structure.
%   -> policyAnalysisInfoFileName: name of the policy analysis *.maps file.
%   -> nameBaseOfFoldersForPolicyAnalysis: name of base folder for results
%       to be saved in.
%   -> outputFileName: file name for output.
%   -> resultsFolderPath: directory where results are to be saved.
%   -> plotOptionsFileName: file name for plotting options.
%   -> chartFormatOptionsFileName (optional): file name for plot format
%       options.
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
%   -> figHandles: vector of figure handles generated within this function
%   -> axisHandles: vector of axis handles generated within this function,
%       corresponding to the entries in dataToChartByRow
%
% DETAILS:
%   -> TBAdded.
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 15/05/2014
% Author(s): Alex Haberis and Francesca Monti 

%% PROJECT UNDER ALTERNATIVE POLICY
PolicyAnalysisOutput = project_under_alternative_policy(Model,...
    policyAnalysisInfoFileName);

%% CREATE PLOT OPTIONS STRUCTURE
if nargin < 7
    [PlotInputs,DisplayOptions] = create_plot_options_structures(...
        plotOptionsFileName);
else
    [PlotInputs,DisplayOptions] = create_plot_options_structures(...
        plotOptionsFileName,chartFormatOptionsFileName); 
end

%% PLOT SIMULATION PANEL FIGURE
[figHandle,axisHandles] = plot_simulation_panel_figure(Model,...
    PolicyAnalysisOutput,PlotInputs,DisplayOptions);

%% GENERATE FOLDER STRUCTURE
[nextDirFullPath,nextDirFiguresFullPath] = ...
    generate_policy_analysis_results_folder_structure(...
    resultsFolderPath,nameBaseOfFoldersForPolicyAnalysis);

%% TRANSFER FILES INPUT FILES INTO NEW FOLDER
try
    copyfile(policyAnalysisInfoFileName,nextDirFullPath);
    copyfile(plotOptionsFileName,nextDirFullPath);
    copyfile(chartFormatOptionsFileName,nextDirFullPath);
catch FileCopyE 
    rmdir(nextDirFullPath,'s');
    rethrow(FileCopyE);
end

%% SAVE MODEL AND OUTPUT
fprintf('Saving model and policy analysis projections\n');
modelFileName = ['ModelFor',outputFileName];
modelFileName = [nextDirFullPath,'\',modelFileName];
outputFileName = [nextDirFullPath,'\',outputFileName];
save(modelFileName,'Model')
save(outputFileName,'PolicyAnalysisOutput')

%% SAVE PLOTS
if isfield(PlotInputs,'SavePlot')
    fprintf('Saving plots\n');
    simulationName = PlotInputs.SavePlot.plotFileName;
    figureFolderName = nextDirFiguresFullPath;
    % SAVE MATLAB FIGURE AS *.FIG
    saveas(figHandle,[figureFolderName,'\',simulationName,'.fig'])
    % PAPER INFO
    set(figHandle,'PaperUnits',PlotInputs.SavePlot.paperUnits);
    width = PlotInputs.SavePlot.paperDimensions(1,1);
    height = PlotInputs.SavePlot.paperDimensions(1,2);
    set(figHandle, 'PaperPosition', [0 0 width height]);
    % SAVE TO EPS
    if PlotInputs.SavePlot.saveToEPS
        fprintf('Saving to *.eps file\n')
        figureName = [simulationName,'.eps'];
        print(figHandle,'-depsc',[figureFolderName '\' figureName]);
    end
    % SAVE TO EMF
    if PlotInputs.SavePlot.saveToEMF
        fprintf('Saving to *.emf file\n')
        figureName = [simulationName,'.emf'];
        print(figHandle,'-dmeta',[figureFolderName '\' figureName]);
    end
end
end