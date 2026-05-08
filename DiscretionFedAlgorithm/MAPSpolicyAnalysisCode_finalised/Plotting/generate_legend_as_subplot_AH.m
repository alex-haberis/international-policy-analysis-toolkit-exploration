function generate_legend_as_subplot_AH(...
    nChartRows, nChartCols, plotNumber, legendEntries,LegendOptions)
% Displays a legend with the specified text entries as if it were a subplot
% INPUTS:
%   -> nChartRows: number of rows of subplots to show per figure
%   -> nChartCols: number of columns on subplots to show per figure
%   -> plotNumber: index number of the subplot in which to display the
%   legend (counted across rows then columns, consistently with the
%   behaviour of the 'subplot' function).
%   -> legendEntries: single column cell array containing entries to
%   display in the generated legend.
% OUTPUTS: None
% DETAILS:
%   -> 
% NOTES:
%   -> 
% This version: 04-Feb-2013
% Author(s): David Bradnum

%% ERROR HANDLING
if nargin < 4
    errId = ['MAPS:',mfilename,':BadNargin'];
    generate_and_throw_MAPS_exception(errId,{num2str(nargin)});
elseif ~is_positive_real_integer(nChartRows)
    errId = ['MAPS:',mfilename,':BadInput1'];
    generate_and_throw_MAPS_exception(errId);
elseif ~is_positive_real_integer(nChartCols)
    errId = ['MAPS:',mfilename,':BadInput2'];
    generate_and_throw_MAPS_exception(errId);
elseif ~is_positive_real_integer(plotNumber)
    errId = ['MAPS:',mfilename,':BadInput3'];
    generate_and_throw_MAPS_exception(errId);
elseif ~is_string_or_vector_cell_string_array(legendEntries) || ...
        isempty(legendEntries)
    errId = ['MAPS:',mfilename,':BadInput4'];
    generate_and_throw_MAPS_exception(errId);
elseif plotNumber > nChartCols * nChartRows
    errId = ['MAPS:',mfilename,':InconsistentPlotNumber'];
    generate_and_throw_MAPS_exception(errId);
end    

%% GENERATE LEGEND
legendHandle = legend(legendEntries);
set(legendHandle,'Box','Off');
set(legendHandle,'FontName',LegendOptions.FontName);
set(legendHandle,'FontSize',LegendOptions.FontSize);
set(legendHandle,'FontWeight',LegendOptions.FontWeight);

%Check for the (unlikely) case where the latest plot contains no lines, and
%therefore the call to 'legend' may not return a handle.
if  isempty(legendHandle)
    return;
end

%% GENERATE SUBPLOT AND INSERT LEGEND
% First, generate a subplot, and then make the resulting axes invisible
axesHandle = subplot(nChartRows, nChartCols, plotNumber);
set(axesHandle, 'Visible', 'off');

% Now get the position of the new axes, and use them to set the position of
% the generated legend.
posAxes = get(axesHandle, 'Position');
posLegend = get(legendHandle, 'Position');
set(legendHandle, 'Position', ...
                  [posAxes(1), posAxes(2), posLegend(3), posLegend(4)]);
end