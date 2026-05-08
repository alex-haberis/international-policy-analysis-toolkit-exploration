function [yaxisMax,yaxisMin] = find_yaxis_limits_for_OPP_report(...
    plottedLines)

% Find max and min
maxVal = max(max(plottedLines));
minVal = min(min(plottedLines));

% Round to nearest 0.5pp and add 0.5pp
maxValRounded = ceil(maxVal*2)/2;
minValRounded = floor(minVal*2)/2;

yaxisMax = maxValRounded+0.25;
yaxisMin = minValRounded-0.25;

end