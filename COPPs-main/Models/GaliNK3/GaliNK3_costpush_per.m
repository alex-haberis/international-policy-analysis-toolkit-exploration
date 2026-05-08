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
M_.fname = 'GaliNK3_costpush_per';
M_.dynare_version = '4.5.6';
oo_.dynare_version = '4.5.6';
options_.dynare_version = '4.5.6';
%
% Some global variables initialization
%
global_initialization;
diary off;
diary('GaliNK3_costpush_per.log');
M_.exo_names = 'er';
M_.exo_names_tex = 'er';
M_.exo_names_long = 'er';
M_.exo_names = char(M_.exo_names, 'eps_a');
M_.exo_names_tex = char(M_.exo_names_tex, 'eps\_a');
M_.exo_names_long = char(M_.exo_names_long, 'eps_a');
M_.exo_names = char(M_.exo_names, 'eps_ui');
M_.exo_names_tex = char(M_.exo_names_tex, 'eps\_ui');
M_.exo_names_long = char(M_.exo_names_long, 'eps_ui');
M_.exo_names = char(M_.exo_names, 'eps_up');
M_.exo_names_tex = char(M_.exo_names_tex, 'eps\_up');
M_.exo_names_long = char(M_.exo_names_long, 'eps_up');
M_.endo_names = 'i';
M_.endo_names_tex = 'i';
M_.endo_names_long = 'i';
M_.endo_names = char(M_.endo_names, 'pi');
M_.endo_names_tex = char(M_.endo_names_tex, 'pi');
M_.endo_names_long = char(M_.endo_names_long, 'pi');
M_.endo_names = char(M_.endo_names, 'og');
M_.endo_names_tex = char(M_.endo_names_tex, 'og');
M_.endo_names_long = char(M_.endo_names_long, 'og');
M_.endo_names = char(M_.endo_names, 'rn');
M_.endo_names_tex = char(M_.endo_names_tex, 'rn');
M_.endo_names_long = char(M_.endo_names_long, 'rn');
M_.endo_names = char(M_.endo_names, 'a');
M_.endo_names_tex = char(M_.endo_names_tex, 'a');
M_.endo_names_long = char(M_.endo_names_long, 'a');
M_.endo_names = char(M_.endo_names, 'r');
M_.endo_names_tex = char(M_.endo_names_tex, 'r');
M_.endo_names_long = char(M_.endo_names_long, 'r');
M_.endo_names = char(M_.endo_names, 'pinf');
M_.endo_names_tex = char(M_.endo_names_tex, 'pinf');
M_.endo_names_long = char(M_.endo_names_long, 'pinf');
M_.endo_names = char(M_.endo_names, 'dr');
M_.endo_names_tex = char(M_.endo_names_tex, 'dr');
M_.endo_names_long = char(M_.endo_names_long, 'dr');
M_.endo_names = char(M_.endo_names, 'r_ann');
M_.endo_names_tex = char(M_.endo_names_tex, 'r\_ann');
M_.endo_names_long = char(M_.endo_names_long, 'r_ann');
M_.endo_names = char(M_.endo_names, 'pinf_4q');
M_.endo_names_tex = char(M_.endo_names_tex, 'pinf\_4q');
M_.endo_names_long = char(M_.endo_names_long, 'pinf_4q');
M_.endo_names = char(M_.endo_names, 'rr');
M_.endo_names_tex = char(M_.endo_names_tex, 'rr');
M_.endo_names_long = char(M_.endo_names_long, 'rr');
M_.endo_names = char(M_.endo_names, 'rr_ann');
M_.endo_names_tex = char(M_.endo_names_tex, 'rr\_ann');
M_.endo_names_long = char(M_.endo_names_long, 'rr_ann');
M_.endo_names = char(M_.endo_names, 'ui');
M_.endo_names_tex = char(M_.endo_names_tex, 'ui');
M_.endo_names_long = char(M_.endo_names_long, 'ui');
M_.endo_names = char(M_.endo_names, 'up');
M_.endo_names_tex = char(M_.endo_names_tex, 'up');
M_.endo_names_long = char(M_.endo_names_long, 'up');
M_.endo_names = char(M_.endo_names, 'pinf_ann');
M_.endo_names_tex = char(M_.endo_names_tex, 'pinf\_ann');
M_.endo_names_long = char(M_.endo_names_long, 'pinf_ann');
M_.endo_names = char(M_.endo_names, 'rn_ann');
M_.endo_names_tex = char(M_.endo_names_tex, 'rn\_ann');
M_.endo_names_long = char(M_.endo_names_long, 'rn_ann');
M_.endo_names = char(M_.endo_names, 'AUX_ENDO_LAG_6_1');
M_.endo_names_tex = char(M_.endo_names_tex, 'AUX\_ENDO\_LAG\_6\_1');
M_.endo_names_long = char(M_.endo_names_long, 'AUX_ENDO_LAG_6_1');
M_.endo_names = char(M_.endo_names, 'AUX_ENDO_LAG_6_2');
M_.endo_names_tex = char(M_.endo_names_tex, 'AUX\_ENDO\_LAG\_6\_2');
M_.endo_names_long = char(M_.endo_names_long, 'AUX_ENDO_LAG_6_2');
M_.endo_partitions = struct();
M_.param_names = 'beta';
M_.param_names_tex = 'beta';
M_.param_names_long = 'beta';
M_.param_names = char(M_.param_names, 'epsilon');
M_.param_names_tex = char(M_.param_names_tex, 'epsilon');
M_.param_names_long = char(M_.param_names_long, 'epsilon');
M_.param_names = char(M_.param_names, 'theta');
M_.param_names_tex = char(M_.param_names_tex, 'theta');
M_.param_names_long = char(M_.param_names_long, 'theta');
M_.param_names = char(M_.param_names, 'sigma');
M_.param_names_tex = char(M_.param_names_tex, 'sigma');
M_.param_names_long = char(M_.param_names_long, 'sigma');
M_.param_names = char(M_.param_names, 'rho');
M_.param_names_tex = char(M_.param_names_tex, 'rho');
M_.param_names_long = char(M_.param_names_long, 'rho');
M_.param_names = char(M_.param_names, 'phi');
M_.param_names_tex = char(M_.param_names_tex, 'phi');
M_.param_names_long = char(M_.param_names_long, 'phi');
M_.param_names = char(M_.param_names, 'alpha');
M_.param_names_tex = char(M_.param_names_tex, 'alpha');
M_.param_names_long = char(M_.param_names_long, 'alpha');
M_.param_names = char(M_.param_names, 'phi_pi');
M_.param_names_tex = char(M_.param_names_tex, 'phi\_pi');
M_.param_names_long = char(M_.param_names_long, 'phi_pi');
M_.param_names = char(M_.param_names, 'phi_y');
M_.param_names_tex = char(M_.param_names_tex, 'phi\_y');
M_.param_names_long = char(M_.param_names_long, 'phi_y');
M_.param_names = char(M_.param_names, 'eta');
M_.param_names_tex = char(M_.param_names_tex, 'eta');
M_.param_names_long = char(M_.param_names_long, 'eta');
M_.param_names = char(M_.param_names, 'PSI_yan');
M_.param_names_tex = char(M_.param_names_tex, 'PSI\_yan');
M_.param_names_long = char(M_.param_names_long, 'PSI_yan');
M_.param_names = char(M_.param_names, 'THETA');
M_.param_names_tex = char(M_.param_names_tex, 'THETA');
M_.param_names_long = char(M_.param_names_long, 'THETA');
M_.param_names = char(M_.param_names, 'lambda');
M_.param_names_tex = char(M_.param_names_tex, 'lambda');
M_.param_names_long = char(M_.param_names_long, 'lambda');
M_.param_names = char(M_.param_names, 'kappa');
M_.param_names_tex = char(M_.param_names_tex, 'kappa');
M_.param_names_long = char(M_.param_names_long, 'kappa');
M_.param_names = char(M_.param_names, 'rho_v');
M_.param_names_tex = char(M_.param_names_tex, 'rho\_v');
M_.param_names_long = char(M_.param_names_long, 'rho_v');
M_.param_names = char(M_.param_names, 'rho_a');
M_.param_names_tex = char(M_.param_names_tex, 'rho\_a');
M_.param_names_long = char(M_.param_names_long, 'rho_a');
M_.param_names = char(M_.param_names, 'sder');
M_.param_names_tex = char(M_.param_names_tex, 'sder');
M_.param_names_long = char(M_.param_names_long, 'sder');
M_.param_names = char(M_.param_names, 'rho_u');
M_.param_names_tex = char(M_.param_names_tex, 'rho\_u');
M_.param_names_long = char(M_.param_names_long, 'rho_u');
M_.param_partitions = struct();
M_.exo_det_nbr = 0;
M_.exo_nbr = 4;
M_.endo_nbr = 18;
M_.param_nbr = 18;
M_.orig_endo_nbr = 16;
M_.aux_vars(1).endo_index = 17;
M_.aux_vars(1).type = 1;
M_.aux_vars(1).orig_index = 7;
M_.aux_vars(1).orig_lead_lag = -1;
M_.aux_vars(2).endo_index = 18;
M_.aux_vars(2).type = 1;
M_.aux_vars(2).orig_index = 7;
M_.aux_vars(2).orig_lead_lag = -2;
options_.varobs = cell(1);
options_.varobs(1)  = {'r'};
options_.varobs(2)  = {'pinf'};
options_.varobs(3)  = {'og'};
options_.varobs(4)  = {'dr'};
options_.varobs_id = [ 6 7 3 8  ];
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
erase_compiled_function('GaliNK3_costpush_per_static');
erase_compiled_function('GaliNK3_costpush_per_dynamic');
M_.orig_eq_nbr = 16;
M_.eq_nbr = 18;
M_.ramsey_eq_nbr = 0;
M_.set_auxiliary_variables = exist(['./' M_.fname '_set_auxiliary_variables.m'], 'file') == 2;
M_.lead_lag_incidence = [
 0 7 0;
 0 8 25;
 0 9 26;
 0 10 0;
 1 11 0;
 2 12 0;
 3 13 0;
 0 14 0;
 0 15 0;
 0 16 0;
 0 17 0;
 0 18 0;
 0 19 0;
 4 20 0;
 0 21 0;
 0 22 0;
 5 23 0;
 6 24 0;]';
M_.nstatic = 10;
M_.nfwrd   = 2;
M_.npred   = 6;
M_.nboth   = 0;
M_.nsfwrd   = 2;
M_.nspred   = 6;
M_.ndynamic   = 8;
M_.equations_tags = {
};
M_.static_and_dynamic_models_differ = 0;
M_.exo_names_orig_ord = [1:4];
M_.maximum_lag = 1;
M_.maximum_lead = 1;
M_.maximum_endo_lag = 1;
M_.maximum_endo_lead = 1;
oo_.steady_state = zeros(18, 1);
M_.maximum_exo_lag = 0;
M_.maximum_exo_lead = 0;
oo_.exo_steady_state = zeros(4, 1);
M_.params = NaN(18, 1);
M_.NNZDerivatives = [51; 0; -1];
M_.params( 1 ) = 0.99;
beta = M_.params( 1 );
M_.params( 4 ) = 1;
sigma = M_.params( 4 );
M_.params( 6 ) = 1;
phi = M_.params( 6 );
M_.params( 7 ) = 0.3333333333333333;
alpha = M_.params( 7 );
M_.params( 2 ) = 6;
epsilon = M_.params( 2 );
M_.params( 10 ) = 4;
eta = M_.params( 10 );
M_.params( 3 ) = 0.6666666666666666;
theta = M_.params( 3 );
M_.params( 8 ) = 1.5;
phi_pi = M_.params( 8 );
M_.params( 9 ) = 0.125;
phi_y = M_.params( 9 );
M_.params( 11 ) = (1+M_.params(6))/(M_.params(7)+M_.params(6)+M_.params(4)*(1-M_.params(7)));
PSI_yan = M_.params( 11 );
M_.params( 12 ) = (1-M_.params(7))/(1-M_.params(7)+M_.params(7)*M_.params(2));
THETA = M_.params( 12 );
M_.params( 13 ) = (1-M_.params(3))*(1-M_.params(3)*M_.params(1))*M_.params(12)/M_.params(3);
lambda = M_.params( 13 );
M_.params( 14 ) = M_.params(13)*(M_.params(4)+(M_.params(6)+M_.params(7))/(1-M_.params(7)));
kappa = M_.params( 14 );
M_.params( 5 ) = 1;
rho = M_.params( 5 );
M_.params( 15 ) = 0.5;
rho_v = M_.params( 15 );
M_.params( 16 ) = 0.9;
rho_a = M_.params( 16 );
M_.params( 17 ) = 0.0625;
sder = M_.params( 17 );
M_.params( 18 ) = 0.8;
rho_u = M_.params( 18 );
oo_.dr.eigval = check(M_,options_,oo_);
%
% SHOCKS instructions
%
M_.exo_det_length = 0;
M_.Sigma_e(1, 1) = 0;
M_.Sigma_e(2, 2) = 0;
M_.Sigma_e(3, 3) = 0;
M_.Sigma_e(4, 4) = 1;
options_.irf = 200;
options_.nograph = 1;
options_.noprint = 1;
var_list_ = char();
info = stoch_simul(var_list_);
options_.datafile = 'baseline_costpush_per.xlsx';
var_list_ = char();
options_.smoother = 1;
options_.order = 1;
[oo_,M_,options_,bayestopt_]=evaluate_smoother('calibration',var_list_,M_,oo_,options_,bayestopt_,estim_params_);
save('GaliNK3_costpush_per_results.mat', 'oo_', 'M_', 'options_');
if exist('estim_params_', 'var') == 1
  save('GaliNK3_costpush_per_results.mat', 'estim_params_', '-append');
end
if exist('bayestopt_', 'var') == 1
  save('GaliNK3_costpush_per_results.mat', 'bayestopt_', '-append');
end
if exist('dataset_', 'var') == 1
  save('GaliNK3_costpush_per_results.mat', 'dataset_', '-append');
end
if exist('estimation_info', 'var') == 1
  save('GaliNK3_costpush_per_results.mat', 'estimation_info', '-append');
end
if exist('dataset_info', 'var') == 1
  save('GaliNK3_costpush_per_results.mat', 'dataset_info', '-append');
end
if exist('oo_recursive_', 'var') == 1
  save('GaliNK3_costpush_per_results.mat', 'oo_recursive_', '-append');
end


disp(['Total computing time : ' dynsec2hms(toc(tic0)) ]);
if ~isempty(lastwarn)
  disp('Note: warning(s) encountered in MATLAB/Octave code')
end
diary off
