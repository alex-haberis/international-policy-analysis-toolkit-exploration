function [residual, g1, g2, g3] = Gali07bookSimpleNKwithIndex_gamma0pt5_static(y, x, params)
%
% Status : Computes static model for Dynare
%
% Inputs : 
%   y         [M_.endo_nbr by 1] double    vector of endogenous variables in declaration order
%   x         [M_.exo_nbr by 1] double     vector of exogenous variables in declaration order
%   params    [M_.param_nbr by 1] double   vector of parameter values in declaration order
%
% Outputs:
%   residual  [M_.endo_nbr by 1] double    vector of residuals of the static model equations 
%                                          in order of declaration of the equations.
%                                          Dynare may prepend or append auxiliary equations, see M_.aux_vars
%   g1        [M_.endo_nbr by M_.endo_nbr] double    Jacobian matrix of the static model equations;
%                                                       columns: variables in declaration order
%                                                       rows: equations in order of declaration
%   g2        [M_.endo_nbr by (M_.endo_nbr)^2] double   Hessian matrix of the static model equations;
%                                                       columns: variables in declaration order
%                                                       rows: equations in order of declaration
%   g3        [M_.endo_nbr by (M_.endo_nbr)^3] double   Third derivatives matrix of the static model equations;
%                                                       columns: variables in declaration order
%                                                       rows: equations in order of declaration
%
%
% Warning : this file is generated automatically by Dynare
%           from model file (.mod)

residual = zeros( 22, 1);

%
% Model equations
%

T83 = params(4)+params(2)+(1-params(4))*params(6)*params(20)/params(22);
T89 = (1-params(4))*params(6)*params(21)/params(22)/T83;
T91 = y(17)*(1+params(2))/T83+y(19)*T89;
lhs =y(1);
rhs =params(7)*y(9)+params(8)*y(13)+x(4);
residual(1)= lhs-rhs;
lhs =y(2);
rhs =y(2)-1/params(6)*(y(1)-y(9));
residual(2)= lhs-rhs;
lhs =y(3);
rhs =y(2)*params(22)/params(20)+params(21)/params(20)*y(19);
residual(3)= lhs-rhs;
lhs =y(3);
rhs =y(17)+(1-params(4))*y(8);
residual(4)= lhs-rhs;
lhs =y(4);
rhs =y(17)-params(4)*y(8);
residual(5)= lhs-rhs;
lhs =y(5);
rhs =y(2)*params(6)+y(8)*params(2);
residual(6)= lhs-rhs;
lhs =y(7);
rhs =y(5)-y(4);
residual(7)= lhs-rhs;
lhs =y(6);
rhs =y(7)+y(18);
residual(8)= lhs-rhs;
lhs =y(9);
rhs =y(9)*params(15)/(1+params(15)*params(1))+y(9)*params(1)/(1+params(15)*params(1))+y(6)*params(17)/(1+params(15)*params(1));
residual(9)= lhs-rhs;
lhs =y(10);
rhs =y(1)-y(9);
residual(10)= lhs-rhs;
lhs =y(12);
rhs =T91;
residual(11)= lhs-rhs;
lhs =y(11);
rhs =T91-y(18)*(1-params(4))/T83;
residual(12)= lhs-rhs;
lhs =y(13);
rhs =y(3)-y(11);
residual(13)= lhs-rhs;
lhs =y(14);
rhs =y(3)-y(12);
residual(14)= lhs-rhs;
lhs =y(20);
rhs =y(9)-y(9)*params(15);
residual(15)= lhs-rhs;
residual(16) = y(15);
residual(17) = y(16);
lhs =y(18);
rhs =y(18)*params(9)+x(2);
residual(18)= lhs-rhs;
lhs =y(17);
rhs =y(17)*params(11)+x(1);
residual(19)= lhs-rhs;
lhs =y(19);
rhs =y(19)*params(10)+x(3);
residual(20)= lhs-rhs;
lhs =y(21);
rhs =y(20)+x(5);
residual(21)= lhs-rhs;
lhs =y(22);
rhs =y(14);
residual(22)= lhs-rhs;
if ~isreal(residual)
  residual = real(residual)+imag(residual).^2;
end
if nargout >= 2,
  g1 = zeros(22, 22);

  %
  % Jacobian matrix
  %

  g1(1,1)=1;
  g1(1,9)=(-params(7));
  g1(1,13)=(-params(8));
  g1(2,1)=1/params(6);
  g1(2,9)=(-(1/params(6)));
  g1(3,2)=(-(params(22)/params(20)));
  g1(3,3)=1;
  g1(3,19)=(-(params(21)/params(20)));
  g1(4,3)=1;
  g1(4,8)=(-(1-params(4)));
  g1(4,17)=(-1);
  g1(5,4)=1;
  g1(5,8)=params(4);
  g1(5,17)=(-1);
  g1(6,2)=(-params(6));
  g1(6,5)=1;
  g1(6,8)=(-params(2));
  g1(7,4)=1;
  g1(7,5)=(-1);
  g1(7,7)=1;
  g1(8,6)=1;
  g1(8,7)=(-1);
  g1(8,18)=(-1);
  g1(9,6)=(-(params(17)/(1+params(15)*params(1))));
  g1(9,9)=1-(params(15)/(1+params(15)*params(1))+params(1)/(1+params(15)*params(1)));
  g1(10,1)=(-1);
  g1(10,9)=1;
  g1(10,10)=1;
  g1(11,12)=1;
  g1(11,17)=(-((1+params(2))/T83));
  g1(11,19)=(-T89);
  g1(12,11)=1;
  g1(12,17)=(-((1+params(2))/T83));
  g1(12,18)=(1-params(4))/T83;
  g1(12,19)=(-T89);
  g1(13,3)=(-1);
  g1(13,11)=1;
  g1(13,13)=1;
  g1(14,3)=(-1);
  g1(14,12)=1;
  g1(14,14)=1;
  g1(15,9)=(-(1-params(15)));
  g1(15,20)=1;
  g1(16,15)=1;
  g1(17,16)=1;
  g1(18,18)=1-params(9);
  g1(19,17)=1-params(11);
  g1(20,19)=1-params(10);
  g1(21,20)=(-1);
  g1(21,21)=1;
  g1(22,14)=(-1);
  g1(22,22)=1;
  if ~isreal(g1)
    g1 = real(g1)+2*imag(g1);
  end
if nargout >= 3,
  %
  % Hessian matrix
  %

  g2 = sparse([],[],[],22,484);
if nargout >= 4,
  %
  % Third order derivatives
  %

  g3 = sparse([],[],[],22,10648);
end
end
end
end
