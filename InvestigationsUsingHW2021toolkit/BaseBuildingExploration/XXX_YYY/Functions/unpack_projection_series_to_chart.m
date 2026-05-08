function seriesToChart = unpack_projection_series_to_chart(projectionCell,...
    isOPP,lambda,addSwathe,forecastOffsets,H_plot,H_past,standardH,...
    varType,varToPlotInd)

% Hard code the position of lambdas in the results structures, and the
% extremes of the swathes
lambdaInResults = [0.1;0.25;0.5;0];
swatheRange = [0.1;0.5];
% Find specified lambdas
lambdaPos = find(lambdaInResults==lambda);
swatheLambdaMax = find(lambdaInResults==swatheRange(1));
swatheLambdaMin = find(lambdaInResults==swatheRange(2));

% Adjust horizons if series is offset
if forecastOffsets~=0
    H_plot = H_plot+forecastOffsets;
    H_past = H_past-forecastOffsets;
end

dashedH = H_plot-standardH;

%% Unpack results
seriesToChart = cell(1,3);
if isOPP
    % If an OPP, unpack specified lambda
    seriesToChart{1,1} = [...
        projectionCell{1,lambdaPos}.Past.(varType)(varToPlotInd,end-H_past+1:end),...
        projectionCell{1,lambdaPos}.Forecast.(varType)(varToPlotInd,1:H_plot)];
    if addSwathe
        x1 = [projectionCell{1,swatheLambdaMax}.Past.(varType)(varToPlotInd,end-H_past+1:end),...
            projectionCell{1,swatheLambdaMax}.Forecast.(varType)(varToPlotInd,1:H_plot)];
        x2 = [projectionCell{1,swatheLambdaMin}.Past.(varType)(varToPlotInd,end-H_past+1:end),...
            projectionCell{1,swatheLambdaMin}.Forecast.(varType)(varToPlotInd,1:H_plot)]; %#ok<*FNDSB>
        seriesToChart{1,2} = max([x1;x2],[],1);
        seriesToChart{1,3} = min([x1;x2],[],1);
    end
else
    % If a forecast, unpack full series for first cell, then solid line
    % portion, then dashed line portion
    seriesToChart{1,1} = [...
        projectionCell{1,1}.Past.(varType)(varToPlotInd,end-H_past+1:end),...
        projectionCell{1,1}.Forecast.(varType)(varToPlotInd,1:H_plot)];
    % Solid line portion
    x0_pre = seriesToChart{1,1};
    x0_pre(H_past+standardH+1:end) = nan(1,dashedH);
    seriesToChart{1,2} = x0_pre;
    % Dashed line portion
    x0_post = seriesToChart{1,1};
    x0_post(1:H_past+standardH-2)   = nan(1,H_past+standardH-2);
    seriesToChart{1,3} = x0_post;
end
end