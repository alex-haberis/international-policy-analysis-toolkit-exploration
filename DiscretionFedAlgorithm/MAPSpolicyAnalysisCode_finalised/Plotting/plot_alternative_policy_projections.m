function [figHandles,axisHandles] = plot_alternative_policy_projections(...
    Model,policyAnalysisOutput,plotOptionsFileName,chartFormatOptionsFileName)

%% CREATE PLOT INPUTS STRUCTURE
[PlotInputs,displayOptions] = create_plot_options_structures(...
    plotOptionsFileName,chartFormatOptionsFileName);

%% PLOT SIMULATION PANEL FIGURE
[figHandles,axisHandles] = plot_simulation_panel_figure(Model,...
    policyAnalysisOutput,PlotInputs,displayOptions);

end