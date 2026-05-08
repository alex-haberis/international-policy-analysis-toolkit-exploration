function [residual, g1, g2, g3] = Smets_Wouters_2007_GB09_static(y, x, params)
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

residual = zeros( 53, 1);

%
% Model equations
%

cpie__ = 1+params(5)/100;
cgamma__ = 1+params(34)/100;
cbeta__ = 1/(1+params(6)/100);
clandap__ = params(15);
cbetabar__ = cbeta__*cgamma__^(-params(13));
cr__ = cpie__/(cbeta__*cgamma__^(-params(13)));
crk__ = cbeta__^(-1)*cgamma__^params(13)-(1-params(12));
cw__ = (params(9)^params(9)*(1-params(9))^(1-params(9))/(clandap__*crk__^params(9)))^(1/(1-params(9)));
cikbar__ = 1-(1-params(12))/cgamma__;
cik__ = cgamma__*(1-(1-params(12))/cgamma__);
clk__ = (1-params(9))/params(9)*crk__/cw__;
cky__ = params(15)*clk__^(params(9)-1);
ciy__ = cik__*cky__;
ccy__ = 1-params(35)-cik__*cky__;
crkky__ = crk__*cky__;
conster__ = 100*(cr__-1);
T111 = 1/(params(10)/(1-params(10)));
T126 = 1/(1+cgamma__*cbetabar__);
T129 = cgamma__^2;
T131 = T129*params(11);
T144 = params(14)/cgamma__;
T148 = (1-T144)/(params(13)*(1+T144));
T156 = (1-params(12))/(1-params(12)+crk__);
T269 = 1/(1+cgamma__*cbetabar__*params(18));
T283 = (1-params(19))*(1-cgamma__*cbetabar__*params(19))/params(19)/(1+(params(15)-1)*params(3));
T291 = cgamma__*cbetabar__/(1+cgamma__*cbetabar__);
T317 = (1-params(17))*(1-cgamma__*cbetabar__*params(17))/((1+cgamma__*cbetabar__)*params(17))*1/(1+(params(21)-1)*params(1));
lhs =y(31);
rhs =params(22)*(1-params(25))*y(29)+(1-params(25))*params(24)*(y(27)-y(16))+params(23)*(y(16)+y(27)-y(16)-y(27))+y(31)*params(25)+y(36);
residual(1)= lhs-rhs;
lhs =y(32);
rhs =params(9)*y(11)+(1-params(9))*y(18);
residual(2)= lhs-rhs;
lhs =y(10);
rhs =y(11)*T111;
residual(3)= lhs-rhs;
lhs =y(11);
rhs =y(18)+y(17)-y(12);
residual(4)= lhs-rhs;
lhs =y(12);
rhs =y(10)+y(39);
residual(5)= lhs-rhs;
lhs =y(15);
rhs =T126*(y(15)+y(15)*cgamma__*cbetabar__+1/T131*y(13))+y(35);
residual(6)= lhs-rhs;
lhs =y(13);
rhs =(-y(19))+y(33)*1/T148+y(11)*crk__/(1-params(12)+crk__)+y(13)*T156;
residual(7)= lhs-rhs;
lhs =y(14);
rhs =y(33)+y(14)*T144/(1+T144)+y(14)*1/(1+T144)-y(19)*T148;
residual(8)= lhs-rhs;
lhs =y(16);
rhs =ccy__*y(14)+y(15)*ciy__+y(34)+y(10)*crkky__;
residual(9)= lhs-rhs;
lhs =y(16);
rhs =params(15)*(y(32)+params(9)*y(12)+(1-params(9))*y(17));
residual(10)= lhs-rhs;
lhs =y(18);
rhs =y(17)*params(20)+y(14)*1/(1-T144)-y(14)*T144/(1-T144);
residual(11)= lhs-rhs;
lhs =y(39);
rhs =y(39)*(1-cikbar__)+y(15)*cikbar__+y(35)*T131*cikbar__;
residual(12)= lhs-rhs;
lhs =y(20);
rhs =params(9)*y(22)+(1-params(9))*y(30)-y(32);
residual(13)= lhs-rhs;
lhs =y(21);
rhs =T111*y(22);
residual(14)= lhs-rhs;
lhs =y(22);
rhs =y(30)+y(28)-y(23);
residual(15)= lhs-rhs;
lhs =y(23);
rhs =y(21)+y(40);
residual(16)= lhs-rhs;
lhs =y(26);
rhs =y(35)+T126*(y(26)+cgamma__*cbetabar__*y(26)+1/T131*y(24));
residual(17)= lhs-rhs;
lhs =y(24);
rhs =T156*y(24)+crk__/(1-params(12)+crk__)*y(22)+y(33)*1/T148+y(29)-y(31);
residual(18)= lhs-rhs;
lhs =y(25);
rhs =y(33)+T144/(1+T144)*y(25)+1/(1+T144)*y(25)-T148*(y(31)-y(29));
residual(19)= lhs-rhs;
lhs =y(27);
rhs =y(34)+ccy__*y(25)+ciy__*y(26)+crkky__*y(21);
residual(20)= lhs-rhs;
lhs =y(27);
rhs =params(15)*(y(32)+params(9)*y(23)+(1-params(9))*y(28));
residual(21)= lhs-rhs;
lhs =y(29);
rhs =T269*(y(29)*cgamma__*cbetabar__+y(29)*params(18)+y(20)*T283)+y(37);
residual(22)= lhs-rhs;
lhs =y(30);
rhs =T126*y(30)+y(30)*T291+y(29)*params(16)/(1+cgamma__*cbetabar__)-y(29)*(1+cgamma__*cbetabar__*params(16))/(1+cgamma__*cbetabar__)+y(29)*T291+T317*(params(20)*y(28)+1/(1-T144)*y(25)-T144/(1-T144)*y(25)-y(30))+y(38);
residual(23)= lhs-rhs;
lhs =y(32);
rhs =y(32)*params(26)+x(1);
residual(24)= lhs-rhs;
lhs =y(33);
rhs =y(33)*params(27)+x(2);
residual(25)= lhs-rhs;
lhs =y(34);
rhs =y(34)*params(28)+x(3)+x(1)*params(2);
residual(26)= lhs-rhs;
lhs =y(35);
rhs =y(35)*params(30)+x(4);
residual(27)= lhs-rhs;
lhs =y(36);
rhs =y(36)*params(31)+x(5);
residual(28)= lhs-rhs;
lhs =y(37);
rhs =y(37)*params(32)+y(9)-y(9)*params(8);
residual(29)= lhs-rhs;
lhs =y(9);
rhs =x(6);
residual(30)= lhs-rhs;
lhs =y(38);
rhs =y(38)*params(33)+y(8)-y(8)*params(7);
residual(31)= lhs-rhs;
lhs =y(8);
rhs =x(7);
residual(32)= lhs-rhs;
lhs =y(40);
rhs =(1-cikbar__)*y(40)+cikbar__*y(26)+y(35)*params(11)*T129*cikbar__;
residual(33)= lhs-rhs;
lhs =y(4);
rhs =params(34);
residual(34)= lhs-rhs;
lhs =y(5);
rhs =params(34);
residual(35)= lhs-rhs;
lhs =y(6);
rhs =params(34);
residual(36)= lhs-rhs;
lhs =y(7);
rhs =params(34);
residual(37)= lhs-rhs;
lhs =y(3);
rhs =params(5)+y(29);
residual(38)= lhs-rhs;
lhs =y(2);
rhs =y(31)+conster__;
residual(39)= lhs-rhs;
lhs =y(1);
rhs =y(28)+params(4);
residual(40)= lhs-rhs;
lhs =y(41);
rhs =y(27)-y(16);
residual(41)= lhs-rhs;
lhs =y(43);
rhs =y(31);
residual(42)= lhs-rhs;
lhs =y(42);
rhs =y(31)-y(43);
residual(43)= lhs-rhs;
lhs =y(44);
rhs =y(29)+y(29)+y(29)+y(29);
residual(44)= lhs-rhs;
lhs =y(45);
rhs =y(44)+params(5)*4;
residual(45)= lhs-rhs;
lhs =y(46);
rhs =y(31)+conster__;
residual(46)= lhs-rhs;
lhs =y(47);
rhs =4*y(46);
residual(47)= lhs-rhs;
lhs =y(48);
rhs =y(4)+y(4)+y(4)+y(4);
residual(48)= lhs-rhs;
residual(49) = y(49);
lhs =y(50);
rhs =y(29);
residual(50)= lhs-rhs;
lhs =y(51);
rhs =y(29);
residual(51)= lhs-rhs;
lhs =y(52);
rhs =y(4);
residual(52)= lhs-rhs;
lhs =y(53);
rhs =y(4);
residual(53)= lhs-rhs;
if ~isreal(residual)
  residual = real(residual)+imag(residual).^2;
end
if nargout >= 2,
  g1 = zeros(53, 53);

  %
  % Jacobian matrix
  %

T478 = 1-(T144/(1+T144)+1/(1+T144));
T480 = 1/(1-T144)-T144/(1-T144);
  g1(1,16)=(1-params(25))*params(24);
  g1(1,27)=(-((1-params(25))*params(24)));
  g1(1,29)=(-(params(22)*(1-params(25))));
  g1(1,31)=1-params(25);
  g1(1,36)=(-1);
  g1(2,11)=(-params(9));
  g1(2,18)=(-(1-params(9)));
  g1(2,32)=1;
  g1(3,10)=1;
  g1(3,11)=(-T111);
  g1(4,11)=1;
  g1(4,12)=1;
  g1(4,17)=(-1);
  g1(4,18)=(-1);
  g1(5,10)=(-1);
  g1(5,12)=1;
  g1(5,39)=(-1);
  g1(6,13)=(-(T126*1/T131));
  g1(6,15)=1-(1+cgamma__*cbetabar__)*T126;
  g1(6,35)=(-1);
  g1(7,11)=(-(crk__/(1-params(12)+crk__)));
  g1(7,13)=1-T156;
  g1(7,19)=1;
  g1(7,33)=(-(1/T148));
  g1(8,14)=T478;
  g1(8,19)=T148;
  g1(8,33)=(-1);
  g1(9,10)=(-crkky__);
  g1(9,14)=(-ccy__);
  g1(9,15)=(-ciy__);
  g1(9,16)=1;
  g1(9,34)=(-1);
  g1(10,12)=(-(params(15)*params(9)));
  g1(10,16)=1;
  g1(10,17)=(-(params(15)*(1-params(9))));
  g1(10,32)=(-params(15));
  g1(11,14)=(-T480);
  g1(11,17)=(-params(20));
  g1(11,18)=1;
  g1(12,15)=(-cikbar__);
  g1(12,35)=(-(T131*cikbar__));
  g1(12,39)=1-(1-cikbar__);
  g1(13,20)=1;
  g1(13,22)=(-params(9));
  g1(13,30)=(-(1-params(9)));
  g1(13,32)=1;
  g1(14,21)=1;
  g1(14,22)=(-T111);
  g1(15,22)=1;
  g1(15,23)=1;
  g1(15,28)=(-1);
  g1(15,30)=(-1);
  g1(16,21)=(-1);
  g1(16,23)=1;
  g1(16,40)=(-1);
  g1(17,24)=(-(T126*1/T131));
  g1(17,26)=1-(1+cgamma__*cbetabar__)*T126;
  g1(17,35)=(-1);
  g1(18,22)=(-(crk__/(1-params(12)+crk__)));
  g1(18,24)=1-T156;
  g1(18,29)=(-1);
  g1(18,31)=1;
  g1(18,33)=(-(1/T148));
  g1(19,25)=T478;
  g1(19,29)=(-T148);
  g1(19,31)=T148;
  g1(19,33)=(-1);
  g1(20,21)=(-crkky__);
  g1(20,25)=(-ccy__);
  g1(20,26)=(-ciy__);
  g1(20,27)=1;
  g1(20,34)=(-1);
  g1(21,23)=(-(params(15)*params(9)));
  g1(21,27)=1;
  g1(21,28)=(-(params(15)*(1-params(9))));
  g1(21,32)=(-params(15));
  g1(22,20)=(-(T269*T283));
  g1(22,29)=1-T269*(cgamma__*cbetabar__+params(18));
  g1(22,37)=(-1);
  g1(23,25)=(-(T317*T480));
  g1(23,28)=(-(params(20)*T317));
  g1(23,29)=(-(T291+params(16)/(1+cgamma__*cbetabar__)-(1+cgamma__*cbetabar__*params(16))/(1+cgamma__*cbetabar__)));
  g1(23,30)=1-(T126+T291-T317);
  g1(23,38)=(-1);
  g1(24,32)=1-params(26);
  g1(25,33)=1-params(27);
  g1(26,34)=1-params(28);
  g1(27,35)=1-params(30);
  g1(28,36)=1-params(31);
  g1(29,9)=(-(1-params(8)));
  g1(29,37)=1-params(32);
  g1(30,9)=1;
  g1(31,8)=(-(1-params(7)));
  g1(31,38)=1-params(33);
  g1(32,8)=1;
  g1(33,26)=(-cikbar__);
  g1(33,35)=(-(params(11)*T129*cikbar__));
  g1(33,40)=1-(1-cikbar__);
  g1(34,4)=1;
  g1(35,5)=1;
  g1(36,6)=1;
  g1(37,7)=1;
  g1(38,3)=1;
  g1(38,29)=(-1);
  g1(39,2)=1;
  g1(39,31)=(-1);
  g1(40,1)=1;
  g1(40,28)=(-1);
  g1(41,16)=1;
  g1(41,27)=(-1);
  g1(41,41)=1;
  g1(42,31)=(-1);
  g1(42,43)=1;
  g1(43,31)=(-1);
  g1(43,42)=1;
  g1(43,43)=1;
  g1(44,29)=(-4);
  g1(44,44)=1;
  g1(45,44)=(-1);
  g1(45,45)=1;
  g1(46,31)=(-1);
  g1(46,46)=1;
  g1(47,46)=(-4);
  g1(47,47)=1;
  g1(48,4)=(-4);
  g1(48,48)=1;
  g1(49,49)=1;
  g1(50,29)=(-1);
  g1(50,50)=1;
  g1(51,29)=(-1);
  g1(51,51)=1;
  g1(52,4)=(-1);
  g1(52,52)=1;
  g1(53,4)=(-1);
  g1(53,53)=1;
  if ~isreal(g1)
    g1 = real(g1)+2*imag(g1);
  end
if nargout >= 3,
  %
  % Hessian matrix
  %

  g2 = sparse([],[],[],53,2809);
if nargout >= 4,
  %
  % Third order derivatives
  %

  g3 = sparse([],[],[],53,148877);
end
end
end
end
