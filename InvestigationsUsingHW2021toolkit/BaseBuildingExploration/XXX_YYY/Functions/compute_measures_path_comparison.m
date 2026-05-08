%% Computes and displays a number of measures to compare an OPP path to a reference path

% Measures:
% - difference in inflation equivalent terms
% - average absolute deviation of inflation and output gap over horizon HAverageDev
% - min/max value of inflation and output gap over horizon HMinMaxValues (with corresponding quarter)
% - first quarter output gap turns positive over horizon HMinMaxValues
    % (if min_ygap < 0 & max_ygap > 0 & argmax_ygap > argmin_ygap)]

% Author: Alberto Polo & Kate (inputs simplified)
% This version: 21/08/2020

function [totalLoss, data] = compute_measures_path_comparison(Model, ...
    RunData, ODinfo, dates, HAverageDev,...
    HMinMaxValues, totalLoss_reference, suppressDisplayInfEquiv)

    % Index the first element of obj var to ignore loss due to smoothing
    objVarWeightsComp = [ODinfo.objVarWeights(1); ODinfo.instrumentWeights];
    objFunVariablesComp = [ODinfo.objVarMnems(1); ODinfo.instrumentMnems];
    discFactor = ODinfo.beta;
    lossContributions = compute_losses_over_policymakers_loss_function(...
        Model, objFunVariablesComp, objVarWeightsComp, discFactor, RunData);
    totalLoss = sum(lossContributions);

    [xMnems,YtildeMnems] = unpack_model(Model,{'xMnems';'YtildeMnems'});
    ygapInd = lookup_index_numbers_in_string_array(xMnems,'ygap');
    picInd = lookup_index_numbers_in_string_array(xMnems,'picannual');
    rgaInd = lookup_index_numbers_in_string_array(YtildeMnems,'rgawqe');
    ygapPath = RunData.Forecast.modelVariables(ygapInd,1:HMinMaxValues);
    picPath = RunData.Forecast.modelVariables(picInd,1:HMinMaxValues);
    rgaPath = RunData.Forecast.rawObservables(rgaInd,1:HMinMaxValues);
    avAbsDev_ygap = mean(abs(ygapPath(1:HAverageDev)));
    avAbsDev_pic = mean(abs(picPath(1:HAverageDev)));
    [min_pic, argmin_pic] = min(picPath);
    [max_pic, argmax_pic] = max(picPath);
    [min_ygap, argmin_ygap] = min(ygapPath);
    [max_ygap, argmax_ygap] = max(ygapPath);
    [min_rga, argmin_rga] = min(rgaPath);
    [max_rga, argmax_rga] = max(rgaPath);
    rgaY3 = rgaPath(1,13);

    data = {sprintf('%3.1f', round(ODinfo.objVarWeights(2)))};
    if ~suppressDisplayInfEquiv % set it to true when calling the function in order not to display this part. Useful when using the function
                                % to compute the total loss for the reference path
        data = {data, sprintf('%2.2f', (abs(totalLoss_reference - totalLoss) / 4)^0.5)};
    else
        data = {data, 'N/A'};
    end
    data = [data {sprintf('%2.2f', avAbsDev_pic), sprintf('%2.2f', avAbsDev_ygap),...
        [sprintf('%2.2f', 2+min_pic) ' in ' datestr(dates(argmin_pic),'QQ'), '-20', datestr(dates(argmin_pic),'YY')],...
        [sprintf('%2.2f', 2+max_pic) ' in ' datestr(dates(argmax_pic),'QQ'), '-20', datestr(dates(argmax_pic),'YY')],...
        [sprintf('%2.2f', min_ygap) ' in ' datestr(dates(argmin_ygap),'QQ'), '-20', datestr(dates(argmin_ygap),'YY')],...
        [sprintf('%2.2f', max_ygap) ' in ' datestr(dates(argmax_ygap),'QQ'), '-20', datestr(dates(argmax_ygap),'YY')]},...
        [sprintf('%2.2f', rgaY3) ' in ' datestr(dates(13),'QQ'), '-20', datestr(dates(13),'YY')]];
    if (min_ygap < 0) && (max_ygap > 0) && (argmax_ygap > argmin_ygap) % the first time output gap is positive is displayed only if
                                                                       % output gap is increasing over time (it could still criss cross zero many
                                                                       % times but we take the first such time)
        indexes = argmin_ygap:argmax_ygap;
        ind_ygap_first0 = find(ygapPath(argmin_ygap:argmax_ygap)>0, 1);
        ind_ygap_first0 = indexes(ind_ygap_first0);
        data = [data {[datestr(dates(ind_ygap_first0),'QQ'),'-20',...
            datestr(dates(ind_ygap_first0),'YY') ' (value = ' sprintf('%2.2f', ygapPath(ind_ygap_first0)) ')']}];
    else
        data = [data {'N/A'}];
    end
    if (min_pic < 0) && (max_pic > 0) && (argmax_pic > argmin_pic) 
        indexes = argmin_pic:argmax_pic;
        ind_pic_first0 = find(picPath(argmin_pic:argmax_pic)>0, 1);
        ind_pic_first0 = indexes(ind_pic_first0);
        data = [data {[datestr(dates(ind_pic_first0),'QQ'),'-20',...
            datestr(dates(ind_pic_first0),'YY') ' (value = ' sprintf('%2.2f', picPath(ind_pic_first0)+2) ')']}];
    else
        data = [data {'N/A'}];
    end
    if (min_rga < 1) && (max_rga > 1) && (argmax_rga > argmin_rga) %
        indexes = argmin_rga:argmax_rga;
        ind_rga_first1 = find(rgaPath(argmin_rga:argmax_rga)>1, 1);
        ind_rga_first1 = indexes(ind_rga_first1);
        data = [data {[datestr(dates(ind_rga_first1),'QQ'),'-20',...
            datestr(dates(ind_rga_first1),'YY') ' (value = ' sprintf('%2.2f', rgaPath(ind_rga_first1)) ')']}];
    else
        data = [data {'N/A'}];
    end

end

