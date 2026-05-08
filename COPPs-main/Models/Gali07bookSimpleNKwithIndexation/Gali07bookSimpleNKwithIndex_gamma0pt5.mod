% Name: Gali07bookSimpleNK
% Description: Gali 2007 book model
% Author: Alex Haberis
var r c y mpn rw mctild mchat n pinf rr yn ye yngap yegap rn re a u g pinfqd;
var pinfqdobs yegapobs;

varexo  etaa etau etag etamp;
varexo eps_pinfqdobs;

parameters  beta phi theta alpha epsilon sigma phipinf phiygap rhou rhog rhoa phir TFP gs gamma bigtheta lambda mubar tau Yss Gss Css;


beta = 0.99; % Discount factor
phi = 1; % Frisch elasticity of labour supply
theta = 0.666; % Price stickiness
alpha = 0.3333; % Capital share
epsilon = 6; % Elasticity of subst across different products
sigma = 1; % Intertemporal elasticity of substitution
phipinf = 1.5; % TR weight on inflation
phiygap = 0.125; % TR weight on output gap
rhou = 0.9; % eps persistence
rhog = 0.9; % g persistence
rhoa = 0.9; % mu persistence
phir = 0; % TR smoothing
TFP = 1; % SS TFP
gs = 0.2; % Gov spending in Y
gamma = 0.5; % Price indexation

bigtheta = (1-alpha)/(1-alpha+alpha*epsilon);
lambda = (((1-theta*beta)*(1-theta))/theta)*bigtheta;
mubar = epsilon/(epsilon-1);
tau = (mubar-1)/mubar;
Yss = TFP*(((1-alpha)*(1-gs)^(-sigma))/(mubar*(1-tau)))^((phi+alpha)/(phi+alpha+sigma*(1-alpha)));
Gss = gs*Yss;
Css = Yss-Gss;
%kappa =  lambda*(sigma*(Yss/Css)+(phi+alpha)/(1-alpha));

model(linear);
% TR:
r        = (phipinf*pinf + phiygap*yngap)  + etamp;
% Euler equation:
c        = c(+1) - (1/sigma)*(r - pinf(+1));
% Aggregate demand:
y        = (Css/Yss)*c + (Gss/Yss)*g;
% Production function:
y        = a + (1-alpha)*n;
% MPN equation:
mpn      = a - alpha*n;
% Labour supply:
rw       = sigma*c + phi*n;
% Labour demand:
mchat    = rw - mpn;
% Real marg cost:
mctild   = mchat + u;
% Phillips curve:
pinf     = (gamma/(1+beta*gamma))*pinf(-1)+(beta/(1+beta*gamma))*pinf(+1)+(lambda/(1+beta*gamma))*mctild;
% Ex ante real rate defn:
rr       = r - pinf(+1);
% Efficient output:
ye       = ((phi+1)/(sigma*(Yss/Css)*(1-alpha)+phi+alpha))*a+(sigma*(Gss/Css)*(1-alpha)/(sigma*(Yss/Css)*(1-alpha)+phi+alpha))*g;
% Flex output:
yn       = ((phi+1)/(sigma*(Yss/Css)*(1-alpha)+phi+alpha))*a+(sigma*(Gss/Css)*(1-alpha)/(sigma*(Yss/Css)*(1-alpha)+phi+alpha))*g-((1-alpha)/(sigma*(Yss/Css)*(1-alpha)+phi+alpha))*u;
% Flex output gap:
yngap    = y - yn;
% WR output gap:
yegap    = y - ye;
% Inflation quasi difference:
pinfqd   = pinf-gamma*pinf(-1);
% Natural rate:
rn       = sigma*(Yss/Css)*(yn(+1)-yn-(Gss/Yss)*(g(+1)-g));
% Efficient real rate:
re       = sigma*(Yss/Css)*(ye(+1)-ye-(Gss/Yss)*(g(+1)-g));
% Mark up shock process:
u        = rhou*u(-1) + etau;
% TFP process:
a        = rhoa*a(-1) + etaa;
% Government spending process:
g        = rhog*g(-1) + etag;


% Inflation quasi difference observable
pinfqdobs = pinfqd+eps_pinfqdobs;
% Output gap observable
yegapobs = yegap;

end;

steady;
check;

shocks;
    var eps_pinfqdobs;
    stderr 1e-6;
    var etaa;
    stderr 0;
    var etau;
    stderr 1;
    var etag;
    stderr 0;
    var etamp;
    stderr 0;
end;


//------------------------------------------
// Computation
//------------------------------------------
stoch_simul(irf=200,irf_shocks=(etau),nograph,noprint) yegapobs pinfqdobs;

//@#ifdef SMOOTHER
//    varobs yegapobs pinfqdobs;
//    calib_smoother(datafile='etau_gamma0pt5.xlsx');
// @#endif

