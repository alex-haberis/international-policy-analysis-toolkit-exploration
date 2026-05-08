function [plotStartInd,plotEndInd] = find_plot_range_indices_from_dates(...
    plotStartDate,plotEndDate,allDateStrs)

%% FIND PLOT START AND END INDICES
plotInd = lookup_index_numbers_in_string_array(allDateStrs,...
    {plotStartDate;plotEndDate});
plotStartInd = plotInd(1,1);
plotEndInd = plotInd(2,1);

end