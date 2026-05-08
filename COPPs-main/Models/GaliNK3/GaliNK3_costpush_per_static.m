function [residual, g1, g2, g3] = GaliNK3_costpush_per_static(y, x, params)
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

residual = zeros( 18, 1);

%
% Model equations
%

lhs =y(1);
rhs =params(8)*y(2)+params(9)*y(3)+params(17)*x(1);
residual(1)= lhs-rhs;
lhs =y(3);
rhs =y(3)-1/params(4)*(y(1)-y(2)-y(4));
residual(2)= lhs-rhs;
lhs =y(2);
rhs =y(2)*params(1)+y(3)*params(14)+y(13)+y(14);
residual(3)= lhs-rhs;
lhs =y(4);
rhs =(-y(5));
residual(4)= lhs-rhs;
lhs =y(5);
rhs =y(5)*params(16)+x(2);
residual(5)= lhs-rhs;
lhs =y(13);
rhs =x(3);
residual(6)= lhs-rhs;
lhs =y(14);
rhs =y(14)*params(18)+x(4);
residual(7)= lhs-rhs;
lhs =y(6);
rhs =y(1);
residual(8)= lhs-rhs;
lhs =y(7);
rhs =y(2);
residual(9)= lhs-rhs;
residual(10) = y(8);
lhs =y(9);
rhs =y(6)*4;
residual(11)= lhs-rhs;
lhs =y(10);
rhs =y(7)+y(7)+y(7)+y(7);
residual(12)= lhs-rhs;
lhs =y(11);
rhs =y(6)-y(2);
residual(13)= lhs-rhs;
lhs =y(12);
rhs =4*y(11);
residual(14)= lhs-rhs;
lhs =y(15);
rhs =y(7)*4;
residual(15)= lhs-rhs;
lhs =y(16);
rhs =y(4)*4;
residual(16)= lhs-rhs;
lhs =y(17);
rhs =y(7);
residual(17)= lhs-rhs;
lhs =y(18);
rhs =y(7);
residual(18)= lhs-rhs;
if ~isreal(residual)
  residual = real(residual)+imag(residual).^2;
end
if nargout >= 2,
  g1 = zeros(18, 18);

  %
  % Jacobian matrix
  %

  g1(1,1)=1;
  g1(1,2)=(-params(8));
  g1(1,3)=(-params(9));
  g1(2,1)=1/params(4);
  g1(2,2)=(-(1/params(4)));
  g1(2,4)=(-(1/params(4)));
  g1(3,2)=1-params(1);
  g1(3,3)=(-params(14));
  g1(3,13)=(-1);
  g1(3,14)=(-1);
  g1(4,4)=1;
  g1(4,5)=1;
  g1(5,5)=1-params(16);
  g1(6,13)=1;
  g1(7,14)=1-params(18);
  g1(8,1)=(-1);
  g1(8,6)=1;
  g1(9,2)=(-1);
  g1(9,7)=1;
  g1(10,8)=1;
  g1(11,6)=(-4);
  g1(11,9)=1;
  g1(12,7)=(-4);
  g1(12,10)=1;
  g1(13,2)=1;
  g1(13,6)=(-1);
  g1(13,11)=1;
  g1(14,11)=(-4);
  g1(14,12)=1;
  g1(15,7)=(-4);
  g1(15,15)=1;
  g1(16,4)=(-4);
  g1(16,16)=1;
  g1(17,7)=(-1);
  g1(17,17)=1;
  g1(18,7)=(-1);
  g1(18,18)=1;
  if ~isreal(g1)
    g1 = real(g1)+2*imag(g1);
  end
if nargout >= 3,
  %
  % Hessian matrix
  %

  g2 = sparse([],[],[],18,324);
if nargout >= 4,
  %
  % Third order derivatives
  %

  g3 = sparse([],[],[],18,5832);
end
end
end
end
