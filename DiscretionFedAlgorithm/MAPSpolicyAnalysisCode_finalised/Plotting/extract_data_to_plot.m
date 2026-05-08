function dataToPlot = extract_data_to_plot(Model,Data,varsToPlot,...
    plotStartInd,plotEndInd)
% This function extracts specified series from a MAPS dataset between
% two designated points.
%
% INPUTS:
%   -> Model: MAPS LSS model structure.
%   -> Data: MAPS dataset with fields for:
%           - modelVariables
%           - Shocks
%           - modelObservables (optional)
%           - rawObservables (optional)
%           - timeVaryingTrends (optional)
%   -> plotStartInd: index number for first period of data to plot.
%   -> plotEndInd: index number for last period of data to plot.
%
% OUTPUTS:
%   -> dataToPlot: matrix of extracted data.
%
% DETAILS:
%   -> TBAdded
%
% NOTES:
%   -> See the MAPS user guide for more information.
%
% This version: 14/05/2014
% Author(s): Alex Haberis

%% FIND INFO FOR VARIABLES TO PLOT
variableInfo = lookup_LSS_mnemonic_type_and_position(Model,varsToPlot);

%% NUMBER OF VARIABLES TO PLOT
nVarsToPlot = size(varsToPlot,1);

%% PLOT RANGE
plotRange = plotEndInd-plotStartInd+1;

%% UNPACK MODEL
modelHasDataTransformationEqs = unpack_model(Model,...
    {'modelHasDataTransformationEqs'});

%% DEFINE RAW DATA TYPES
rawDataTypes = {'rawObservables';'timeVaryingTrends'};

%% DIFFERENT IN LENGTH OF RAW COMPARED TO NON-RAW DATA
TnonRaw = size(Data.modelVariables,2);
if modelHasDataTransformationEqs
    Traw = size(Data.rawObservables,2);
    Tdiff = Traw-TnonRaw;
else
    Tdiff = 0;
end

%% CREATE PLOT DATA BY SPLICING PAST AND FORECAST
dataToPlot = nan(nVarsToPlot,plotRange);
for iVarToPlot = 1:nVarsToPlot
    iVarToPlotType = variableInfo{iVarToPlot,2};
    iVarToPlotInd =  variableInfo{iVarToPlot,3};
    if strcmp(iVarToPlotType,'Shocks.unanticipated')
        iData = Data.Shocks.unanticipated(iVarToPlotInd,:);
    elseif strcmp(iVarToPlotType,'Shocks.anticipated')
        iData = Data.Shocks.unanticipated(iVarToPlotInd,:);
    else
        iData = Data.(iVarToPlotType)(iVarToPlotInd,:);
    end
    iVarTypeIsRawData = any(ismember(iVarToPlotType,rawDataTypes));
    if iVarTypeIsRawData
        dataToPlot(iVarToPlot,:) = iData(1,plotStartInd:plotEndInd);
    else
        iDataAug = [nan(1,Tdiff),iData];
        dataToPlot(iVarToPlot,:) = iDataAug(1,plotStartInd:plotEndInd);
    end
end
end