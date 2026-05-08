function lineHandles = MAPS_line_chart_AH(dataSeriesToPlot,xAxisLabels,...
    yLabel,titleString,DisplayOptions)
% Generates a 2D line plot for one or more series.
% INPUTS:
%   -> dataSeriesToPlot: nSeries x nDatapoints matrix of lines to plot (ie
%   with time series running row-wise, as is MAPS' convention).
%   -> xAxisLabels (optional): vector of x-axis values, corresponding to
%   rows of dataSeriesToPlot.
%   -> yLabel: label for y-axis.
%   -> titleString (optional): title for the chart
%   -> displayOptions (optional): structure containing name/value pairs
%   configuring the layout of the chart and its content. The structure can
%   also contain substructures for 'axesOptions' and 'lineOptions' which
%   themselves contain name/value pairs. The names must correspond to
%   settable properties on an axes handle or plot handle respectively, and
%   the values will be applied to the axes and line series generated. In
%   the case of displayOptions.lineOptions, the values must be single
%   column cell arrays with the same number of rows as dataSeriesToPlot -
%   the nth value will be applied to the nth line series.
% OUTPUTS:
%   -> lineHandles: column vector of handles to lineseries objects, one
%   handle per line.  
% DETAILS:
%   -> Plots will be generated in the current figure (or a new figure, if
%   no figure exists).
% NOTES:

% This version: 06/12/2013
% Author(s): David Bradnum & Kate Reinold & Alex Haberis

%% ERROR HANDLING
% if nargin < 1
%     errId = ['MAPS:',mfilename,':BadNargin'];
%     generate_and_throw_MAPS_exception(errId,{num2str(nargin)});
% elseif ~is_real_two_dimensional_numeric_matrix(dataSeriesToPlot)
%     errId = ['MAPS:',mfilename,':BadInput1'];
%     generate_and_throw_MAPS_exception(errId);
% elseif nargin >= 2 && ~isempty(xAxisLabels)
%     if ~is_finite_real_numeric_row_vector(xAxisLabels)
%         errId = ['MAPS:',mfilename,':BadInput2'];
%         generate_and_throw_MAPS_exception(errId);
%     elseif numel(xAxisLabels) ~= size(dataSeriesToPlot,2)
%         errId = ['MAPS:',mfilename,':InconsistentXAxisLabelsDim'];
%         generate_and_throw_MAPS_exception(errId);        
%     end
% elseif nargin >= 4 && ~ischar(titleString)
%     errId = ['MAPS:',mfilename,':BadInput3'];
%     generate_and_throw_MAPS_exception(errId);
% elseif nargin >= 5 && ~isstruct(displayOptions) 
%     errId = ['MAPS:',mfilename,':BadInput4'];
%     generate_and_throw_MAPS_exception(errId); 
% end

%% HANDLE OPTIONAL INPUTS    
if nargin < 4
    DisplayOptions = struct;
end
if nargin < 3
    titleString = '';
end
if nargin < 2 || isempty(xAxisLabels)
    xAxisLabels = 1:size(dataSeriesToPlot,2);
end

%% GENERATE PLOT 
lineHandles = plot(xAxisLabels,dataSeriesToPlot');

%% DISPLAY TITLE
if ~isempty(titleString)
    title(titleString,...
        'interpreter',  DisplayOptions.TitleOptions.textInterpreter,...
        'FontSize',     DisplayOptions.TitleOptions.FontSize,...
        'FontName',     DisplayOptions.TitleOptions.FontName,...
        'FontWeight',   DisplayOptions.TitleOptions.FontWeight);
end

%% DISPLAY Y AXIS LABEL
% This bit is just a copy of above, obviously not necessarily the best way
% to do this!
if ~isempty(yLabel)
    ylabel(yLabel,...
        'interpreter',  DisplayOptions.yLabelsOptions.textInterpreter,...
        'FontSize',     DisplayOptions.yLabelsOptions.FontSize,...
        'FontName',     DisplayOptions.yLabelsOptions.FontName,...
        'FontWeight',   DisplayOptions.yLabelsOptions.FontWeight);
end

%% APPLY DISPLAY OPTIONS
% Check for axis options and, if found, position so it's applied last (since
% other options over-write 'axis tight').
optionNames = fieldnames(DisplayOptions);
axisOptions = ismember(optionNames,'axis');
if any(axisOptions)
    optionNames = [optionNames(~axisOptions); optionNames(axisOptions)];
end

nOptions = size(optionNames);
for iOption = 1:nOptions
    iOptionName = optionNames{iOption};
    iOptionValue = DisplayOptions.(iOptionName);
    if ~isempty(iOptionValue)
        switch iOptionName
            case 'LineOptions'
                apply_line_options(iOptionValue, lineHandles);
            case 'TitleOptions'
                % Do nothing; these options are already handled elsewhere
            case 'AxesOptions'
                apply_axes_options(iOptionValue,gca);
            case 'xAxisDateOptions'
                iOptionValue = iOptionValue.format;
                datetick('x',iOptionValue);
            case 'LegendOptions'
                % Do nothing; these options are already handled elsewhere
            case 'yLabelsOptions'
                % Do nothing; these options are already handled elsewhere
            case 'VerticalLineOptions'
                if iOptionValue.includeVerticalLineAtForecastStart
                    iOptionValue = iOptionValue.forecastLinePos;
                    apply_vertical_line_to_figure...
                        (xAxisLabels,iOptionValue,false,gca);
                end
            case 'SubPlotOptions'
                % Do nothing; these options are already handled elsewhere
            case 'axisIncludesZero'
                force_axis_to_include_zero(gca,'y');
            case 'convertSmallNumbersToZero'
                threshold = 1E-6;
                underThresholdIndices = abs(dataSeriesToPlot)<threshold;
                dataSeriesToPlot(underThresholdIndices) = 0;
            case 'axis'
                axis(iOptionValue);
            otherwise
                errId = ['MAPS:',mfilename,':UnknownDisplayOptionName'];
                generate_and_throw_MAPS_exception(errId,{iOptionName});
        end
    end
end
end