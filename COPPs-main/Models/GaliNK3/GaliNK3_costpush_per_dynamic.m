function [residual, g1, g2, g3] = GaliNK3_costpush_per_dynamic(y, x, params, steady_state, it_)
%
% Status : Computes dynamic model for Dynare
%
% Inputs :
%   y         [#dynamic variables by 1] double    vector of endogenous variables in the order stored
%                                                 in M_.lead_lag_incidence; see the Manual
%   x         [nperiods by M_.exo_nbr] double     matrix of exogenous variables (in declaration order)
%                                                 for all simulation periods
%   steady_state  [M_.endo_nbr by 1] double       vector of steady state values
%   params    [M_.param_nbr by 1] double          vector of parameter values in declaration order
%   it_       scalar double                       time period for exogenous variables for which to evaluate the model
%
% Outputs:
%   residual  [M_.endo_nbr by 1] double    vector of residuals of the dynamic model equations in order of 
%                                          declaration of the equations.
%                                          Dynare may prepend auxiliary equations, see M_.aux_vars
%   g1        [M_.endo_nbr by #dynamic variables] double    Jacobian matrix of the dynamic model equations;
%                                                           rows: equations in order of declaration
%                                                           columns: variables in order stored in M_.lead_lag_incidence followed by the ones in M_.exo_names
%   g2        [M_.endo_nbr by (#dynamic variables)^2] double   Hessian matrix of the dynamic model equations;
%                                                              rows: equations in order of declaration
%                                                              columns: variables in order stored in M_.lead_lag_incidence followed by the ones in M_.exo_names
%   g3        [M_.endo_nbr by (#dynamic variables)^3] double   Third order derivative matrix of the dynamic model equations;
%                                                              rows: equations in order of declaration
%                                                              columns: variables in order stored in M_.lead_lag_incidence followed by the ones in M_.exo_names
%
%
% Warning : this file is generated automatically by Dynare
%           from model file (.mod)

%
% Model equations
%

residual = zeros(18, 1);
lhs =y(7);
rhs =params(8)*y(8)+params(9)*y(9)+params(17)*x(it_, 1);
residual(1)= lhs-rhs;
lhs =y(9);
rhs =y(26)-1/params(4)*(y(7)-y(25)-y(10));
residual(2)= lhs-rhs;
lhs =y(8);
rhs =y(25)*params(1)+y(9)*params(14)+y(19)+y(20);
residual(3)= lhs-rhs;
lhs =y(10);
rhs =(-y(11));
residual(4)= lhs-rhs;
lhs =y(11);
rhs =params(16)*y(1)+x(it_, 2);
residual(5)= lhs-rhs;
lhs =y(19);
rhs =x(it_, 3);
residual(6)= lhs-rhs;
lhs =y(20);
rhs =params(18)*y(4)+x(it_, 4);
residual(7)= lhs-rhs;
lhs =y(12);
rhs =y(7);
residual(8)= lhs-rhs;
lhs =y(13);
rhs =y(8);
residual(9)= lhs-rhs;
lhs =y(14);
rhs =y(12)-y(2);
residual(10)= lhs-rhs;
lhs =y(15);
rhs =y(12)*4;
residual(11)= lhs-rhs;
lhs =y(16);
rhs =y(13)+y(3)+y(5)+y(6);
residual(12)= lhs-rhs;
lhs =y(17);
rhs =y(12)-y(25);
residual(13)= lhs-rhs;
lhs =y(18);
rhs =4*y(17);
residual(14)= lhs-rhs;
lhs =y(21);
rhs =y(13)*4;
residual(15)= lhs-rhs;
lhs =y(22);
rhs =y(10)*4;
residual(16)= lhs-rhs;
lhs =y(23);
rhs =y(3);
residual(17)= lhs-rhs;
lhs =y(24);
rhs =y(5);
residual(18)= lhs-rhs;
if nargout >= 2,
  g1 = zeros(18, 30);

  %
  % Jacobian matrix
  %

  g1(1,7)=1;
  g1(1,8)=(-params(8));
  g1(1,9)=(-params(9));
  g1(1,27)=(-params(17));
  g1(2,7)=1/params(4);
  g1(2,25)=(-(1/params(4)));
  g1(2,9)=1;
  g1(2,26)=(-1);
  g1(2,10)=(-(1/params(4)));
  g1(3,8)=1;
  g1(3,25)=(-params(1));
  g1(3,9)=(-params(14));
  g1(3,19)=(-1);
  g1(3,20)=(-1);
  g1(4,10)=1;
  g1(4,11)=1;
  g1(5,1)=(-params(16));
  g1(5,11)=1;
  g1(5,28)=(-1);
  g1(6,19)=1;
  g1(6,29)=(-1);
  g1(7,4)=(-params(18));
  g1(7,20)=1;
  g1(7,30)=(-1);
  g1(8,7)=(-1);
  g1(8,12)=1;
  g1(9,8)=(-1);
  g1(9,13)=1;
  g1(10,2)=1;
  g1(10,12)=(-1);
  g1(10,14)=1;
  g1(11,12)=(-4);
  g1(11,15)=1;
  g1(12,3)=(-1);
  g1(12,13)=(-1);
  g1(12,16)=1;
  g1(12,5)=(-1);
  g1(12,6)=(-1);
  g1(13,25)=1;
  g1(13,12)=(-1);
  g1(13,17)=1;
  g1(14,17)=(-4);
  g1(14,18)=1;
  g1(15,13)=(-4);
  g1(15,21)=1;
  g1(16,10)=(-4);
  g1(16,22)=1;
  g1(17,3)=(-1);
  g1(17,23)=1;
  g1(18,5)=(-1);
  g1(18,24)=1;

if nargout >= 3,
  %
  % Hessian matrix
  %

  g2 = sparse([],[],[],18,900);
if nargout >= 4,
  %
  % Third order derivatives
  %

  g3 = sparse([],[],[],18,27000);
end
end
end
end
