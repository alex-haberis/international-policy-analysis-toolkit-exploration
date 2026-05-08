function [residual, g1, g2, g3] = Gali07bookSimpleNKwithIndex_gamma0pt5_dynamic(y, x, params, steady_state, it_)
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

residual = zeros(22, 1);
T34 = params(21)/params(20);
T83 = params(6)*params(20)/params(22);
T86 = params(4)+params(2)+(1-params(4))*T83;
T92 = (1-params(4))*params(6)*params(21)/params(22)/T86;
T94 = y(21)*(1+params(2))/T86+y(23)*T92;
lhs =y(5);
rhs =params(7)*y(13)+params(8)*y(17)+x(it_, 4);
residual(1)= lhs-rhs;
lhs =y(6);
rhs =y(27)-1/params(6)*(y(5)-y(28));
residual(2)= lhs-rhs;
lhs =y(7);
rhs =y(6)*params(22)/params(20)+T34*y(23);
residual(3)= lhs-rhs;
lhs =y(7);
rhs =y(21)+(1-params(4))*y(12);
residual(4)= lhs-rhs;
lhs =y(8);
rhs =y(21)-params(4)*y(12);
residual(5)= lhs-rhs;
lhs =y(9);
rhs =y(6)*params(6)+y(12)*params(2);
residual(6)= lhs-rhs;
lhs =y(11);
rhs =y(9)-y(8);
residual(7)= lhs-rhs;
lhs =y(10);
rhs =y(11)+y(22);
residual(8)= lhs-rhs;
lhs =y(13);
rhs =params(15)/(1+params(15)*params(1))*y(1)+y(28)*params(1)/(1+params(15)*params(1))+y(10)*params(17)/(1+params(15)*params(1));
residual(9)= lhs-rhs;
lhs =y(14);
rhs =y(5)-y(28);
residual(10)= lhs-rhs;
lhs =y(16);
rhs =T94;
residual(11)= lhs-rhs;
lhs =y(15);
rhs =T94-y(22)*(1-params(4))/T86;
residual(12)= lhs-rhs;
lhs =y(17);
rhs =y(7)-y(15);
residual(13)= lhs-rhs;
lhs =y(18);
rhs =y(7)-y(16);
residual(14)= lhs-rhs;
lhs =y(24);
rhs =y(13)-params(15)*y(1);
residual(15)= lhs-rhs;
lhs =y(19);
rhs =T83*(y(29)-y(15)-T34*(y(31)-y(23)));
residual(16)= lhs-rhs;
lhs =y(20);
rhs =T83*(y(30)-y(16)-T34*(y(31)-y(23)));
residual(17)= lhs-rhs;
lhs =y(22);
rhs =params(9)*y(3)+x(it_, 2);
residual(18)= lhs-rhs;
lhs =y(21);
rhs =params(11)*y(2)+x(it_, 1);
residual(19)= lhs-rhs;
lhs =y(23);
rhs =params(10)*y(4)+x(it_, 3);
residual(20)= lhs-rhs;
lhs =y(25);
rhs =y(24)+x(it_, 5);
residual(21)= lhs-rhs;
lhs =y(26);
rhs =y(18);
residual(22)= lhs-rhs;
if nargout >= 2,
  g1 = zeros(22, 36);

  %
  % Jacobian matrix
  %

  g1(1,5)=1;
  g1(1,13)=(-params(7));
  g1(1,17)=(-params(8));
  g1(1,35)=(-1);
  g1(2,5)=1/params(6);
  g1(2,6)=1;
  g1(2,27)=(-1);
  g1(2,28)=(-(1/params(6)));
  g1(3,6)=(-(params(22)/params(20)));
  g1(3,7)=1;
  g1(3,23)=(-T34);
  g1(4,7)=1;
  g1(4,12)=(-(1-params(4)));
  g1(4,21)=(-1);
  g1(5,8)=1;
  g1(5,12)=params(4);
  g1(5,21)=(-1);
  g1(6,6)=(-params(6));
  g1(6,9)=1;
  g1(6,12)=(-params(2));
  g1(7,8)=1;
  g1(7,9)=(-1);
  g1(7,11)=1;
  g1(8,10)=1;
  g1(8,11)=(-1);
  g1(8,22)=(-1);
  g1(9,10)=(-(params(17)/(1+params(15)*params(1))));
  g1(9,1)=(-(params(15)/(1+params(15)*params(1))));
  g1(9,13)=1;
  g1(9,28)=(-(params(1)/(1+params(15)*params(1))));
  g1(10,5)=(-1);
  g1(10,28)=1;
  g1(10,14)=1;
  g1(11,16)=1;
  g1(11,21)=(-((1+params(2))/T86));
  g1(11,23)=(-T92);
  g1(12,15)=1;
  g1(12,21)=(-((1+params(2))/T86));
  g1(12,22)=(1-params(4))/T86;
  g1(12,23)=(-T92);
  g1(13,7)=(-1);
  g1(13,15)=1;
  g1(13,17)=1;
  g1(14,7)=(-1);
  g1(14,16)=1;
  g1(14,18)=1;
  g1(15,1)=params(15);
  g1(15,13)=(-1);
  g1(15,24)=1;
  g1(16,15)=T83;
  g1(16,29)=(-T83);
  g1(16,19)=1;
  g1(16,23)=(-(T34*T83));
  g1(16,31)=(-(T83*(-T34)));
  g1(17,16)=T83;
  g1(17,30)=(-T83);
  g1(17,20)=1;
  g1(17,23)=(-(T34*T83));
  g1(17,31)=(-(T83*(-T34)));
  g1(18,3)=(-params(9));
  g1(18,22)=1;
  g1(18,33)=(-1);
  g1(19,2)=(-params(11));
  g1(19,21)=1;
  g1(19,32)=(-1);
  g1(20,4)=(-params(10));
  g1(20,23)=1;
  g1(20,34)=(-1);
  g1(21,24)=(-1);
  g1(21,25)=1;
  g1(21,36)=(-1);
  g1(22,18)=(-1);
  g1(22,26)=1;

if nargout >= 3,
  %
  % Hessian matrix
  %

  g2 = sparse([],[],[],22,1296);
if nargout >= 4,
  %
  % Third order derivatives
  %

  g3 = sparse([],[],[],22,46656);
end
end
end
end
