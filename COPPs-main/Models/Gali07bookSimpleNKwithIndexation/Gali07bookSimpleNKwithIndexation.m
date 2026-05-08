%
% Status : main Dynare file
%
% Warning : this file is generated automatically by Dynare
%           from model file (.mod)

if isoctave || matlab_ver_less_than('8.6')
    clear all
else
    clearvars -global
    clear_persistent_variables(fileparts(which('dynare')), false)
end
tic0 = tic;
% Save empty dates and dseries objects in memory.
dates('initialize');
dseries('initialize');
% Define global variables.
global M_ options_ oo_ estim_params_ bayestopt_ dataset_ dataset_info estimation_info ys0_ ex0_
options_ = [];
M_.fname = 'Gali07bookSimpleNKwithIndexation';
M_.dynare_version = '4.5.6';
oo_.dynare_version = '4.5.6';
options_.dynare_version = '4.5.6';
%
% Some global variables initialization
%
global_initialization;
diary off;
diary('Gali07bookSimpleNKwithIndexation.log');
M_.exo_names = 'etaa';
M_.exo_names_tex = 'etaa';
M_.exo_names_long = 'etaa';
M_.exo_names = char(M_.exo_names, 'etau');
M_.exo_names_tex = char(M_.exo_names_tex, 'etau');
M_.exo_names_long = char(M_.exo_names_long, 'etau');
M_.exo_names = char(M_.exo_names, 'etag');
M_.exo_names_tex = char(M_.exo_names_tex, 'etag');
M_.exo_names_long = char(M_.exo_names_long, 'etag');
M_.exo_names = char(M_.exo_names, 'etamp');
M_.exo_names_tex = char(M_.exo_names_tex, 'etamp');
M_.exo_names_long = char(M_.exo_names_long, 'etamp');
M_.endo_names = 'r';
M_.endo_names_tex = 'r';
M_.endo_names_long = 'r';
M_.endo_names = char(M_.endo_names, 'c');
M_.endo_names_tex = char(M_.endo_names_tex, 'c');
M_.endo_names_long = char(M_.endo_names_long, 'c');
M_.endo_names = char(M_.endo_names, 'y');
M_.endo_names_tex = char(M_.endo_names_tex, 'y');
M_.endo_names_long = char(M_.endo_names_long, 'y');
M_.endo_names = char(M_.endo_names, 'mpn');
M_.endo_names_tex = char(M_.endo_names_tex, 'mpn');
M_.endo_names_long = char(M_.endo_names_long, 'mpn');
M_.endo_names = char(M_.endo_names, 'rw');
M_.endo_names_tex = char(M_.endo_names_tex, 'rw');
M_.endo_names_long = char(M_.endo_names_long, 'rw');
M_.endo_names = char(M_.endo_names, 'mctild');
M_.endo_names_tex = char(M_.endo_names_tex, 'mctild');
M_.endo_names_long = char(M_.endo_names_long, 'mctild');
M_.endo_names = char(M_.endo_names, 'mchat');
M_.endo_names_tex = char(M_.endo_names_tex, 'mchat');
M_.endo_names_long = char(M_.endo_names_long, 'mchat');
M_.endo_names = char(M_.endo_names, 'n');
M_.endo_names_tex = char(M_.endo_names_tex, 'n');
M_.endo_names_long = char(M_.endo_names_long, 'n');
M_.endo_names = char(M_.endo_names, 'pinf');
M_.endo_names_tex = char(M_.endo_names_tex, 'pinf');
M_.endo_names_long = char(M_.endo_names_long, 'pinf');
M_.endo_names = char(M_.endo_names, 'rr');
M_.endo_names_tex = char(M_.endo_names_tex, 'rr');
M_.endo_names_long = char(M_.endo_names_long, 'rr');
M_.endo_names = char(M_.endo_names, 'yn');
M_.endo_names_tex = char(M_.endo_names_tex, 'yn');
M_.endo_names_long = char(M_.endo_names_long, 'yn');
M_.endo_names = char(M_.endo_names, 'ye');
M_.endo_names_tex = char(M_.endo_names_tex, 'ye');
M_.endo_names_long = char(M_.endo_names_long, 'ye');
M_.endo_names = char(M_.endo_names, 'yngap');
M_.endo_names_tex = char(M_.endo_names_tex, 'yngap');
M_.endo_names_long = char(M_.endo_names_long, 'yngap');
M_.endo_names = char(M_.endo_names, 'yegap');
M_.endo_names_tex = char(M_.endo_names_tex, 'yegap');
M_.endo_names_long = char(M_.endo_names_long, 'yegap');
M_.endo_names = char(M_.endo_names, 'rn');
M_.endo_names_tex = char(M_.endo_names_tex, 'rn');
M_.endo_names_long = char(M_.endo_names_long, 'rn');
M_.endo_names = char(M_.endo_names, 're');
M_.endo_names_tex = char(M_.endo_names_tex, 're');
M_.endo_names_long = char(M_.endo_names_long, 're');
M_.endo_names = char(M_.endo_names, 'a');
M_.endo_names_tex = char(M_.endo_names_tex, 'a');
M_.endo_names_long = char(M_.endo_names_long, 'a');
M_.endo_names = char(M_.endo_names, 'u');
M_.endo_names_tex = char(M_.endo_names_tex, 'u');
M_.endo_names_long = char(M_.endo_names_long, 'u');
M_.endo_names = char(M_.endo_names, 'g');
M_.endo_names_tex = char(M_.endo_names_tex, 'g');
M_.endo_names_long = char(M_.endo_names_long, 'g');
M_.endo_names = char(M_.endo_names, 'pinfqd');
M_.endo_names_tex = char(M_.endo_names_tex, 'pinfqd');
M_.endo_names_long = char(M_.endo_names_long, 'pinfqd');
M_.endo_names = char(M_.endo_names, 'pinfqdobs');
M_.endo_names_tex = char(M_.endo_names_tex, 'pinfqdobs');
M_.endo_names_long = char(M_.endo_names_long, 'pinfqdobs');
M_.endo_names = char(M_.endo_names, 'yegapobs');
M_.endo_names_tex = char(M_.endo_names_tex, 'yegapobs');
M_.endo_names_long = char(M_.endo_names_long, 'yegapobs');
M_.endo_partitions = struct();
M_.param_names = 'beta';
M_.param_names_tex = 'beta';
M_.param_names_long = 'beta';
M_.param_names = char(M_.param_names, 'phi');
M_.param_names_tex = char(M_.param_names_tex, 'phi');
M_.param_names_long = char(M_.param_names_long, 'phi');
M_.param_names = char(M_.param_names, 'theta');
M_.param_names_tex = char(M_.param_names_tex, 'theta');
M_.param_names_long = char(M_.param_names_long, 'theta');
M_.param_names = char(M_.param_names, 'alpha');
M_.param_names_tex = char(M_.param_names_tex, 'alpha');
M_.param_names_long = char(M_.param_names_long, 'alpha');
M_.param_names = char(M_.param_names, 'epsilon');
M_.param_names_tex = char(M_.param_names_tex, 'epsilon');
M_.param_names_long = char(M_.param_names_long, 'epsilon');
M_.param_names = char(M_.param_names, 'sigma');
M_.param_names_tex = char(M_.param_names_tex, 'sigma');
M_.param_names_long = char(M_.param_names_long, 'sigma');
M_.param_names = char(M_.param_names, 'phipinf');
M_.param_names_tex = char(M_.param_names_tex, 'phipinf');
M_.param_names_long = char(M_.param_names_long, 'phipinf');
M_.param_names = char(M_.param_names, 'phiygap');
M_.param_names_tex = char(M_.param_names_tex, 'phiygap');
M_.param_names_long = char(M_.param_names_long, 'phiygap');
M_.param_names = char(M_.param_names, 'rhou');
M_.param_names_tex = char(M_.param_names_tex, 'rhou');
M_.param_names_long = char(M_.param_names_long, 'rhou');
M_.param_names = char(M_.param_names, 'rhog');
M_.param_names_tex = char(M_.param_names_tex, 'rhog');
M_.param_names_long = char(M_.param_names_long, 'rhog');
M_.param_names = char(M_.param_names, 'rhoa');
M_.param_names_tex = char(M_.param_names_tex, 'rhoa');
M_.param_names_long = char(M_.param_names_long, 'rhoa');
M_.param_names = char(M_.param_names, 'phir');
M_.param_names_tex = char(M_.param_names_tex, 'phir');
M_.param_names_long = char(M_.param_names_long, 'phir');
M_.param_names = char(M_.param_names, 'TFP');
M_.param_names_tex = char(M_.param_names_tex, 'TFP');
M_.param_names_long = char(M_.param_names_long, 'TFP');
M_.param_names = char(M_.param_names, 'gs');
M_.param_names_tex = char(M_.param_names_tex, 'gs');
M_.param_names_long = char(M_.param_names_long, 'gs');
M_.param_names = char(M_.param_names, 'gamma');
M_.param_names_tex = char(M_.param_names_tex, 'gamma');
M_.param_names_long = char(M_.param_names_long, 'gamma');
M_.param_names = char(M_.param_names, 'bigtheta');
M_.param_names_tex = char(M_.param_names_tex, 'bigtheta');
M_.param_names_long = char(M_.param_names_long, 'bigtheta');
M_.param_names = char(M_.param_names, 'lambda');
M_.param_names_tex = char(M_.param_names_tex, 'lambda');
M_.param_names_long = char(M_.param_names_long, 'lambda');
M_.param_names = char(M_.param_names, 'mubar');
M_.param_names_tex = char(M_.param_names_tex, 'mubar');
M_.param_names_long = char(M_.param_names_long, 'mubar');
M_.param_names = char(M_.param_names, 'tau');
M_.param_names_tex = char(M_.param_names_tex, 'tau');
M_.param_names_long = char(M_.param_names_long, 'tau');
M_.param_names = char(M_.param_names, 'Yss');
M_.param_names_tex = char(M_.param_names_tex, 'Yss');
M_.param_names_long = char(M_.param_names_long, 'Yss');
M_.param_names = char(M_.param_names, 'Gss');
M_.param_names_tex = char(M_.param_names_tex, 'Gss');
M_.param_names_long = char(M_.param_names_long, 'Gss');
M_.param_names = char(M_.param_names, 'Css');
M_.param_names_tex = char(M_.param_names_tex, 'Css');
M_.param_names_long = char(M_.param_names_long, 'Css');
M_.param_partitions = struct();
M_.exo_det_nbr = 0;
M_.exo_nbr = 4;
M_.endo_nbr = 22;
M_.param_nbr = 22;
M_.orig_endo_nbr = 22;
M_.aux_vars = [];
options_.varobs = cell(1);
options_.varobs(1)  = {'yegapobs'};
options_.varobs(2)  = {'pinfqdobs'};
options_.varobs_id = [ 22 21  ];
M_.Sigma_e = zeros(4, 4);
M_.Correlation_matrix = eye(4, 4);
M_.H = 0;
M_.Correlation_matrix_ME = 1;
M_.sigma_e_is_diagonal = 1;
M_.det_shocks = [];
options_.linear = 1;
options_.block=0;
options_.bytecode=0;
options_.use_dll=0;
M_.hessian_eq_zero = 1;
erase_compiled_function('Gali07bookSimpleNKwithIndexation_static');
erase_compiled_function('Gali07bookSimpleNKwithIndexation_dynamic');
M_.orig_eq_nbr = 22;
M_.eq_nbr = 22;
M_.ramsey_eq_nbr = 0;
M_.set_auxiliary_variables = exist(['./' M_.fname '_set_auxiliary_variables.m'], 'file') == 2;
M_.lead_lag_incidence = [
 0 5 0;
 0 6 27;
 0 7 0;
 0 8 0;
 0 9 0;
 0 10 0;
 0 11 0;
 0 12 0;
 1 13 28;
 0 14 0;
 0 15 29;
 0 16 30;
 0 17 0;
 0 18 0;
 0 19 0;
 0 20 0;
 2 21 0;
 3 22 0;
 4 23 31;
 0 24 0;
 0 25 0;
 0 26 0;]';
M_.nstatic = 15;
M_.nfwrd   = 3;
M_.npred   = 2;
M_.nboth   = 2;
M_.nsfwrd   = 5;
M_.nspred   = 4;
M_.ndynamic   = 7;
M_.equations_tags = {
};
M_.static_and_dynamic_models_differ = 0;
M_.exo_names_orig_ord = [1:4];
M_.maximum_lag = 1;
M_.maximum_lead = 1;
M_.maximum_endo_lag = 1;
M_.maximum_endo_lead = 1;
oo_.steady_state = zeros(22, 1);
M_.maximum_exo_lag = 0;
M_.maximum_exo_lead = 0;
oo_.exo_steady_state = zeros(4, 1);
M_.params = NaN(22, 1);
M_.NNZDerivatives = [72; 0; -1];
M_.params( 1 ) = 0.99;
beta = M_.params( 1 );
M_.params( 2 ) = 1;
phi = M_.params( 2 );
M_.params( 3 ) = 0.666;
theta = M_.params( 3 );
M_.params( 4 ) = 0.3333;
alpha = M_.params( 4 );
M_.params( 5 ) = 6;
epsilon = M_.params( 5 );
M_.params( 6 ) = 1;
sigma = M_.params( 6 );
M_.params( 7 ) = 1.5;
phipinf = M_.params( 7 );
M_.params( 8 ) = 0.125;
phiygap = M_.params( 8 );
M_.params( 9 ) = 0.9;
rhou = M_.params( 9 );
M_.params( 10 ) = 0.9;
rhog = M_.params( 10 );
M_.params( 11 ) = 0.9;
rhoa = M_.params( 11 );
M_.params( 12 ) = 0;
phir = M_.params( 12 );
M_.params( 13 ) = 1;
TFP = M_.params( 13 );
M_.params( 14 ) = 0.2;
gs = M_.params( 14 );
M_.params( 15 ) = 0;
gamma = M_.params( 15 );
M_.params( 16 ) = (1-M_.params(4))/(1-M_.params(4)+M_.params(4)*M_.params(5));
bigtheta = M_.params( 16 );
M_.params( 17 ) = (1-M_.params(3)*M_.params(1))*(1-M_.params(3))/M_.params(3)*M_.params(16);
lambda = M_.params( 17 );
M_.params( 18 ) = M_.params(5)/(M_.params(5)-1);
mubar = M_.params( 18 );
M_.params( 19 ) = (M_.params(18)-1)/M_.params(18);
tau = M_.params( 19 );
M_.params( 20 ) = M_.params(13)*((1-M_.params(4))*(1-M_.params(14))^(-M_.params(6))/(M_.params(18)*(1-M_.params(19))))^((M_.params(4)+M_.params(2))/(M_.params(4)+M_.params(2)+(1-M_.params(4))*M_.params(6)));
Yss = M_.params( 20 );
M_.params( 21 ) = M_.params(14)*M_.params(20);
Gss = M_.params( 21 );
M_.params( 22 ) = M_.params(20)-M_.params(21);
Css = M_.params( 22 );
steady;
oo_.dr.eigval = check(M_,options_,oo_);
%
% SHOCKS instructions
%
M_.exo_det_length = 0;
M_.Sigma_e(1, 1) = (0)^2;
M_.Sigma_e(2, 2) = (1)^2;
M_.Sigma_e(3, 3) = (0)^2;
M_.Sigma_e(4, 4) = (0)^2;
options_.irf = 200;
options_.nograph = 1;
options_.noprint = 1;
var_list_ = char();
info = stoch_simul(var_list_);
options_.datafile = 'etauData.xlsx';
var_list_ = char();
options_.smoother = 1;
options_.order = 1;
[oo_,M_,options_,bayestopt_]=evaluate_smoother('calibration',var_list_,M_,oo_,options_,bayestopt_,estim_params_);
save('Gali07bookSimpleNKwithIndexation_results.mat', 'oo_', 'M_', 'options_');
if exist('estim_params_', 'var') == 1
  save('Gali07bookSimpleNKwithIndexation_results.mat', 'estim_params_', '-append');
end
if exist('bayestopt_', 'var') == 1
  save('Gali07bookSimpleNKwithIndexation_results.mat', 'bayestopt_', '-append');
end
if exist('dataset_', 'var') == 1
  save('Gali07bookSimpleNKwithIndexation_results.mat', 'dataset_', '-append');
end
if exist('estimation_info', 'var') == 1
  save('Gali07bookSimpleNKwithIndexation_results.mat', 'estimation_info', '-append');
end
if exist('dataset_info', 'var') == 1
  save('Gali07bookSimpleNKwithIndexation_results.mat', 'dataset_info', '-append');
end
if exist('oo_recursive_', 'var') == 1
  save('Gali07bookSimpleNKwithIndexation_results.mat', 'oo_recursive_', '-append');
end


disp(['Total computing time : ' dynsec2hms(toc(tic0)) ]);
if ~isempty(lastwarn)
  disp('Note: warning(s) encountered in MATLAB/Octave code')
end
diary off
