function [forecastDateStrs,forecastDateNums] = ...
    create_forecast_data_quarterly_dates_vector(H,constraintQtr,...
    constraintYear)
% This function creates a cell array of date strings and a vector of date
% numbers by counting forward by H quarters from a given date - i.e. the
% constraint.
%
% INPUTS:
%   -> H: number of dates to be included in cell array and date vector.
%   -> constraintQtr: the quarter of the constraint date.
%   -> constraintYear: the year of the constraint date.
%
% OUTPUTS:
%   -> forecastDateStrs: cell array of date strings.
%   -> forecastDateNums: vector of date nums corresponding to matlab convention
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis
%% WORK OUT DATE OF FORECAST DATA FINAL PERIOD 
nForecastYears = floor(H/4);
nForecastRemainderQuarters = (H/4-nForecastYears)/0.25;
addForecastYear = (nForecastRemainderQuarters+constraintQtr>4);
if addForecastYear
    forecastEndYear = constraintYear+nForecastYears+1;
    forecastEndQtr = constraintQtr+nForecastRemainderQuarters-4;
else
    forecastEndYear = constraintYear+nForecastYears;
    forecastEndQtr = constraintQtr+nForecastRemainderQuarters;
end
forecastEndDate = ['Q',num2str(forecastEndQtr),'-',num2str(forecastEndYear)];

%% WORK OUT DATE OF FORECAST DATA FIRST PERIOD
constraintQtrPlusOne = constraintQtr+1;
if constraintQtrPlusOne<=4
    forecastStartYear = constraintYear;
    forecastStartQtr = constraintQtrPlusOne;
else
    forecastStartYear = constraintYear+1;
    forecastStartQtr = 1;
end
forecastStartDate = ['Q',num2str(forecastStartQtr),'-',num2str(forecastStartYear)];

%% CREATE PAST DATES VECTOR
[forecastDateStrs,forecastDateNums] = create_quarterly_dates_vector(...
    forecastStartDate,forecastEndDate);
end