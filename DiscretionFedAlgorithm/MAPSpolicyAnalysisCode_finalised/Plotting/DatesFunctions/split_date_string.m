function [qtrNum,yearNum] = split_date_string(dateString)
% This helper splits a date string in the 'QQ-YYYY' format into the number
% of the quarter and the year.
%
% INPUTS:
%   -> dateString: a date string in 'QQ-YYYY' format.
%
% OUTPUTS:
%   -> qtrNum: number of the quarter 
%   -> yearNum: number of the year
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% SPLIT DATE STRING
splitDate = regexp(dateString,'-','split');
splitQtr = regexp(splitDate{1,1},'\d','match');

%% GET NUMBERS FROM STRINGS
qtrNum = str2double(splitQtr);
yearNum = str2double(splitDate{1,2});
end