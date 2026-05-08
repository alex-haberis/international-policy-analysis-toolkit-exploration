function figHandle = produce_tradeoff_path_scatter(Model,Base,OPP,legendStrs)

%% DEFINE VARIABLES & HORIZONS
varsToPlot = {'adhocygap';'picannualPlus2'};
YtildeMnems = unpack_model(Model,'YtildeMnems');
varInds = lookup_index_numbers_in_string_array(YtildeMnems,varsToPlot);
H = 13;
yH = [5; 9; 13];

%% UNPACK INFLATION & YGAP DATA
baseDots = Base.Forecast.rawObservables(varInds,1:H);
oppDots = OPP.Forecast.rawObservables(varInds,1:H);
baseDotsY = Base.Forecast.rawObservables(varInds,yH);
oppDotsY = OPP.Forecast.rawObservables(varInds,yH);

%% DEFINE TRADEOFF LINES
lineLims = [-7 7];
lambda01pi = [-0.1/0.5*lineLims(1)+2, -0.1/0.5*lineLims(2)+2];
lambda1pi = [-1/0.5*lineLims(1)+2, -1/0.5*lineLims(2)+2];

%% DEFINE AXIS LIMITS
% Set x axis limits automatically
[xaxisMax,xaxisMin] = find_yaxis_limits_for_OPP_report([oppDots(1,:);...
    baseDots(1,:)]);
xAxisLims = [xaxisMin xaxisMax];
% Set x axis limits automatically
[yaxisMax,yaxisMin] = find_yaxis_limits_for_OPP_report([oppDots(2,:);...
    baseDots(2,:)]);
yAxisLims = [yaxisMin yaxisMax];

%% PLOT SCATTER
figHandle = zeros(1,1);
figHandle(1,1) = figure;
scatter(baseDots(1,:),baseDots(2,:),'b','LineWidth',1.5); hold on
scatter(oppDots(1,:),oppDots(2,:),'r','LineWidth',1.5); hold on
scatter(baseDotsY(1,:),baseDotsY(2,:),'b','MarkerFaceColor','b'); hold on
scatter(oppDotsY(1,:),oppDotsY(2,:),'r','MarkerFaceColor','r'); hold on

% Plot trade-off lines
plot(lineLims,lambda01pi,'r','lineWidth',1.5); hold on
plot(lineLims,lambda1pi,'r','lineWidth',1.5); hold on

% Plot axes
plot(xAxisLims,[2,2],'k'); hold on
plot([0,0],yAxisLims,'k'); hold on
xlim(xAxisLims)
ylim(yAxisLims)
xlabel('Excess demand')
ylabel('Inflation')
legend(legendStrs)

end