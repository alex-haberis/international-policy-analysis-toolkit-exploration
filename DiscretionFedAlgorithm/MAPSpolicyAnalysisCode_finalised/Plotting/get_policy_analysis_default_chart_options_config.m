function DefaultDisplayOptions = get_policy_analysis_default_chart_options_config

%% LINE OPTIONS
DefaultDisplayOptions.LineDefaultOptions.LineWidth           = {2};
DefaultDisplayOptions.LineDefaultOptions.LineStyle           = {'-'};

%% TITLE OPTIONS FOR SUB PLOT
DefaultDisplayOptions.TitleDefaultOptions.FontName           = 'Calibri';
DefaultDisplayOptions.TitleDefaultOptions.FontSize           = 10;
DefaultDisplayOptions.TitleDefaultOptions.FontWeight         = 'Bold';
DefaultDisplayOptions.TitleDefaultOptions.textInterpreter    = 'none';

%% AXES OPTIONS
DefaultDisplayOptions.AxesDefaultOptions.FontName          = 'Calibri';
DefaultDisplayOptions.AxesDefaultOptions.FontSize          = 9;
DefaultDisplayOptions.AxesDefaultOptions.FontWeight        = 'Bold';

%% X-AXIS DEFAULT OPTIONS
DefaultDisplayOptions.xAxisDateDefaultOptions.format  = 'yyyy';

%% LEGEND OPTIONS
DefaultDisplayOptions.LegendDefaultOptions.legendLayout     = 'Standalone';
DefaultDisplayOptions.LegendDefaultOptions.legendPos        = 'NorthEast';
DefaultDisplayOptions.LegendDefaultOptions.FontName         = 'Calibri';
DefaultDisplayOptions.LegendDefaultOptions.FontSize         = 9;
DefaultDisplayOptions.LegendDefaultOptions.FontWeight       = 'Bold';

%% Y-AXIS LABEL OPTIONS
DefaultDisplayOptions.yLabelsDefaultOptions.FontName          = 'Calibri';
DefaultDisplayOptions.yLabelsDefaultOptions.FontSize          = 9;
DefaultDisplayOptions.yLabelsDefaultOptions.FontWeight        = 'Bold';
DefaultDisplayOptions.yLabelsDefaultOptions.textInterpreter    = 'none';

%% VERTICAL LINE OPTIONS
DefaultDisplayOptions.VerticalLineDefaultOptions.includeVerticalLineAtForecastStart  = false;

%% SUB-PLOT DIMENSION OPTIONS
DefaultDisplayOptions.SubPlotDefaultOptions.nRows = 'UseDefault';
DefaultDisplayOptions.SubPlotDefaultOptions.nCols = 'UseDefault';

end