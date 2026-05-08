function [PlotInputs,DisplayOptions] = create_plot_options_structures(...
    plotOptionsFileName,formatOptionsFileName)
% This function creates the two input options structures required to plot a
% simulation panel figure. Not all the options needed to produce the
% figures need to be included in the input files; where options aren't
% included, their defaults will be selected.
%
% INPUTS:
%   -> plotOptionsFileName: file name (including directory extension) of 
%   the file where the plotting input options are saved.
%   -> plotOptionsFileName: file name (including directory extension) of 
%   the file where the figure format options are saved.
%
% OUTPUTS:
%   -> PlotInputs: a structure with the following fields.
%       - varsToPlot: cell array of mnems of variables to plot.
%       - PlotHorizon: a structure with the following fields
%               - wholeSample: logical to say whether the whole sample is
%                   being plotted or not.
%               - datedData: whether the data 
%               > If the data are dated, then these fields are included:
%               - constraintDate: the date of the constraint quarter in the
%                   date format 'QQ-YYYY'
%               - plotStartDate: the start date of data to be plotted, in
%                   'QQ-YYYY' format.
%               - plotEndDate: the end date of data to be plotted, in
%                   'QQ-YYYY' format.
%               > If the data are not dated, these fields are included:
%               - nPastDataQtrs: number of past data quarters to be
%                   plotted.
%               - nForecastDataQtrs: number of forecast data quarters to be
%                   plotted.
%       - titleNamesOption: option for the names in panel figure sub-plots.
%               Either 'useNames' or 'userInput'.
%               If 'userInput' is selected, it will also include the user-
%               inputted sub-plot titles as a cell array of strings.
%       - legendNamesOption: option for the legend entries.
%               Either 'useNames' or 'userInput'.
%               If 'userInput' is selected, it will also include the user-
%               inputted legend entries as a cell array of strings.
%       - yLabels: labels for the y-axis on each sub-plot. Needs to be an
%               equal number of y-axis labels as variables being plotted.
%       - plotBaseline: logical governing whether the baseline is to be
%               included in the plots.
%       - SavePlot: structure with information about whether the plots are
%               to be saved or not, with the following possible fields:
%                   - plotFolder: folder whether figures will get saved.
%                   - plotFileName: file name for saved figure.
%                   - saveToEPS: logical governing whether to save to *.eps
%                   - saveToEMF: logical governing whether to save to *.emf
%                   - paperUnits: 'centimeters' or 'inches'
%                   - paperDimensions: 1 x 2 vector 
%
%   -> DisplayOptions: structure with display formatting options for
%           panel figure. Includes the following fields:
%       - LineOptions: stucture with the following info:
%             - LineWidth: cell array with numerical values for line width.
%             - LineStyle: cell array with matlab symbols for line styles.
%             - color (not necessary): colour codes. This isn't necessary
%                   fot the plotting code to run.
%       - TitleOptions: stucture with the following info:
%           - FontName: name of font being used; default is Calibri.
%           - FontSize: name point.
%           - FontWeight: default is bold.
%           - textInterpreter: either 'none' or 'Latex'.
%       - AxesOptions: stucture with the following info for tick-mark
%               labels:
%           - FontName: name of font being used; default is Calibri.
%           - FontSize: name point.
%           - FontWeight: default is bold.
%       - xAxisDateOptions: structure with the following field:
%           - format: default is 'YYYY'.
%       - LegendOptions: stucture with the following info:
%           - legendLayout: Legends can be included as part of a sub-plot,
%               or as a sub-plot in their own right.
%               legendLayout = 'Standalone' if the legend is included as a
%               separated subplot.
%               legendLayout = 'First' when the legend appears in the first
%               subplot.
%               legendLayout = 'Last' when the legend appears in the last
%               subplot.
%           - legendPos: where the legend appears in the sub-plot, e.g.
%               consistent with usual matlab commands, 'Best', 'North', etc
%           - FontName: name of font being used; default is Calibri.
%           - FontSize: name point.
%           - FontWeight: default is bold.
%       - yLabelsOptions: stucture with the following info:
%           - FontName: name of font being used; default is Calibri.
%           - FontSize: name point.
%           - FontWeight: default is bold.
%           - textInterpreter: either 'none' or 'Latex'.
%       - VerticalLineOptions: structure with the following info
%           - includeVerticalLineAtForecastStart: logical
%           -  forecastLinePos: a datenum if the above logical is true.
%       - SubPlotOptions: structure with the following info:
%           - userSpecified: logical, true if user has chosen the
%               dimensions of the sub-plot grid.
%           - nRows: user specified number of rows on the sub-plot grid.
%           - nCols: user specified number of cols on the sub-plot grid.
%       - axisIncludesZero: logical (miscellaneous).
%       - convertSmallNumbersToZero: logical (miscellaneous).
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% PLOT INPUTS SCRIPT
run(plotOptionsFileName);

%% VARIABLES TO PLOT
PlotInputs.varsToPlot           = varsToPlot;

%% CREATE PLOT HORIZON INFO
if PlotHorizon.wholeSample
    PlotInputs.PlotHorizon.wholeSample = true;
    if PlotHorizon.datedData
        PlotInputs.PlotHorizon.constraintDate = PlotHorizon.constraintDate;
        PlotInputs.PlotHorizon.datedData = true;
    else
        PlotInputs.PlotHorizon.datedData = false;
    end
else
    PlotInputs.PlotHorizon.wholeSample = false;
    if PlotHorizon.datedData
       PlotInputs.PlotHorizon.constraintDate = PlotHorizon.constraintDate;
       PlotInputs.PlotHorizon.datedData = true;
        PlotInputs.PlotHorizon.plotStartDate	= PlotHorizon.plotStartDate;
        PlotInputs.PlotHorizon.plotEndDate      = PlotHorizon.plotEndDate;
    else
        PlotInputs.PlotHorizon.datedData = false;
        PlotInputs.PlotHorizon.nPastDataQtrs	...
            = PlotHorizon.nPastDataQtrs;
        PlotInputs.PlotHorizon.nForecastDataQtrs ...
            = PlotHorizon.nForecastDataQtrs;
    end
end

%% CREATE TITLES INFO
if exist('titleNamesOption','var')
    PlotInputs.titleNamesOption     = titleNamesOption;
    if strcmp(PlotInputs.titleNamesOption,'userInput')
       PlotInputs.inputTitles = inputTitles; 
    end
end

%% CREATE LEGEND INFO
if  exist('legendNamesOption','var')
    PlotInputs.legendNamesOption    = legendNamesOption;
    if strcmp(PlotInputs.legendNamesOption,'userInput')
        PlotInputs.inputLegend = inputLegend;
    end
end

%% CREATE Y-AXIS INFO
if exist('yLabels','var')
    nYlabels = size(yLabels,1);
    nVarsToPlot = size(varsToPlot,1);
    if ~(nYlabels==nVarsToPlot)
        error(['The number of y-axis labels needs to be the same as ',...
            'the number of variables being plotted. You have ',...
            num2str(nVarsToPlot),' variables to plot and ',...
            num2str(nYlabels),' y-axis labels.'])
    end
    PlotInputs.yLabels              = yLabels;
end

%% CREATE BASELINE INFO
if exist('plotBaseline','var')
    PlotInputs.plotBaseline = plotBaseline;
else
    PlotInputs.plotBaseline = false;
end

%% CREATE SAVE INFO
if exist('SavePlot','var')
    PlotInputs.SavePlot.plotFileName = SavePlot.plotFileName;
    saveFormatErrorMsg = ['To save plots, it is necessary to specify ',...
        'the file the plots are to be saved as - either ''eps'' or ',...
        '''emf''.'];
    % SAVE TO SPECIFIED FORMAT INFO
    if isfield(SavePlot,'saveFormat')
        saveToEPS = any(ismember(SavePlot.saveFormat,'eps'));
        saveToEMF = any(ismember(SavePlot.saveFormat,'emf'));
        if saveToEPS || saveToEMF
            % SAVE TO EPS INFO
            if saveToEPS
                PlotInputs.SavePlot.saveToEPS = true;
            else
                PlotInputs.SavePlot.saveToEPS = false;
            end
            % SAVE TO EMF INFO
            if saveToEMF
                PlotInputs.SavePlot.saveToEMF = true;
            else
                PlotInputs.SavePlot.saveToEMF = false;
            end
        else
            error(saveFormatErrorMsg)
        end
    else
        error(saveFormatErrorMsg)
    end
    % PAPER UNITS INFO
    if isfield(SavePlot,'paperUnits')
        PlotInputs.SavePlot.paperUnits = SavePlot.paperUnits;
    else
        PlotInputs.SavePlot.paperUnits = 'centimeters';
    end
    % PAPER DIMENSIONS INFO
    if isfield(SavePlot,'paperDimensions')
        PlotInputs.SavePlot.paperDimensions = SavePlot.paperDimensions;
    else
        PlotInputs.SavePlot.paperDimensions = [72,60];
    end
end

%% GET DEFAULT DISPLAY OPTIONS
DefaultDisplayOptions = get_policy_analysis_default_chart_options_config;

%% OPTIONS FIELDS
AxesOptionsTypes        = fields(...
    DefaultDisplayOptions.AxesDefaultOptions);
yLabelsOptionsTypes     = fields(...
    DefaultDisplayOptions.yLabelsDefaultOptions);
TitleOptionsTypes       = fields(...
    DefaultDisplayOptions.TitleDefaultOptions);
LegendOptionsTypes      = fields(...
    DefaultDisplayOptions.LegendDefaultOptions);
LineOptionsTypes        = fields(...
    DefaultDisplayOptions.LineDefaultOptions);
VerticalLineOptionsTypes= fields(...
    DefaultDisplayOptions.VerticalLineDefaultOptions);
SubPlotOptionsTypes     = fields(...
    DefaultDisplayOptions.SubPlotDefaultOptions);

%% LOAD FORMAT INPUTS IF ENTERED
if nargin==2
    run(formatOptionsFileName)
end

%% UPDATE X-AXIS DATES FORMAT OPTIONS FOR DATED DATA
if PlotHorizon.datedData
    xAxisDateOptionsTypes   = fields(...
        DefaultDisplayOptions.xAxisDateDefaultOptions);
    if exist('xAxisDateOptions','var')
        DisplayOptions.xAxisDateOptions = xAxisDateOptions;
    else
        DisplayOptions.xAxisDateOptions = ...
            DefaultDisplayOptions.xAxisDateDefaultOptions;
    end
else
    DefaultDisplayOptions = rmfield(DefaultDisplayOptions,...
        'xAxisDateDefaultOptions');
end

%% UPDATE DISPLAY OPTIONS
figureFeatures = fields(DefaultDisplayOptions);
nFigureFeatures = size(figureFeatures,1);
for iFigureFeature = 1:nFigureFeatures
    defaultFigureFeature = figureFeatures(iFigureFeature,1);
    [splitString,~] = regexp(defaultFigureFeature,'Default','split');
    figureFeature = [splitString{:}{1,1},splitString{:}{1,2}];
    if exist(figureFeature,'var')
        OptionStruct = eval(figureFeature);
        figFeatOptionTypes = eval([figureFeature,'Types']);
        nOptions = size(figFeatOptionTypes,1);
        for iOption = 1:nOptions
            figFeatOptionType = figFeatOptionTypes(iOption,1);
            iOptionType = char(figFeatOptionType);
            if isfield(OptionStruct,figFeatOptionType)
                option = OptionStruct.(iOptionType);
                DisplayOptions.(figureFeature).(iOptionType) = option;
            else
                defaultFigFeatFieldName  = char(defaultFigureFeature);
                figFeatOptionFieldName = char(figFeatOptionType);
                DisplayOptions.(figureFeature).(iOptionType) = ...
                    DefaultDisplayOptions.(...
                    defaultFigFeatFieldName).(figFeatOptionFieldName);
            end
        end
    else
         DisplayOptions.(figureFeature) = ...
             DefaultDisplayOptions.(char(defaultFigureFeature));
    end
end

%% UPDATE SUB-PLOT OPTIONS
if strcmpi(DisplayOptions.SubPlotOptions.nRows,'useDefault')...
    && strcmpi(DisplayOptions.SubPlotOptions.nCols,'useDefault')
    DisplayOptions.SubPlotOptions.userSpecified = false;
else
    DisplayOptions.SubPlotOptions.userSpecified = true;
end

%% INCLUDE VERTICAL LINE AT FORECAST START
if DisplayOptions.VerticalLineOptions.includeVerticalLineAtForecastStart
    DisplayOptions.VerticalLineOptions.forecastLinePos = ...
        datenum(PlotInputs.PlotHorizon.constraintDate,'QQ-YYYY');
end

%% MISC OPTIONS
DisplayOptions.axisIncludesZero = true;
DisplayOptions.convertSmallNumbersToZero = true;

end