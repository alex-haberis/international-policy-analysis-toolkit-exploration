function figHandle = decompose_OPP_into_shocks_by_horizon(Model,...
    currentBaseRunData, ODinfo)

% A function to decompose the difference between the OPP and the market
% path into the monetary policy shocks required to deliver it. 

%% RUN OPP & UNPACK INDICES
OPP = execute_ODPP_forecast_run(Model, currentBaseRunData,ODinfo);
H = size(OPP.Forecast.modelVariables,2);
[YtildeMnems,zMnems,xMnems] = unpack_model(Model,{'YtildeMnems',...
    'zMnems','xMnems'});
rgaInd = lookup_index_numbers_in_string_array(YtildeMnems,'rgawqe');
etarInd = lookup_index_numbers_in_string_array(zMnems,'etar');
picInd = lookup_index_numbers_in_string_array(xMnems,'picannual');
ygapInd = lookup_index_numbers_in_string_array(xMnems,'ygap');

%% IMPOSE CHANGE IN POLICY PATH & COLLECT ANTICIPATED SHOCKS
changeInPath = OPP.Forecast.rawObservables(rgaInd,:) - ...
    currentBaseRunData.Forecast.rawObservables(rgaInd,:);
simBase = create_simulation_journey_base(Model,H,4);
Judgements.AnticipatedFixes.rawObservables = {'rgawqe' ...
    simBase.Forecast.rawObservables(rgaInd,:) + changeInPath};
Judgements.AnticipatedFixes.shockUsages = {'etar' ones(1,H)};
UpdatedBase = impose_judgement_using_LSS_model(Model,simBase,Judgements);
antShocks = UpdatedBase.Forecast.Shocks.anticipated;

%% Impose shocks by year
horizonCell = {{1:1:5};... % 'year1'
    {6:1:9};... % 'year2'
    {10:1:13};... % 'year3'
    {14:1:17};... % 'year4'
    {18:1:21};... % 'year5'
    {22:1:H}}; 
nH = size(horizonCell,1);
zeroMat = zeros(1,H);
picannualMat = zeros(nH,H);
ygapMat = zeros(nH,H);
rgaMat = zeros(nH,H);
for i = 1:nH
    iHorizons = horizonCell{i,1}{1};
    iShockMat = zeroMat;
    iShockMat(1,iHorizons) = antShocks(etarInd,iHorizons);
    shkJudgements.Shocks.anticipated = {'etar' iShockMat};
    iBase = impose_judgement_using_LSS_model(Model,simBase,shkJudgements);
    picannualMat(i,:) = iBase.Forecast.modelVariables(picInd,:);
    ygapMat(i,:) = iBase.Forecast.modelVariables(ygapInd,:);
    rgaMat(i,:) = iBase.Forecast.rawObservables(rgaInd,:) - ...
        simBase.Forecast.rawObservables(rgaInd,:);
end

%% Plot effects of shocks
legendStrs = {'Year 1 shocks';'Year 2 shocks';'Year 3 shocks';...
    'Year 4 shocks';'Year 5 shocks';'Beyond year 5 shocks'};
plotH = 40;
plotOptions.includeAggregateLine = true;
figHandle = layout_charts({picannualMat(:,1:plotH),legendStrs,'','Inflation'; ...
    ygapMat(:,1:plotH),legendStrs,'','Output gap';...
    rgaMat(:,1:plotH),legendStrs,'','Bank Rate'},{plotOptions},...
    'MAPS_bar_plot_postMatlab2017',2,2,'','Standalone','Best',legendStrs);
end