%% This is version 2 of the Steady-State VAR.

% ** Released to the FT on 21 June 2023 for potential use in A23.
% ** -- John Barrdear.

clear; clc;
addpath('Functions');

%excel file with input data
xlInputFileName = 'Data\SS_VAR_v2_data_cpisa_YoY.xlsx';
xlVARfile = 'Data\SS_VAR_v2_estimation_cpisa_YoY.mat';


do_forecast_UC = false; % Unconditional forecast
do_forecast_CF = true;  % Conditional forecast, with uncertainty around the conditioning paths
do_forecast_ZV = false; % Conditional forecast, without uncertainty around the conditioning paths


% The VAR is specified in terms of:
%   gonskp_gdpkp = GovSpending / GDP
%   gdpkp_hrs    = GDP / Hrs
%   hrs_nhds     = Hrs / Population
%   nhds         = Population
%
% The implied conditional forecast for gonskp will therefore not, in
% general, line up with the conditioning path beyond year 3. If we choose
% to line up to them, we here specify which of these variables should be
% adjusted.

do_line_up_to_gonskp = true;

gonskp_hit = {'gonskp_gdpkp' , 0.99     ;
              'gdpkp_hrs'    , 0.01*1/3 ;
              'hrs_nhds'     , 0.01*2/3};


% -------------------------------------------------------------------------
% Load the input from the spreadsheet

v = ver('MATLAB'); 
if v.Release == "(R2018b)" 
    Controls          = readtable(xlInputFileName,'Sheet','Controls');
    Variables_for_VAR = readtable(xlInputFileName,'Sheet','Variables_for_VAR');
    
elseif v.Release == "(R2020b)" 
    Controls          = readtable(xlInputFileName,'Sheet','Controls','Format','auto');
    Variables_for_VAR = readtable(xlInputFileName,'Sheet','Variables_for_VAR','Format','auto'); 
end

% -------------------------------------------------------------------------
% Get the data and some forecast constraints (in levels) from the spreadsheet
[dataValues, tempText] = xlsread(xlInputFileName,'Data_for_VAR');

dataCodes = tempText(1,2:end);

dataDates = datetime(tempText(2:end,1));
dataDates = dataDates(~isnat(dataDates));
nPeriods  = length(dataDates);

dataValues = [ dataValues ; nan(nPeriods - size(dataValues,1),size(dataValues,2)) ];

% -------------------------------------------------------------------------
% Change the Bank Rate path to follow a cubic spline back to SS

br_code              = Controls.Value1(ismember(Controls.Code,'br_code'));
br_mkt_path_horizon  = Controls.Value2(ismember(Controls.Code,'br_mkt_path_horizon'));
br_ss_horizon        = Controls.Value2(ismember(Controls.Code,'br_ss_horizon'));
br_ss_value          = str2double(Controls.Value1(ismember(Controls.Code,'br_ss_value')));

br_data = dataValues(:,ismember(dataCodes,br_code));
br_data = GetConditioningPath(br_data, dataDates, br_mkt_path_horizon, br_ss_horizon, br_ss_value);
dataValues(:,ismember(dataCodes,br_code)) = br_data;



[levelConstraintValues, tempText2] = xlsread(xlInputFileName,'LevelConstraints');
levelConstraintCodes = tempText2(5,3:end);
levelConstraintDates = datetime(tempText2(6:end,2));

if do_line_up_to_gonskp
    gonskp_constraints = levelConstraintValues(:,ismember(levelConstraintCodes,'gonskp'));
    idx_gonskp_gdpkp = find(ismember(dataCodes,'gonskp_gdpkp'));
    idx_gdpkp_hrs    = find(ismember(dataCodes,'gdpkp_hrs'));
    idx_hrs_nhds     = find(ismember(dataCodes,'hrs_nhds'));
    idx_nhds         = find(ismember(dataCodes,'nhds'));
end


% Get the growth constraints from the spreadsheet
[grwthConstraintValues, tempText3] = xlsread(xlInputFileName,'GrowthConstraints');

grwthConstraintCodes  = tempText3(1,2:end);
nGrwthConstraintCodes = length(grwthConstraintCodes);

grwthConstraintDates  = datetime(tempText3(2:end,1));

blah = tempText3(2:end,2:end);

grwthConstraintDates  = grwthConstraintDates(~isnat(grwthConstraintDates));
grwthConstraintDates  = grwthConstraintDates(sum(strcmp(blah,'#N/A'),2) < nGrwthConstraintCodes);
nGrwthConstraintDates = length(grwthConstraintDates);

grwthConstraintValues = grwthConstraintValues(sum(isnan(grwthConstraintValues),2) < nGrwthConstraintCodes,:);


% -------------------------------------------------------------------------
% Model estimation preliminaries

date_samplestart = Controls.Value2(ismember(Controls.Code,'sample_start'));
date_preCovid    = Controls.Value2(ismember(Controls.Code,'sample_end'));

break_dates      = Controls.Value1(ismember(Controls.Code,'break_dates'));

p                = str2double(Controls.Value1(ismember(Controls.Code,'lags')));
nburn            = str2double(Controls.Value1(ismember(Controls.Code,'burn_in')));
ndraw            = str2double(Controls.Value1(ismember(Controls.Code,'posterior_draws')));
mev_bound        = str2double(Controls.Value1(ismember(Controls.Code,'maximum_persistance'))); % max EV of characteristic polynomial

forecasting_fast = str2double(Controls.Value1(ismember(Controls.Code,'forecasting_fast')));

prior_strength   = str2double(Controls.Value1(ismember(Controls.Code,'prior_strength')));
prior_GLP        = str2double(Controls.Value1(ismember(Controls.Code,'prior_GLP')));

prior_mean       = Variables_for_VAR.Prior_mean;          % Priors for the variable mean (which is the SS value)
prior_dogmatic   = Variables_for_VAR.Prior_Dogmatic;      % Dummy specifying dogmatic prior
trans_VAR        = Variables_for_VAR.VAR_Transformation;  % Transformations applied for the VAR
trans_Plot       = Variables_for_VAR.Plot_Transformation; % Transformations applied for the Figures

VarsY            = dataCodes';                            % Variable names
n                = length(VarsY);                         % Number of variables

dates            = dataDates;
T                = length(dates); % length of the raw dataset

date_ML_sample_end    = date_preCovid;
date_estim_sample_end = date_preCovid;

% expenditure_components = {'gdpkp','ckp','ikkp','ihkp','xkp','mkp','gonskp','ikkp_sdelskp'};
% output_gap_components  = {'output_gap','capu','ergap','lpgap','avhrsgap'};
% 
% data_expenditure_components = dataValues(dates>=date_samplestart & dates<=date_preC , ismember(expenditure_components,VarsY));
% data_output_gap_components  = dataValues(dates>=date_samplestart & dates<=date_preC , ismember(output_gap_components,VarsY));





% -------------------------------------------------------------------------
% Get the data ready to be used in the VAR estimation and forecasting
rawdata = array2table(dataValues);
rawdata.Properties.VariableNames = VarsY;

data                = zeros(T,n);  % This will be the data for the VAR
data_raw            = zeros(T,n); % Untouched data useful to transform back to levels
for i = 1:n
    data_raw(:,i)   = eval(strcat('rawdata.',VarsY{i})) ;
    data(:,i)       = transform_data(eval(strcat('rawdata.',VarsY{i})),trans_VAR{i});
    
    idxConstraint = find(strcmp(grwthConstraintCodes,VarsY{i}));
    if ~isempty(idxConstraint)
        for t = 1:nGrwthConstraintDates
            grwthConstraintDate  = grwthConstraintDates(t);
            grwthConstraintValue = grwthConstraintValues(t,idxConstraint);
            if ~isnan(grwthConstraintValue)
                data(dataDates==grwthConstraintDate,i) = grwthConstraintValue;
            end
        end
    end
end

data                 = data(dates>=date_samplestart,:);        % adjust for earlierst date
data_raw             = data_raw(dates>=date_samplestart,:);    % adjust for earlierst date
dates                = dates(dates>=date_samplestart);
idx_constraint_dates = find(ismember(dates,levelConstraintDates));

[T, ~]              = size(data);                              % new sample size after adjustment
date_sample         = dates(sum(isnan(data),2)==0);
date_lastsample     = date_sample(end);                        % last observed datapoint

YML                 = data(dates <= date_ML_sample_end,:);     % Dataset for ML maximization
YESTIMATION         = data(dates <= date_estim_sample_end,:);  % Dataset for estimation
YFORECAST           = data(dates <= date_lastsample,:);        % Full dataset as the jumping-off point for forecasts



% -------------------------------------------------------------------------
% Set the breakdates for the intercept (ML maximization) / mean (MCMC)
breaks              = [dates(1)-day(1); break_dates ; dates(end)];
nregimes            = length(breaks)-1;
Xexo                = zeros(T,nregimes);
trend_pm            = zeros(n,nregimes); 
trend_pV            = zeros(n,nregimes);

for i = 1:nregimes
    id_i            = and(dates>breaks(i),dates<=breaks(i+1));
    Xexo(:,i)       = double(id_i);
    trend_pm(:,i)   = nanmean(data(id_i,:));
    
    for j = 1:n
        nwse        = NeweyWest(data(id_i,j)-nanmean(data(id_i,j)),ones(sum(id_i),1),p,0);
        trend_pV(j,i) = 2*(nwse^2);
    end
end
trend_pm(:,end) = prior_mean;
trend_pV(prior_dogmatic == 1 , end) = 1e-10;

XexoML    = Xexo(dates <= date_ML_sample_end,:);
XexoEstim = Xexo(dates <= date_estim_sample_end,:);


% -------------------------------------------------------------------------
% Prepare initial values of the hyperparameters

if prior_GLP == 1
    lam0        = [.3562  ,  2 ];
    
elseif prior_GLP ==2
    SSE         = get_sig2_ols(YML,4);
    n           = size(YML,2);
    d           = n+2;
    psihat      = SSE*(d-n-1);
    lam0        = [.3562  ,  2 , psihat'];
end


% -------------------------------------------------------------------------
% Store the estimation inputs in a single struct. We'll save this out to a
% file, along with the estimation output, to compare to in the future in
% order to avoid re-estimation when it's not necessary.

VAR_estimation_input.trend_pm  = trend_pm;
VAR_estimation_input.trend_pV  = trend_pV;
VAR_estimation_input.Y         = YESTIMATION;
VAR_estimation_input.YML       = YML;
VAR_estimation_input.XexoML    = XexoML;
VAR_estimation_input.lam0      = lam0;
VAR_estimation_input.p         = p;
VAR_estimation_input.ndraw     = ndraw;
VAR_estimation_input.nburn     = nburn;
VAR_estimation_input.Xexo      = XexoEstim;
VAR_estimation_input.mev_bound = mev_bound;


%% ESTIMATE THE VAR, IF NECESSARY

try
    S = load(xlVARfile, 'VAR_estimation_input');
    do_estimation = ~isequaln(VAR_estimation_input , S.VAR_estimation_input);
catch
    do_estimation = true;
end

if do_estimation
    disp( 'Estimating the VAR.' );
    disp( 'Step 1/2: Estimating hyperparameters and using them to construct a prior' );
    VAR_input = VAR_estimation_input;
    
    % Estimate hyperparameters via Marginal Likelihood Maximization
    f              = @(lambda) - ML_GLP2(YML, XexoML, p, exp(lambda));
    warning('off')
    [k_opt , nml]  = fminunc(f,log(lam0));
    lam_opt        = exp(k_opt); % Hyperparameters minimizing the ML of a homskedastic model.
    lam_opt(1)     = lam_opt(1)*(1/prior_strength^2);
    
    % Now construct the prior, using those hyperparameters
    [VAR_input.prior, ~]     = get_GLP_prior2(YML, size(Xexo,2), p, lam_opt);
    VAR_input.prior.trend_pm = trend_pm;
    VAR_input.prior.trend_pV = trend_pV;
    
    % Now estimate the VAR by MCMC, using that prior
    disp( 'Step 2/2: Estimating the VAR via MCMC' );
    VAR_estimation_output = draw_BVAR_ss(VAR_input);
    save(xlVARfile, 'VAR_estimation_input', 'VAR_estimation_output');
else
    disp( 'Using previous estimation.' );
    S = load(xlVARfile, 'VAR_estimation_output');    
    VAR_estimation_output = S.VAR_estimation_output;
end


%% NOW PRODUCE THE CONDITIONAL FORECASTS


% If we are doing a quick-and-dirty "fast" forecast, then we will ignore
% parameter uncertainty and pretend that there was a single MCMC draw given
% by the median of the actual draws taken.
if forecasting_fast == 1
    VAR_estimation_output.beta  = median(VAR_estimation_output.beta,3);
    VAR_estimation_output.sigma = median(VAR_estimation_output.sigma,3);
    VAR_estimation_output.h     = median(VAR_estimation_output.h,1);
    VAR_estimation_output.lam   = median(VAR_estimation_output.lam,1);
    VAR_estimation_output.theta = median(VAR_estimation_output.theta,1);
    VAR_estimation_output.mu    = median(VAR_estimation_output.mu,1);
    VAR_estimation_output.CSig  = median(VAR_estimation_output.CSig,3);
    ndraw                       = 1;
end

% Set the conditioning path "fbar" of the assumptions
primary_fbar = data(dates>date_lastsample,:); % everything after the balanced dataset is conditioning set
primary_CF   = get_input_CF(primary_fbar); % constructs an array that is used in the code.


% Some initialisation
rho = VAR_estimation_output.rho;
Y   = YFORECAST;
n   = size(Y,2);
hfc = size(primary_CF.fbar,1); 

if do_forecast_UC
    store_YfcUC     = NaN(length(Y)+hfc,n,ndraw); %Unconditional forecast, uncertainty around just parameters
    store_YfcUC_unc = NaN(length(Y)+hfc,n,ndraw); %Unconditional forecast, uncertainty around the forecast and parameters
end

if do_forecast_CF
    store_YfcCF     = NaN(length(Y)+hfc,n,ndraw); %Conditional forecast,   uncertainty around conditioning paths and parameters
    store_YfcCF_unc = NaN(length(Y)+hfc,n,ndraw); %Conditional forecast,   uncertainty around the forecast, conditioning paths and parameters
end

if do_forecast_ZV
    store_YfcZV     = NaN(length(Y)+hfc,n,ndraw); %Conditional forecast,   uncertainty around just parameters
    store_YfcZV_unc = NaN(length(Y)+hfc,n,ndraw); %Conditional forecast,   uncertainty around the forecast and parameters
end


disp('Starting Forecasting for Steady State VAR.... ');
start_time = clock;

% Produce the forecast for each of the accepted MCMC draws
for isim = 1:ndraw
    h       = VAR_estimation_output.h(isim,:)';
    sigh2   = VAR_estimation_output.theta(isim,3);
    nu      = VAR_estimation_output.theta(isim,1);
    A       = VAR_estimation_output.beta(:,:,isim);
    CSig    = VAR_estimation_output.CSig(:,:,isim);
    muf     = VAR_estimation_output.mu(isim,:)';
    
    % "Forecast" volatility (AR1)
    hvolfc  = zeros(hfc,1);  hpr = h(end);
    for hh=1:hfc
        hpr = rho*hpr+sqrt(sigh2)*rand;
        hvolfc(hh) = hpr;
    end
    
    lamfc      = ((nu/2)./(nu/2-1))*ones(hfc,1); % But I prefer to set it equal to the unconditional
    [bfc, Mfc] = get_fcmatrices_heteroskedastic2(A',CSig,hfc,Y,sqrt(exp(hvolfc).*lamfc),muf);
    
    % Unconditional forecast
    if do_forecast_UC
        yfc_unc                   = bfc + Mfc'*randn(length(bfc),1); 
        store_YfcUC(:,:,isim)     = [Y; reshape(bfc,     n, hfc)' ];
        store_YfcUC_unc(:,:,isim) = [Y; reshape(yfc_unc, n, hfc)' ];
    end
    
    % Conditional forecasts
    if do_forecast_CF
        CF = primary_CF;
        
        do_another_iteration = true;
        
        while do_another_iteration
            
            D0    = CF.Cbar*Mfc';
            Dstar = ((D0*D0')\(D0))'; %Pseudoinverse
            muy   = bfc + Mfc'*Dstar*(CF.fbarvec - CF.Cbar*bfc);
            yfc   = reshape( muy, n,hfc)';

            if do_line_up_to_gonskp
                [~, gonskp_gdpkp] = transform_data([Y(:,idx_gonskp_gdpkp) ; yfc(:,idx_gonskp_gdpkp)], trans_VAR{idx_gonskp_gdpkp}, data_raw(:,idx_gonskp_gdpkp) );
                [~, gdpkp_hrs]    = transform_data([Y(:,idx_gdpkp_hrs)    ; yfc(:,idx_gdpkp_hrs)],    trans_VAR{idx_gdpkp_hrs},    data_raw(:,idx_gdpkp_hrs) );
                [~, hrs_nhds]     = transform_data([Y(:,idx_hrs_nhds)     ; yfc(:,idx_hrs_nhds)],     trans_VAR{idx_hrs_nhds},     data_raw(:,idx_hrs_nhds) );
                [~, nhds]         = transform_data([Y(:,idx_nhds)         ; yfc(:,idx_nhds)],         trans_VAR{idx_nhds},         data_raw(:,idx_nhds) );

                gdpkp  = gdpkp_hrs .* hrs_nhds .* nhds;
                gonskp = gdpkp .* gonskp_gdpkp/100;

                gonskp_constraint_multipliers = gonskp_constraints ./ gonskp(idx_constraint_dates);

                if any(abs(gonskp_constraint_multipliers(~isnan(gonskp_constraint_multipliers)) - 1) > 0.001)
                    secondary_gonskp_gdpkp_constraints = gonskp_gdpkp;
                    secondary_gonskp_gdpkp_constraints(idx_constraint_dates) = gonskp_gdpkp(idx_constraint_dates) .* (1 + (gonskp_constraint_multipliers - 1) * gonskp_hit{1,2});

                    secondary_gdpkp_hrs_constraints = gdpkp_hrs;
                    secondary_gdpkp_hrs_constraints(idx_constraint_dates) = gdpkp_hrs(idx_constraint_dates) .* (1 + (gonskp_constraint_multipliers - 1) * gonskp_hit{2,2});

                    secondary_hrs_nhds_constraints = hrs_nhds;
                    secondary_hrs_nhds_constraints(idx_constraint_dates)  = hrs_nhds(idx_constraint_dates)  .* (1 + (gonskp_constraint_multipliers - 1) * gonskp_hit{3,2});

                    secondary_gonskp_gdpkp_constraints = transform_data(secondary_gonskp_gdpkp_constraints,trans_VAR{idx_gonskp_gdpkp});
                    secondary_gdpkp_hrs_constraints    = transform_data(secondary_gdpkp_hrs_constraints,trans_VAR{idx_gdpkp_hrs});
                    secondary_hrs_nhds_constraints     = transform_data(secondary_hrs_nhds_constraints, trans_VAR{idx_hrs_nhds} );

                    secondary_gonskp_gdpkp_constraints = secondary_gonskp_gdpkp_constraints(idx_constraint_dates);
                    secondary_gonskp_gdpkp_constraints(isnan(secondary_gonskp_gdpkp_constraints)) = primary_fbar(isnan(secondary_gonskp_gdpkp_constraints),idx_gonskp_gdpkp);

                    secondary_gdpkp_hrs_constraints = secondary_gdpkp_hrs_constraints(idx_constraint_dates);
                    secondary_gdpkp_hrs_constraints(isnan(secondary_gdpkp_hrs_constraints)) = primary_fbar(isnan(secondary_gdpkp_hrs_constraints),idx_gdpkp_hrs);

                    secondary_hrs_nhds_constraints = secondary_hrs_nhds_constraints(idx_constraint_dates);
                    secondary_hrs_nhds_constraints(isnan(secondary_hrs_nhds_constraints)) = primary_fbar(isnan(secondary_hrs_nhds_constraints),idx_hrs_nhds);

                    secondary_fbar = primary_fbar;
                    secondary_fbar(:,idx_gonskp_gdpkp) = secondary_gonskp_gdpkp_constraints;
                    secondary_fbar(:,idx_gdpkp_hrs)    = secondary_gdpkp_hrs_constraints;
                    secondary_fbar(:,idx_hrs_nhds)     = secondary_hrs_nhds_constraints;

                    CF = get_input_CF(secondary_fbar);
                    do_another_iteration = true;
                else
                    do_another_iteration = false;
                end
            else
                do_another_iteration = false;
            end
        end
        
        store_YfcCF(:,:,isim)     = [Y; yfc];

        yfc_unc                   = reshape( muy + Mfc'*randn(length(muy),1), n, hfc)';
        store_YfcCF_unc(:,:,isim) = [Y; yfc_unc];
    end
    
    if do_forecast_ZV
%     % CF under variance "Sigmaf"
%     Sigy                        = Mfc'*Mfc + Mfc'*Dstar*(CF.Sigmaf-D0*D0')*Dstar'*Mfc;
%     yfc2                        = reshape(muy,n,hfc)';
%     yfc2_unc                    = reshape(mvnrnd_stable(muy,Sigy,1)',n,hfc)';
%     store_YfcZV(:,:,isim)       = [Y; yfc2];
%     store_YfcZV_unc(:,:,isim)   = [Y; yfc2_unc];
    end

    if ( mod(isim, 100) ==0 )
        disp(  [ num2str(isim) ' loops... ' ] )
    end
end
disp( ['Forecasting takes '  num2str( etime( clock, start_time)/60 ) ' minutes' ] );
disp(' ' );

%append to output
%VAR_estimation_output.YfcUC_unc = store_YfcUC_unc;      %Unconditional forecasts
VAR_estimation_output.YfcCF_unc = store_YfcCF_unc;      %Conditional forecasts, uncertainty around conditioning paths
%VAR_estimation_output.YfcZV_unc = store_YfcZV_unc;      %Conditional forecasts, conditioning paths hold with 100% certainty

%same as above but only parameters uncertainty is accounted for (i.e.
%uncertainty around forecast distribution is shut down) useful to get more 
%precise posterior median/mean estimates for a finite amount of draws.
%VAR_estimation_output.YfcUC = store_YfcUC;
VAR_estimation_output.YfcCF = store_YfcCF;
%VAR_estimation_output.YfcZV = store_YfcZV;



%% Transform the conditional forecasts back into raw levels and write the
%  results into the spreadsheet

ToExcel = zeros(size(data,1),size(data,2),ndraw);
for i = 1:ndraw
    for j = 1:n       
        ToExcel(:,j,i)      = VAR_estimation_output.YfcCF(:,j,i);
        [~, ToExcel(:,j,i)] = transform_data(ToExcel(:,j,i), trans_VAR{j}, data_raw(:,j)  );
    end
end

SSVAR_mean     = array2table(mean(ToExcel,3));
SSVAR_mean.Properties.VariableNames=VarsY;
SSVAR_mean     = addvars(SSVAR_mean,dates,'Before',1);
writetable(SSVAR_mean,xlInputFileName,'Sheet','SSVAR_mean');
disp('done saving mean')
SSVAR_p16      = array2table(quantile(ToExcel,0.16,3));
SSVAR_p16.Properties.VariableNames=VarsY;
SSVAR_p16      = addvars(SSVAR_p16,dates,'Before',1);
writetable(SSVAR_p16,xlInputFileName,'Sheet','SSVAR_p16');
disp('done saving p16')

SSVAR_p50      = array2table(quantile(ToExcel,0.5,3));
SSVAR_p50.Properties.VariableNames=VarsY;
SSVAR_p50      = addvars(SSVAR_p50,dates,'Before',1);
writetable(SSVAR_p50,xlInputFileName,'Sheet','SSVAR_p50');
disp('done saving p50')

SSVAR_p84      = array2table(quantile(ToExcel,0.84,3));
SSVAR_p84.Properties.VariableNames=VarsY;
SSVAR_p84      = addvars(SSVAR_p84,dates,'Before',1);
writetable(SSVAR_p84,xlInputFileName,'Sheet','SSVAR_p84');
disp('done saving p84')


%% save output without writing into excel

% RUN_ID = '';

% save(xlInputFileName,'SSVAR_mean','SSVAR_p16','SSVAR_p50','SSVAR_p84','SSVAR_median_residuals');



% %% First Picture: Have a look at the stochastic volatility components:
% s_post      = quantile( exp(output.h/2), [0.05,0.16,.5,.85,0.95], 1)';
% lam_post    = quantile( sqrt(output.lam), [0.05,0.16,.5,.85,0.95], 1)';
% datevol     = date(date<=date_lastsample,:); datevol = datevol(p+1:end);
% color_1     = [51, 102, 255]./255;
% alpha       = 0.5;
% xgraph      = [datevol',fliplr(datevol')];
% 
% hFig        = figure(100);
% subplot(2,1,1)
% hold on
% Y_1 = [s_post(:,1)', fliplr(s_post(:,end)')];
% Y_2 = [s_post(:,2)', fliplr(s_post(:,end-1)')];
% bounds = fill(xgraph,Y_1,color_1,'LineStyle','none');
% bounds2 = fill(xgraph,Y_2,color_1,'LineStyle','none');
% set(bounds,'FaceColor',color_1,'EdgeColor',color_1,'FaceAlpha',alpha/2,'EdgeAlpha',alpha/2);
% set(bounds2,'FaceColor',color_1,'EdgeColor',color_1,'FaceAlpha',alpha,'EdgeAlpha',alpha);
% plot(datevol,s_post(:,3), 'b','LineWidth', 1.3,'markersize',3)
% title('Slow moving component','interpreter','latex')
% hold off
% 
% subplot(2,1,2)
% hold on
% Y_1 = [lam_post(:,1)', fliplr(lam_post(:,end)')];
% Y_2 = [lam_post(:,2)', fliplr(lam_post(:,end-1)')];
% bounds = fill(xgraph,Y_1,color_1,'LineStyle','none');
% bounds2 = fill(xgraph,Y_2,color_1,'LineStyle','none');
% set(bounds,'FaceColor',color_1,'EdgeColor',color_1,'FaceAlpha',alpha/2,'EdgeAlpha',alpha/2);
% set(bounds2,'FaceColor',color_1,'EdgeColor',color_1,'FaceAlpha',alpha,'EdgeAlpha',alpha);
% plot(datevol,lam_post(:,3), 'b','LineWidth', 1.3,'markersize',3)
% title('Outlier','interpreter','latex')
% hold off
% set(gcf,'PaperPositionMode','auto')
% set(hFig, 'Position', [30 50 500 200])
% hFig = tightfig(hFig); 
% print(hFig, strcat('output/volatility','_',RUN_ID) , '-painters' ,'-dpdf')
% close 

%% Second Picture: Create the Forecast Plots:
% First, transform the forecasts back to the raw space, then go to the MPC's preferred
% transformation

% 
% 
% [Test,n]=size(YESTIMATION);
% MPCfc = zeros(size(data,1),size(data,2));
% for j = 1:n
%     MPCfc(:,j) = data(:,j);
%     [~,MPCfc(:,j)] = transform_data(MPCfc(:,j),trans_VAR{j} , data_raw(:,j)  );
%     [MPCfc(:,j)] = transform_data(MPCfc(:,j),trans_Plot{j} ); %it was trans_Plot
% end
% 
% CFmcmc = zeros(size(data,1),size(data,2),ndraw);
% UFmcmc = zeros(size(data,1),size(data,2),ndraw);
% CFZmcmc = zeros(size(data,1),size(data,2),ndraw);
% for i = 1:ndraw
%     for j = 1:n
%         CFmcmc(:,j,i) = output.YfcCF_unc(:,j,i);
%         [~,CFmcmc(:,j,i)] = transform_data(CFmcmc(:,j,i),trans_VAR{j}, data_raw(:,j) );
%         [CFmcmc(:,j,i)] = transform_data(CFmcmc(:,j,i),trans_Plot{j} ); %trans_Plot
%         
%         UFmcmc(:,j,i) = output.YfcUC_unc(:,j,i);
%         [~,UFmcmc(:,j,i)] = transform_data(UFmcmc(:,j,i),trans_VAR{j}, data_raw(:,j));
%         [UFmcmc(:,j,i)] = transform_data(UFmcmc(:,j,i),trans_Plot{j} ); %trans_Plot
%         
%         CFZmcmc(:,j,i) = output.YfcZV_unc(:,j,i);
%         [~,CFZmcmc(:,j,i)] = transform_data(CFZmcmc(:,j,i),trans_VAR{j}, data_raw(:,j));
%         [CFZmcmc(:,j,i)] = transform_data(CFZmcmc(:,j,i),trans_Plot{j} ); %trans_Plot
%         
%     end
% end
% 
% CFhat =  quantile(CFmcmc,[0.05,.14,.5,.86,.95],3);
% UCFhat = quantile(UFmcmc,[0.05,.14,.5,.86,.95],3);  
% CFZhat = quantile(CFZmcmc,[0.05,.14,.5,.86,.95],3);
% 
% % And finally, create the figure...
% color_1 = [51,  102, 255]./255;
% color_2 = [255, 102, 0]./255;
% color_3 = [50,  168, 82]./255; 
% color_4 = [106, 90,  205]./255; 
% 
% alpha = 0.2;
% hmin = 12; % forecast horizon: 12 quarters/3 years.
% dplot = date(date>date_lastsample-calmonths(3*hmin));
% idx_plot = sum(datenum(date)==datenum(dplot)',2)==1;
% idx_plot2 = sum(datenum(date)==datenum( dplot(dplot<=date_lastsample))',2)==1;
% date_cf = date(idx_plot);
% xgraph = [date_cf',fliplr(date_cf')];
% b = 0; a = 0;
% 
% if ~isempty(PLOTvars)
%     
%     [~,plN]     = ismember(PLOTvars,VarsY);
%     Vars        = VarsY(plN);
%     
% else %plot all
%     plN         = 1:n;
%     Vars        = VarsY;
% end    
% 
% for i = plN
%     if mod(b,3)==0
%         a = a + 1;
%         b = 0;
%     end
%     hfig = figure(a);
%     
%     subplot(1,3,b+1)
%     hold on
%     
%     Y_1 = [CFhat(idx_plot,i,1)', fliplr(CFhat(idx_plot,i,end)')];
%     bounds = fill(xgraph,Y_1,color_2,'LineStyle','none','FaceAlpha',alpha,'EdgeAlpha',alpha);
%     set(get(get(bounds,'Annotation'),'LegendInformation'),'IconDisplayStyle','off');
%     p1=plot(date_cf,UCFhat(idx_plot,i,3),':','Color',color_3,'LineWidth', 1.3,'markersize',3);
% %     p3=plot(date_cf,CFZhat(idx_plot,i,3),'-.', 'Color',color_4,'LineWidth', 1.3,'markersize',3);
%     p2=plot(date_cf,CFhat(idx_plot,i,3), 'Color',color_1,'LineWidth', 1.3,'markersize',3);
%     plot(dplot,MPCfc(idx_plot,i),'k--','LineWidth', 1.3,'markersize',3)
%     
% %     if prior_dogmatic(i)==1
% %         trendhat = ones(length(UCFhat(idx_plot,i,3)),1)*mean(output.mu(:,i));
% %         p5=plot(date_cf,trendhat,'r--','LineWidth', 1.3,'markersize',3) ; 
% %     end 
%     
%     p4=plot(date(idx_plot2),MPCfc(idx_plot2,i),'k','LineWidth', 1.3,'markersize',3,'HandleVisibility','off');
%     title(VarsY{i},'interpreter','latex')
% %    ylim([min(-2*abs(mean(output.mu(:,i))),-2) max(2*abs(mean(output.mu(:,i))),2)])
%     grid on
%     hold off
%     b = b+1;
%     if mod(b,3)==0
%         
%         %legend
% %         if prior_dogmatic(i)==1
% %             legend([p1 p2 p4 p5],{'Unconditional','Conditional','MPC','Trend'},'Fontsize',9,'Location','SouthWest','interpreter','latex','box','off')
% % %             legend([p1 p2 p3 p4 p5],{'Unconditional','Conditional','Conditional NPU','MPC','Trend'},'Fontsize',9,'Location','SouthWest','interpreter','latex','box','off')
% %         else
%             legend([p1 p2 p4],{'Unconditional','Conditional','MPC'},'Fontsize',9,'Location','SouthWest','interpreter','latex','box','off')
% %             legend([p1 p2 p3 p4],{'Unconditional','Conditional','Conditional NPU','MPC'},'Fontsize',9,'Location','SouthWest','interpreter','latex','box','off')
% %         end
%         
%         set(gcf,'PaperPositionMode','auto')
%         set(hfig, 'Position', [30 50 750 400])
%         hfig = tightfig(hfig) ;
%         print(hfig, strcat('forecast_',num2str(a)) , '-painters' ,'-dpdf')
%         close 
%     end
% end 

% % 
% % %% Plot prior vs posteriors of the trends and save them as pdfs
% % b = 0; a = 0;
% % for i = plN
% %     if mod(b,3)==0
% %         a = a + 1;
% %         b = 0;
% %     end
% %     hfig = figure(a);
% %     subplot(1,3,b+1)
% %     hold on
% %     xeval = linspace(input.prior.trend_pm(i,end) - 4*sqrt(input.prior.trend_pV(i,end)),...
% %         input.prior.trend_pm(i,end) + 4*sqrt(input.prior.trend_pV(i,end)),100);
% %     plot(xeval,normpdf(xeval,input.prior.trend_pm(i,end),...
% %         sqrt(input.prior.trend_pV(i,end))),'LineWidth', 1.3,'markersize',3);
% %     histogram(output.mu(:,i),20,'Normalization','pdf')
% %     title(VarsY{i},'interpreter','latex')
% %     hold off
% %     b = b+1;
% %     if mod(b,3)==0
% %         set(gcf,'PaperPositionMode','auto')
% %         set(hfig, 'Position', [30 50 750 400])
% %         hfig = tightfig(hfig) ;
% %         print(hfig, strcat('output/trendposterior_',num2str(a),'_',RUN_ID) , '-painters' ,'-dpdf')
% %         close
% %     end
% % end
