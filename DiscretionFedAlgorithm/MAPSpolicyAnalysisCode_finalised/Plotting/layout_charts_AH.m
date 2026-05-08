function [figHandles,axisHandles] = layout_charts_AH(...
    dataToChartByRow,sharedData,dataPlotHandle,nChartRows,nChartCols,...
    figureNameBase,legendLayout,legendLocation,legendData,LegendOptions)
% Generate a series of consistently formatted charts by executing a 
% specified function handle multiple times for differing data. Arranges the
% output across multiple figures, each of which shows m rows x n columns of
% subplots.
% INPUTS:
%   -> dataToChartByRow: cell array of data to be plotted. Each row 
%   will be passed in to dataPlotHandle in turn, breaking out each cell as
%   a separate input. The output from the handle will be shown on a
%   separate subplot.
%   -> sharedData: either a single input, or a single-row cell array
%   containing additional information to be used in generating charts, but
%   which does not vary by chart. 
%   (This is useful for passing in configuration switches etc). Each cell
%   will be passed to dataPlotHandle as a separate input.
%   -> dataPlotHandle: function handle (or string function name) to be
%   executed per chart. Function should take precisely two arguments,
%   corresponding to a single row of dataToChartByRow, and sharedData.
%   -> nChartRows: number of rows of subplots to show per figure
%   -> nChartCols: number of columns on subplots to show per figure
%   -> figureNameBase (optional): string to display in title of each figure
%   -> legendLayout (optional): configuration string controlling the
%   display of legends for subplots. Choose from the following options:
%       'None' - no legends displayed anywhere;
%       'All' - legend displayed within every subplot, in legendPosition;
%       'First' - legend displayed within first subplot only, per figure;
%       'Last' - legend displayed within last subplot only, per figure;
%       'Standalone' - standalone legend displayed as the final subplot of 
%                      each figure (ie not as part of a chart).
%       'Generated' - left exactly as generated (or not) by dataPlotHandle
%   -> legendLocation (optional): string controlling the position of the
%   legend/s displayed; this should be any of the valid 'location' strings
%   accepted by the Matlab legend function. (eg North; SouthWest;
%   EaseOutside; Best; etc)
%   -> legendData (optional): information to be displayed
%   in legends; either a column cell array of strings to be replicated per
%   chart, according to the legendLayout option; or a single column cell
%   array with the nth cell containing the column cell array of strings to
%   use as the legend in the nth chart. In the latter case, the number of
%   rows in the outer cell array must match the number of rows in
%   dataToChartByRow. This input is only required if the legendLayout
%   option is 'Standalone', or if dataPlotHandle function does not
%   automatically add legends based on dataToChartByRow.
% OUTPUTS:
%   -> figHandles: vector of figure handles generated within this function
%   -> axisHandles: vector of axis handles generated within this function,
%   corresponding to the entries in dataToChartByRow
% DETAILS:
%   -> 
% NOTES:
%   -> Note that generating multiple figures is a memory-hungry process.
%   Depending on the spec of the underlying hardware, it is possible that
%   this function could cause MATLAB to crash with an out-of-memory error,
%   in some cases for only modest numbers of charts (c. 25). 

% This version: 17/12/2012
% Author(s): David Bradnum

%% ERROR HANDLING
if nargin < 5
    errId = ['MAPS:',mfilename,':BadNargin'];
    generate_and_throw_MAPS_exception(errId,{num2str(nargin)});
elseif ~is_two_dimensional_cell_array(dataToChartByRow)
    errId = ['MAPS:',mfilename,':BadInput1'];
    generate_and_throw_MAPS_exception(errId);
elseif ~isempty(sharedData) && iscell(sharedData) && ...
       ~is_row_cell_array(sharedData)
    errId = ['MAPS:',mfilename,':BadInput2'];
    generate_and_throw_MAPS_exception(errId);
elseif ~is_positive_real_integer(nChartRows)
    errId = ['MAPS:',mfilename,':BadInput4'];
    generate_and_throw_MAPS_exception(errId);
elseif ~is_positive_real_integer(nChartCols)
    errId = ['MAPS:',mfilename,':BadInput5'];
    generate_and_throw_MAPS_exception(errId);
elseif nargin >= 6 && ~ischar(figureNameBase)
    errId = ['MAPS:',mfilename,':BadInput6'];
    generate_and_throw_MAPS_exception(errId);
elseif nargin >= 7 && ~ischar(legendLayout) 
    errId = ['MAPS:',mfilename,':BadInput7'];
    generate_and_throw_MAPS_exception(errId);
elseif nargin >= 8 && ~ischar(legendLocation)
    errId = ['MAPS:',mfilename,':BadInput8'];
    generate_and_throw_MAPS_exception(errId);
elseif nargin >= 9 && ~is_column_cell_array(legendData)
    errId = ['MAPS:',mfilename,':BadInput9'];
    generate_and_throw_MAPS_exception(errId);
end
 
%% HANDLE OPTIONAL & VARIABLE TYPE INPUTS
if nargin < 9
    legendData = cell(0,1);
end
if nargin < 8
    legendLocation = 'NorthEast';
end
if nargin < 7
    legendLayout = 'Generated';
end
if nargin < 6
    figureNameBase = 'Figure';
end

% Attempt to create a function handle if we've been given a string; check
% that the file exists first.
if ischar(dataPlotHandle) && exist(dataPlotHandle,'file') == 2
    dataPlotHandle = str2func(dataPlotHandle);
elseif ~isa(dataPlotHandle,'function_handle')
    errId = ['MAPS:',mfilename,':NonExistentDataPlotFunc'];
    generate_and_throw_MAPS_exception(errId,{num2str(nargin)});
end

% Work out how many rows of data we have to plot.
nDataItemsToPlot = size(dataToChartByRow,1);

% Validate variable size legendData input.
if is_column_cell_string_array(legendData)
    sharedLegend = true;
else
    sharedLegend = false;
    nLegends = size(legendData,1);
    if nLegends ~= nDataItemsToPlot
        errId = ['MAPS:',mfilename,':BadInput9'];
        generate_and_throw_MAPS_exception(errId);
    end
    for iLegend = 1:nLegends
        if ~is_column_cell_string_array(legendData{iLegend,1})
            errId = ['MAPS:',mfilename,':BadInput9'];
            generate_and_throw_MAPS_exception(errId);            
        end
    end
end

%% CONVERT SHARED DATA INTO CELL IF REQUIRED.
if ~iscell(sharedData) && ~isempty(sharedData)
    sharedData = {sharedData};
end

%% TODO: MAKE CHART PADDING & MARGIN OPTIONAL INPUTS, AND PASS TO subaxis?

%% INITIALISATION: WORK OUT NUMBER OF FIGURES REQUIRED
nChartsPerFigure = nChartCols * nChartRows;

% If we're going to show a shared legend, then we'll need one of our
% subplots to put it in.
if strcmp(legendLayout,'Standalone')
    nChartsPerFigure = nChartsPerFigure - 1;
end
nFigures = ceil(nDataItemsToPlot/nChartsPerFigure);

figHandles = zeros(nFigures,1);
axisHandles = zeros(nDataItemsToPlot,1);
nChartsOnFinalFigure = mod(nDataItemsToPlot,nChartsPerFigure);
axisHandleCount = 1;

%% GENERATE FIGURES AND CALL FUNCTION HANDLE TO POPULATE SUBPLOTS
for iFig = 1:nFigures,
    % Set figure size to 100px less than full screen res in both dimensions    
    % TODO: Make this an option?
    scrSize = get(0,'ScreenSize');
    scrWidth = scrSize(3);
    scrHeight = scrSize(4);
    padding = 100;
    
    % NB: Figure position is specified as [left bottom width height]
    position = [padding padding scrWidth-padding scrHeight-padding];
    
    % Generate figure in desired position, add handle to output vector, and
    % set its name
    figHandles(iFig) = figure('OuterPosition',position,...
                              'renderer','opengl');
                          
    set(figHandles(iFig),'Name',[figureNameBase ' (' num2str(iFig) ')']);
    
    % Work out how many charts we're laying out on this figure
    if iFig == nFigures && nChartsOnFinalFigure ~=0
        nCharts = nChartsOnFinalFigure;
    else
        nCharts = nChartsPerFigure;
    end
    
    haveLegendData = ~isempty(legendData);

    % Now generate the subplots, calling the function handle for each,
    % and adding the resulting axis handle to the output vector.
    for iChart = 1:nCharts,
        iDataItem = dataToChartByRow((iFig-1)*nChartsPerFigure + iChart,:);
        
        % Use subaxis rather than subplot, since we can eliminate much of
        % the superfluous whitespace around the plots by using appropriate
        % padding and margin settings.
        ah = subaxis(nChartRows,nChartCols,iChart,...
                    'Padding', 0.015, 'Margin', 0.04, 'Spacing', 0.025);                
        
        % Invoke the plot handle to write into the newly created axes
        if ~isempty(sharedData)
            dataPlotHandle(iDataItem{:},sharedData{:});
        else
            dataPlotHandle(iDataItem{:});
        end
        
        % If the legendLayout is 'Generated' (the default), then we
        % don't touch legends at all in this function
        leaveLegendAsGenerated = strcmp(legendLayout,'Generated');
        if ~leaveLegendAsGenerated        
            % Work out whether we should be showing a legend on
            % these axes or not.
            showLegend = false;
            if strcmp(legendLayout,'All') || ...
                    (strcmp(legendLayout,'First') && iChart == 1) || ...
                    (strcmp(legendLayout,'Last') && iChart == nCharts)
                showLegend = true;
            end
            
            % Work out what our legend entries are for this subplot
            % if legendData is a single column cell array, then use this;
            % otherwise use the nth cell; n = axisHandleCount
            legendDataToUse = cell(0,1);            
            if haveLegendData
                if ~sharedLegend
                    legendDataToUse = legendData{axisHandleCount,1};
                else
                    legendDataToUse = legendData;
                end
            end

            % Also work out whether the dataPlotHandle has generated a
            % legend for the current axes; this call will either return a
            % handle to the legend if it exists, or null.
            currentLegendHandle = legend(ah);

            % Finally, do the legend layout processing. 
            if showLegend
                if haveLegendData
                    % Remove any existing legend, and generate our own
                    legend(ah,'off');
                    legend(ah,legendDataToUse,'Location',legendLocation,'boxoff');
                    
                elseif ~isempty(currentLegendHandle)
                    % Have no information about legend entries, but need to
                    % move existing legend to desired location 
                    set(currentLegendHandle,'Location',legendLocation);
                else
                    % Have no legend data and func handle hasn't produced a
                    % legend; nothing we can do.
                end
            elseif ~isempty(currentLegendHandle)
                % Function handle has generated a legend, but it should be
                % hidden, based on the legendLayout passed in to us.
                legend(ah,'off');
            end
        end
        
        axisHandles(axisHandleCount) = ah;
        axisHandleCount = axisHandleCount + 1;
    end
    
    % Finally add legend as a subplot, if required.
    if strcmp(legendLayout,'Standalone') && sharedLegend
        generate_legend_as_subplot_AH(...
            nChartRows,nChartCols,iChart + 1,legendData,LegendOptions);
    end
    
    %TODO: Consider whether we can monitor memory availability as we
    %iterate over charts, and catch likely out-of-memory conditions before
    %they occur and cause a crash.
end
drawnow;

end