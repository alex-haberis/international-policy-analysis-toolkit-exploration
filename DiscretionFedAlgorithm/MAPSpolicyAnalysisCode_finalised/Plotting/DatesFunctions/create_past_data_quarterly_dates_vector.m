function [pastDateStrs,pastDateNums]= ...
    create_past_data_quarterly_dates_vector(T,constraintQtr,constraintYear)
% This function creates a cell array of date strings and a vector of date
% numbers by counting backwards T quarters from a given date - i.e. the
% constraint.
%
% INPUTS:
%   -> T: number of dates to be included in cell array and date vector.
%   -> constraintQtr: the quarter of the end date.
%   -> constraintYear: the year of the end date.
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

%% WORK OUT DATE OF PAST DATA FIRST PERIOD 
nPastYears = floor(T/4);
nPastRemainderQuarters = (T/4-nPastYears)*4;
moreRemainderQtrsThanConstraintQtrs = (nPastRemainderQuarters>constraintQtr);
constraintQtrIs4 = constraintQtr==4;
integerPastYears = (ceil(T/4) == floor(T/4));
if constraintQtrIs4 && integerPastYears
    pastStartYear = constraintYear-nPastYears+1;
    pastStartQtr = 1;
else  
    if moreRemainderQtrsThanConstraintQtrs
        pastStartYear = constraintYear-nPastYears-1;
        pastStartQtr = 4-(nPastRemainderQuarters-constraintQtr)+1;
    else
        pastStartYear = constraintYear-nPastYears;
        pastStartQtr = constraintQtr-nPastRemainderQuarters+1;
    end
end
pastStartDate = ['Q',num2str(pastStartQtr),'-',num2str(pastStartYear)];

%% CREATE PAST DATES VECTOR
pastEndDate = ['Q',num2str(constraintQtr),'-',num2str(constraintYear)];
[pastDateStrs,pastDateNums] = create_quarterly_dates_vector(...
    pastStartDate,pastEndDate);

end