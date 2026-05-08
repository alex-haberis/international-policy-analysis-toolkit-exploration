function [PlotInputs,displayOptions] = create_display_options_structure(...
    plotOptionsFileName,formatOptionsFileName)
% displayOptions = create_display_options_structure(axesAndLegendOptions,...
%     titleOptions,yLabelOptions,lineOptions,xAxisDateFormat,verticalLineOptions)



%% CREATE PLOT INPUTS STRUCTURE
run(plotOptionsFileName);
PlotInputs.varsToPlot           = varsToPlot;
PlotInputs.plotStartDate        = plotStartDate;
PlotInputs.plotEndDate          = plotEndDate;
PlotInputs.constraintDate       = constraintDate;
if exist('titleNamesOption','var')
    PlotInputs.titleNamesOption     = titleNamesOption;
end
if  exist('titleNamesOption','var')
    PlotInputs.legendNamesOption    = legendNamesOption;
end
if exist('yLabels','var')
    PlotInputs.yLabels              = yLabels;
end

%% FORMAT INPUTS
run(formatOptionsFileName)
FormatOptions.yLabelOptions = yLabelOptions;
FormatOptions.titleOptions = titleOptions;
FormatOptions.axesAndLegendOptions = axesAndLegendOptions;
FormatOptions.lineOptions = lineOptions;
FormatOptions.xAxisDateFormat = xAxisDateFormat;
FormatOptions.verticalLineOptions = verticalLineOptions;

%% AXES AND LEGEND OPTIONS
if isfield(FormatOptions,'axesAndLegendOptions')
    if isfield(FormatOptions.axesAndLegendOptions,'FontSize')
        axesOptionsStruct.FontSize = axesAndLegendOptions.FontSize;
    else
    end
    if isfield(FormatOptions.axesAndLegendOptions,'FontName')
        axesOptionsStruct.FontName = axesAndLegendOptions.FontName;
    else
    end
    if isfield(FormatOptions.axesAndLegendOptions,'FontWeight')
        axesOptionsStruct.FontWeight = axesAndLegendOptions.FontWeight;
    else
    end
    displayOptions.axesOptions = axesOptionsStruct;
end

%% TITLE OPTIONS

displayOptions.textInterpreter = titleOptions.textInterpreter;
displayOptions.titleFontSize = titleOptions.FontSize;
displayOptions.titleFontName = titleOptions.FontName;
displayOptions.titleFontWeight = titleOptions.FontWeight;

%% Y-LABEL OPTIONS
displayOptions.yLabelFontSize = yLabelOptions.FontSize;
displayOptions.yLabelFontName = yLabelOptions.FontName;
displayOptions.yLabelFontWeight = yLabelOptions.FontWeight;

%% LINE OPTIONS
lineOptionsStruct.LineWidth = lineOptions.LineWidth;
lineOptionsStruct.LineStyle = lineOptions.LineStyle;
lineOptionsStruct.color = lineOptions.color;
displayOptions.lineOptions = lineOptionsStruct;

%% MISC OPTIONS
displayOptions.axisIncludesZero = true;
displayOptions.convertSmallNumbersToZero = true;

%% X-AXIS DATE FORMAT
displayOptions.xAxisDateFormat = xAxisDateFormat;

%% INCLUDE VERTICAL LINE AT FORECAST START
if verticalLineOptions.includeVerticalLineAtForecastStart
    displayOptions.includeVerticalLine = ...
        datenum(verticalLineOptions.verticalLineDate,'QQ-YYYY');
end


end