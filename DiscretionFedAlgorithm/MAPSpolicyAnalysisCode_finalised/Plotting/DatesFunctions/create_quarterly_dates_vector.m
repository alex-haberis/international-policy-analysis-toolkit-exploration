function [dateStrs,dateNums] = create_quarterly_dates_vector(...
    startDate,endDate)
% This function creates a cell array of date strings and a vector of date
% numbers between two dates.
%
% INPUTS:
%   -> startDate: start date in 'QQ-YYYY' format.
%   -> endDate: end date in 'QQ-YYYY' format.
%
% OUTPUTS:
%   -> pastDateStrs: cell array of date strings.
%   -> pastDateNums: vector of date nums corresponding to matlab convention
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% EXTRACT START AND END DATE INFO
[~,startYear] = split_date_string(startDate);
[~,endYear] = split_date_string(endDate);

%% CONSTRUCT DATE STRING INFO
nYears = endYear-startYear+1;
dateStrs = cell(4*nYears,1);
quarters = {'Q1-';'Q2-';'Q3-';'Q4-'};
rowStep = 0;
for iYear = 1:nYears
    iDateYear = startYear+iYear-1;
    iYearStr = num2str(iDateYear);
    iYearDates = append_strings(quarters,iYearStr);
    rows = 1+rowStep:4+rowStep;
    dateStrs(rows,1) = iYearDates;
    rowStep = rowStep+4;
end
dateInd = lookup_index_numbers_in_string_array(...
    dateStrs,{startDate;endDate});
dateStrs = dateStrs(dateInd(1,1):dateInd(2,1),1);

%% CONSTRUCT MATLAB FORMAT DATE NUMERICS
dateNums = datenum(dateStrs,'QQ-YYYY');

end