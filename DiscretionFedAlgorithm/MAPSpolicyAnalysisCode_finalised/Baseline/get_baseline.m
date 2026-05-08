function [RunData] = get_baseline(Model,baselineInfo)
% This function reads the information contained in the BaselineInfo
% structure and uses it to fetch or generate a MAPS forecast data structure
%
%
% INPUTS:
%   ->baselineInfo: structure array containing the relevant
%                information regarding the base
%
% OUTPUTS:
%   -> RunData: MAPS data structure
%               
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 29/04/2014
% Author(s): Francesca Monti
%% CHECK INPUT
if nargin ~= 2
    error('This function needs 2 inputs');
elseif ~isstruct(Model)
    error('The first input to this function should be a MAPS model structure')
elseif ~isstruct(baselineInfo)
    error(['The first input to this function should be a structure ',...
        'with information about how to get the baseline']);
end

%% READ BASELINEINFO

baseSource = baselineInfo.baseSource{:};

switch baseSource
    case 'compute'
        % Extract info from baselineInfo Structure
        shockForIRF = baselineInfo.baseInput1;
        shockSize = str2double(baselineInfo.baseInput2);
        irfHorizon = str2double(baselineInfo.baseInput3);
        
        % Match with model
        zMnems = unpack_model(Model,{'zMnems'});
        irfShockIndex = strcmpi(zMnems,shockForIRF);
        shockMatrix = zeros(size(zMnems,1),irfHorizon);
        shockMatrix(irfShockIndex,1) = shockSize;
        
        % Generate Run Data for impulse responses.
        RunData = create_simulation_journey_base(Model,irfHorizon);
        RunData.Forecast.Shocks.unanticipated = shockMatrix;
        RunData= project_using_LSS_model(Model,RunData);
    case 'loadFromFile'
        basePath = eval(baselineInfo.baseInput1{:});
        RunData = load(basePath);
        fieldName = char(fields(RunData));
        RunData = RunData.(fieldName);
        % probably add basic checks of ccomatibility of base and model
    otherwise
        error('Baseline Source is assigned a wrong value')
end

end