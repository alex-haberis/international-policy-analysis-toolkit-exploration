function [residual, g1, g2, g3] = Smets_Wouters_2007_GB09_dynamic(y, x, params, steady_state, it_)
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

residual = zeros(53, 1);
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
cwhlc__ = cky__*crk__*(1-params(9))*1/params(21)/params(9)/ccy__;
conster__ = 100*(cr__-1);
T114 = 1/(params(10)/(1-params(10)));
T129 = 1/(1+cgamma__*cbetabar__);
T134 = cgamma__^2;
T136 = T134*params(11);
T149 = params(14)/cgamma__;
T153 = (1-T149)/(params(13)*(1+T149));
T162 = (1-params(12))/(1-params(12)+crk__);
T178 = (params(13)-1)*cwhlc__/(params(13)*(1+T149));
T205 = 1/(1-T149);
T208 = T149/(1-T149);
T294 = 1/(1+cgamma__*cbetabar__*params(18));
T309 = (1-params(19))*(1-cgamma__*cbetabar__*params(19))/params(19)/(1+(params(15)-1)*params(3));
T318 = cgamma__*cbetabar__/(1+cgamma__*cbetabar__);
T345 = (1-params(17))*(1-cgamma__*cbetabar__*params(17))/((1+cgamma__*cbetabar__)*params(17))*1/(1+(params(21)-1)*params(1));
lhs =y(57);
rhs =params(22)*(1-params(25))*y(55)+(1-params(25))*params(24)*(y(53)-y(42))+params(23)*(y(53)-y(42)-y(9)+y(6))+params(25)*y(12)+y(62);
residual(1)= lhs-rhs;
lhs =y(58);
rhs =params(9)*y(37)+(1-params(9))*y(44);
residual(2)= lhs-rhs;
lhs =y(36);
rhs =y(37)*T114;
residual(3)= lhs-rhs;
lhs =y(37);
rhs =y(44)+y(43)-y(38);
residual(4)= lhs-rhs;
lhs =y(38);
rhs =y(36)+y(20);
residual(5)= lhs-rhs;
lhs =y(41);
rhs =T129*(y(5)+cgamma__*cbetabar__*y(83)+1/T136*y(39))+y(61);
residual(6)= lhs-rhs;
lhs =y(39);
rhs =(-y(45))+y(59)*1/T153+crk__/(1-params(12)+crk__)*y(80)+T162*y(81);
residual(7)= lhs-rhs;
lhs =y(40);
rhs =y(59)+T149/(1+T149)*y(4)+1/(1+T149)*y(82)+T178*(y(43)-y(84))-y(45)*T153;
residual(8)= lhs-rhs;
lhs =y(42);
rhs =ccy__*y(40)+y(41)*ciy__+y(60)+y(36)*crkky__;
residual(9)= lhs-rhs;
lhs =y(42);
rhs =params(15)*(y(58)+params(9)*y(38)+(1-params(9))*y(43));
residual(10)= lhs-rhs;
lhs =y(44);
rhs =y(43)*params(20)+y(40)*T205-y(4)*T208;
residual(11)= lhs-rhs;
lhs =y(65);
rhs =y(20)*(1-cikbar__)+y(41)*cikbar__+y(61)*T136*cikbar__;
residual(12)= lhs-rhs;
lhs =y(46);
rhs =params(9)*y(48)+(1-params(9))*y(56)-y(58);
residual(13)= lhs-rhs;
lhs =y(47);
rhs =T114*y(48);
residual(14)= lhs-rhs;
lhs =y(48);
rhs =y(56)+y(54)-y(49);
residual(15)= lhs-rhs;
lhs =y(49);
rhs =y(47)+y(21);
residual(16)= lhs-rhs;
lhs =y(52);
rhs =y(61)+T129*(y(8)+cgamma__*cbetabar__*y(88)+1/T136*y(50));
residual(17)= lhs-rhs;
lhs =y(50);
rhs =y(59)*1/T153+(-y(57))+y(90)+crk__/(1-params(12)+crk__)*y(85)+T162*y(86);
residual(18)= lhs-rhs;
lhs =y(51);
rhs =y(59)+T149/(1+T149)*y(7)+1/(1+T149)*y(87)+T178*(y(54)-y(89))-T153*(y(57)-y(90));
residual(19)= lhs-rhs;
lhs =y(53);
rhs =y(60)+ccy__*y(51)+ciy__*y(52)+crkky__*y(47);
residual(20)= lhs-rhs;
lhs =y(53);
rhs =params(15)*(y(58)+params(9)*y(49)+(1-params(9))*y(54));
residual(21)= lhs-rhs;
lhs =y(55);
rhs =T294*(cgamma__*cbetabar__*y(90)+params(18)*y(10)+y(46)*T309)+y(63);
residual(22)= lhs-rhs;
lhs =y(56);
rhs =T129*y(11)+T318*y(91)+y(10)*params(16)/(1+cgamma__*cbetabar__)-y(55)*(1+cgamma__*cbetabar__*params(16))/(1+cgamma__*cbetabar__)+y(90)*T318+T345*(params(20)*y(54)+T205*y(51)-T208*y(7)-y(56))+y(64);
residual(23)= lhs-rhs;
lhs =y(58);
rhs =params(26)*y(13)+x(it_, 1);
residual(24)= lhs-rhs;
lhs =y(59);
rhs =params(27)*y(14)+x(it_, 2);
residual(25)= lhs-rhs;
lhs =y(60);
rhs =params(28)*y(15)+x(it_, 3)+x(it_, 1)*params(2);
residual(26)= lhs-rhs;
lhs =y(61);
rhs =params(30)*y(16)+x(it_, 4);
residual(27)= lhs-rhs;
lhs =y(62);
rhs =params(31)*y(17)+x(it_, 5);
residual(28)= lhs-rhs;
lhs =y(63);
rhs =params(32)*y(18)+y(35)-params(8)*y(3);
residual(29)= lhs-rhs;
lhs =y(35);
rhs =x(it_, 6);
residual(30)= lhs-rhs;
lhs =y(64);
rhs =params(33)*y(19)+y(34)-params(7)*y(2);
residual(31)= lhs-rhs;
lhs =y(34);
rhs =x(it_, 7);
residual(32)= lhs-rhs;
lhs =y(66);
rhs =(1-cikbar__)*y(21)+cikbar__*y(52)+y(61)*params(11)*T134*cikbar__;
residual(33)= lhs-rhs;
lhs =y(30);
rhs =params(34)+y(53)-y(9);
residual(34)= lhs-rhs;
lhs =y(31);
rhs =params(34)+y(51)-y(7);
residual(35)= lhs-rhs;
lhs =y(32);
rhs =params(34)+y(52)-y(8);
residual(36)= lhs-rhs;
lhs =y(33);
rhs =params(34)+y(56)-y(11);
residual(37)= lhs-rhs;
lhs =y(29);
rhs =params(5)+y(55);
residual(38)= lhs-rhs;
lhs =y(28);
rhs =y(57)+conster__;
residual(39)= lhs-rhs;
lhs =y(27);
rhs =y(54)+params(4);
residual(40)= lhs-rhs;
lhs =y(67);
rhs =y(53)-y(42);
residual(41)= lhs-rhs;
lhs =y(69);
rhs =y(57);
residual(42)= lhs-rhs;
lhs =y(68);
rhs =y(57)-y(22);
residual(43)= lhs-rhs;
lhs =y(70);
rhs =y(55)+y(10)+y(23)+y(24);
residual(44)= lhs-rhs;
lhs =y(71);
rhs =y(70)+params(5)*4;
residual(45)= lhs-rhs;
lhs =y(72);
rhs =y(57)+conster__;
residual(46)= lhs-rhs;
lhs =y(73);
rhs =4*y(72);
residual(47)= lhs-rhs;
lhs =y(74);
rhs =y(30)+y(1)+y(25)+y(26);
residual(48)= lhs-rhs;
residual(49) = y(75);
lhs =y(76);
rhs =y(10);
residual(50)= lhs-rhs;
lhs =y(77);
rhs =y(23);
residual(51)= lhs-rhs;
lhs =y(78);
rhs =y(1);
residual(52)= lhs-rhs;
lhs =y(79);
rhs =y(25);
residual(53)= lhs-rhs;
if nargout >= 2,
  g1 = zeros(53, 98);

  %
  % Jacobian matrix
  %

  g1(1,6)=(-params(23));
  g1(1,42)=(-((-((1-params(25))*params(24)))-params(23)));
  g1(1,9)=params(23);
  g1(1,53)=(-((1-params(25))*params(24)+params(23)));
  g1(1,55)=(-(params(22)*(1-params(25))));
  g1(1,12)=(-params(25));
  g1(1,57)=1;
  g1(1,62)=(-1);
  g1(2,37)=(-params(9));
  g1(2,44)=(-(1-params(9)));
  g1(2,58)=1;
  g1(3,36)=1;
  g1(3,37)=(-T114);
  g1(4,37)=1;
  g1(4,38)=1;
  g1(4,43)=(-1);
  g1(4,44)=(-1);
  g1(5,36)=(-1);
  g1(5,38)=1;
  g1(5,20)=(-1);
  g1(6,39)=(-(T129*1/T136));
  g1(6,5)=(-T129);
  g1(6,41)=1;
  g1(6,83)=(-(cgamma__*cbetabar__*T129));
  g1(6,61)=(-1);
  g1(7,80)=(-(crk__/(1-params(12)+crk__)));
  g1(7,39)=1;
  g1(7,81)=(-T162);
  g1(7,45)=1;
  g1(7,59)=(-(1/T153));
  g1(8,4)=(-(T149/(1+T149)));
  g1(8,40)=1;
  g1(8,82)=(-(1/(1+T149)));
  g1(8,43)=(-T178);
  g1(8,84)=T178;
  g1(8,45)=T153;
  g1(8,59)=(-1);
  g1(9,36)=(-crkky__);
  g1(9,40)=(-ccy__);
  g1(9,41)=(-ciy__);
  g1(9,42)=1;
  g1(9,60)=(-1);
  g1(10,38)=(-(params(15)*params(9)));
  g1(10,42)=1;
  g1(10,43)=(-(params(15)*(1-params(9))));
  g1(10,58)=(-params(15));
  g1(11,4)=T208;
  g1(11,40)=(-T205);
  g1(11,43)=(-params(20));
  g1(11,44)=1;
  g1(12,41)=(-cikbar__);
  g1(12,61)=(-(T136*cikbar__));
  g1(12,20)=(-(1-cikbar__));
  g1(12,65)=1;
  g1(13,46)=1;
  g1(13,48)=(-params(9));
  g1(13,56)=(-(1-params(9)));
  g1(13,58)=1;
  g1(14,47)=1;
  g1(14,48)=(-T114);
  g1(15,48)=1;
  g1(15,49)=1;
  g1(15,54)=(-1);
  g1(15,56)=(-1);
  g1(16,47)=(-1);
  g1(16,49)=1;
  g1(16,21)=(-1);
  g1(17,50)=(-(T129*1/T136));
  g1(17,8)=(-T129);
  g1(17,52)=1;
  g1(17,88)=(-(cgamma__*cbetabar__*T129));
  g1(17,61)=(-1);
  g1(18,85)=(-(crk__/(1-params(12)+crk__)));
  g1(18,50)=1;
  g1(18,86)=(-T162);
  g1(18,90)=(-1);
  g1(18,57)=1;
  g1(18,59)=(-(1/T153));
  g1(19,7)=(-(T149/(1+T149)));
  g1(19,51)=1;
  g1(19,87)=(-(1/(1+T149)));
  g1(19,54)=(-T178);
  g1(19,89)=T178;
  g1(19,90)=(-T153);
  g1(19,57)=T153;
  g1(19,59)=(-1);
  g1(20,47)=(-crkky__);
  g1(20,51)=(-ccy__);
  g1(20,52)=(-ciy__);
  g1(20,53)=1;
  g1(20,60)=(-1);
  g1(21,49)=(-(params(15)*params(9)));
  g1(21,53)=1;
  g1(21,54)=(-(params(15)*(1-params(9))));
  g1(21,58)=(-params(15));
  g1(22,46)=(-(T294*T309));
  g1(22,10)=(-(params(18)*T294));
  g1(22,55)=1;
  g1(22,90)=(-(cgamma__*cbetabar__*T294));
  g1(22,63)=(-1);
  g1(23,7)=(-(T345*(-T208)));
  g1(23,51)=(-(T205*T345));
  g1(23,54)=(-(params(20)*T345));
  g1(23,10)=(-(params(16)/(1+cgamma__*cbetabar__)));
  g1(23,55)=(1+cgamma__*cbetabar__*params(16))/(1+cgamma__*cbetabar__);
  g1(23,90)=(-T318);
  g1(23,11)=(-T129);
  g1(23,56)=1-(-T345);
  g1(23,91)=(-T318);
  g1(23,64)=(-1);
  g1(24,13)=(-params(26));
  g1(24,58)=1;
  g1(24,92)=(-1);
  g1(25,14)=(-params(27));
  g1(25,59)=1;
  g1(25,93)=(-1);
  g1(26,15)=(-params(28));
  g1(26,60)=1;
  g1(26,92)=(-params(2));
  g1(26,94)=(-1);
  g1(27,16)=(-params(30));
  g1(27,61)=1;
  g1(27,95)=(-1);
  g1(28,17)=(-params(31));
  g1(28,62)=1;
  g1(28,96)=(-1);
  g1(29,3)=params(8);
  g1(29,35)=(-1);
  g1(29,18)=(-params(32));
  g1(29,63)=1;
  g1(30,35)=1;
  g1(30,97)=(-1);
  g1(31,2)=params(7);
  g1(31,34)=(-1);
  g1(31,19)=(-params(33));
  g1(31,64)=1;
  g1(32,34)=1;
  g1(32,98)=(-1);
  g1(33,52)=(-cikbar__);
  g1(33,61)=(-(params(11)*T134*cikbar__));
  g1(33,21)=(-(1-cikbar__));
  g1(33,66)=1;
  g1(34,30)=1;
  g1(34,9)=1;
  g1(34,53)=(-1);
  g1(35,31)=1;
  g1(35,7)=1;
  g1(35,51)=(-1);
  g1(36,32)=1;
  g1(36,8)=1;
  g1(36,52)=(-1);
  g1(37,33)=1;
  g1(37,11)=1;
  g1(37,56)=(-1);
  g1(38,29)=1;
  g1(38,55)=(-1);
  g1(39,28)=1;
  g1(39,57)=(-1);
  g1(40,27)=1;
  g1(40,54)=(-1);
  g1(41,42)=1;
  g1(41,53)=(-1);
  g1(41,67)=1;
  g1(42,57)=(-1);
  g1(42,69)=1;
  g1(43,57)=(-1);
  g1(43,68)=1;
  g1(43,22)=1;
  g1(44,10)=(-1);
  g1(44,55)=(-1);
  g1(44,70)=1;
  g1(44,23)=(-1);
  g1(44,24)=(-1);
  g1(45,70)=(-1);
  g1(45,71)=1;
  g1(46,57)=(-1);
  g1(46,72)=1;
  g1(47,72)=(-4);
  g1(47,73)=1;
  g1(48,1)=(-1);
  g1(48,30)=(-1);
  g1(48,74)=1;
  g1(48,25)=(-1);
  g1(48,26)=(-1);
  g1(49,75)=1;
  g1(50,10)=(-1);
  g1(50,76)=1;
  g1(51,23)=(-1);
  g1(51,77)=1;
  g1(52,1)=(-1);
  g1(52,78)=1;
  g1(53,25)=(-1);
  g1(53,79)=1;

if nargout >= 3,
  %
  % Hessian matrix
  %

  g2 = sparse([],[],[],53,9604);
if nargout >= 4,
  %
  % Third order derivatives
  %

  g3 = sparse([],[],[],53,941192);
end
end
end
end
