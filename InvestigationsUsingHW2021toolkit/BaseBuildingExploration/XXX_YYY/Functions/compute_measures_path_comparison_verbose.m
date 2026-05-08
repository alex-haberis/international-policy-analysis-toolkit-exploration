%% Computes and displays a number of measures to compare an OPP path to a reference path

% Measures:
% - difference in inflation equivalent terms
% - average absolute deviation of inflation and output gap over horizon HAverageDev
% - min/max value of inflation and output gap over horizon HMinMaxValues (with corresponding quarter)
% - first quarter output gap turns positive over horizon HMinMaxValues
    % (if min_ygap < 0 & max_ygap > 0 & argmax_ygap > argmin_ygap)]

% Author: Alberto Polo
% This version: 8/11/2019

function totalLoss = compute_measures_path_comparison_verbose(Model, objFunVariables, discFactor, dates,...
                                    RunData, baselineLambda, baselineInflationWeight, dr, HAverageDev,...
                                    HMinMaxValues, totalLoss_reference, suppressDisplayInfEquiv)

    objVarWeights = [baselineInflationWeight; baselineLambda; dr];
    lossContributions = compute_losses_over_policymakers_loss_function(Model, objFunVariables, objVarWeights, discFactor, RunData);
    lossContributions = lossContributions(1:2); % ignore loss due to smoothing
    totalLoss = sum(lossContributions);

    xMnems = unpack_model(Model,'xMnems');
    ygapInd = lookup_index_numbers_in_string_array(xMnems,'ygap');
    picInd = lookup_index_numbers_in_string_array(xMnems,'picannual');
    ygapPath = RunData.Forecast.modelVariables(ygapInd,1:HMinMaxValues);
    picPath = RunData.Forecast.modelVariables(picInd,1:HMinMaxValues);
    avAbsDev_ygap = mean(abs(ygapPath(1:HAverageDev)));
    avAbsDev_pic = mean(abs(picPath(1:HAverageDev)));
    [min_pic, argmin_pic] = min(picPath);
    [max_pic, argmax_pic] = max(picPath);
    [min_ygap, argmin_ygap] = min(ygapPath);
    [max_ygap, argmax_ygap] = max(ygapPath);

    fprintf('\n    Smoothing weight = %d\n',objVarWeights(3));
    if ~suppressDisplayInfEquiv % set it to true when calling the function in order not to display this part. Useful when using the function
                                % to compute the total loss for the reference path
        fprintf('    Diff. relative to reference = %2.2f pp deviation of inflation from target for 1 year\n',...
            (abs(totalLoss_reference - totalLoss) / 4)^0.5);
    end
    fprintf('    Av. abs. deviation of: inflation = %2.2f; output gap = %2.2f, over %d year(s)\n',...
        avAbsDev_pic, avAbsDev_ygap, floor(HAverageDev /4));
    fprintf('    Inflation: min value = %2.2f in quarter %s; max value = %2.2f in quarter %s\n',2+min_pic, ...
        [datestr(dates(argmin_pic),'QQ'),'-20',datestr(dates(argmin_pic),'YY')], 2+max_pic, [datestr(dates(argmax_pic),'QQ'),...
        '-20',datestr(dates(argmax_pic),'YY')]);
    fprintf('    Output gap: min value = %2.2f in quarter %s; max value = %2.2f in quarter %s\n',min_ygap, ...
        [datestr(dates(argmin_ygap),'QQ'),'-20',datestr(dates(argmin_ygap),'YY')], max_ygap, [datestr(dates(argmax_ygap),'QQ'),...
        '-20',datestr(dates(argmax_ygap),'YY')]);
    if (min_ygap < 0) && (max_ygap > 0) && (argmax_ygap > argmin_ygap) % the first time output gap is positive is displayed only if
                                                                       % output gap is increasing over time (it could still criss cross zero many
                                                                       % times but we take the first such time)
        indexes = argmin_ygap:argmax_ygap;
        ind_ygap_first0 = find(ygapPath(argmin_ygap:argmax_ygap)>0, 1);
        ind_ygap_first0 = indexes(ind_ygap_first0);
        fprintf('    First time output gap > 0: %s (value = %2.2f)\n',[datestr(dates(ind_ygap_first0),'QQ'),'-20',...
            datestr(dates(ind_ygap_first0),'YY')], ygapPath(ind_ygap_first0));
    end
end

