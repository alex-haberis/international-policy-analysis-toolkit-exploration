function conditioning_path = GetConditioningPath(OIS_curve, OIS_dates, mkt_path_horizon, ss_horizon, ss_value)
% GetConditioningPath -- This function takes the given OIS curve out to the
% stated market path horizon, then returns to the given steady-state value
% at the given horizon by way of a cubic spline.

    OIS_curve(OIS_dates >= ss_horizon) = ss_value;
    conditioning_path = OIS_curve;

    tempBR      = [ OIS_curve(OIS_dates <= mkt_path_horizon) ; OIS_curve(OIS_dates >= ss_horizon) ];
    tempDates   = [ OIS_dates(OIS_dates <= mkt_path_horizon) ; OIS_dates(OIS_dates >= ss_horizon) ];
    tempIdx     = find(ismember(OIS_dates,tempDates));

    splineDates = OIS_dates(~ismember(OIS_dates,tempDates));
    splineIdx   = find(ismember(OIS_dates,splineDates));

    conditioning_path(splineIdx) = spline(tempIdx,tempBR,splineIdx);
end

