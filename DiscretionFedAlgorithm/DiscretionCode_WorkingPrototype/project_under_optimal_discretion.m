function [Xmat,Tzlb,Texit,discEqmExits] = project_under_optimal_discretion(Model,...
    polVarMnem,polVarEqName,objVarMnems,objVarWeights,s,S,TzlbGuess,X0,...
    v,Terminal_bind,tol,step,beta,H)

%% UNPACK MODEL
[xMnems,xEqNames,HF,HC,HB,PSI] = unpack_model(Model,...
    {'xMnems','xEqNames','HF','HC','HB','PSI'});

%% EXTRACT POLICY VARIABLE AND EQUATION
polVarInd = lookup_index_numbers_in_string_array(xMnems,polVarMnem);
nonPolVarInd = not(ismember(xMnems,polVarMnem));
nonPolVarEqInd = not(ismember(xEqNames,polVarEqName));

%% PARTITION MATRICES
HFtildXtild = HF(nonPolVarEqInd,nonPolVarInd);
HCtildXtild = HC(nonPolVarEqInd,nonPolVarInd);
HCtildR = HC(nonPolVarEqInd,polVarInd);
HBtildXtild = HB(nonPolVarEqInd,nonPolVarInd);
HBtildR = HB(nonPolVarEqInd,polVarInd);
PSItild = PSI(nonPolVarEqInd,:);

%% TRANSLATE MATRICES TO FORM CONSISTENT WITH BPY CODE
A0 = HCtildXtild;
A1 = -HBtildXtild;
A2 = -HFtildXtild;
A3 = -HCtildR;
A6 = -HBtildR;
A5 = PSItild;
yMnems = xMnems(nonPolVarInd,:);

%% Input dimensions, required for discretionary solution:
dy  = size(A1,1);   % number of non-policy variables
dx  = size(A3,2);   % number of policy instruments
dv  = size(A5,2);   % number of shocks
dmu = length(s);    % number of inequality constraints

%% WEIGHTING MATRIX
W = zeros(dy,dy);
% objVarInd = lookup_index_numbers_in_string_array(yMnems,objVarMnems);
objVarInd = lookup_index_numbers_in_string_array(xMnems,objVarMnems);
W(objVarInd,objVarInd) = diag(objVarWeights);

%% REGIME MATRICES
% ZZ(j,1) indexes the number of periods spent in regime j (prior to terminal regime)
% RR(j,1) indexes the type of regimes j (prior to the terminal) 
% one needs to play around with these to find the solution: GUESS and VERIFY    
% ZZ(1,1) = T;         % 
RR(1,1) = 1;         
% Regime matrices follow
% if Terminal_bind == 0    % (nothing binds in the terminal regime)
%     J_T  = 0;            % ZLB non binding       (RR = 0) 
%     J_C1 = 1;            % ZLB regime            (RR = 1)
%     J_C2 = 0;            % IGNORE
%     J_C3 = 0;            % IGNORE
% elseif Terminal_bind == 1; % (Q=R binding in the terminal regime)
%     J_T  = 1;            % ZLB regime            (RR = 0)
%     J_C1 = 0;            % ZLB non binding       (RR = 1)
%     J_C2 = 0;            % IGNORE 
%     J_C3 = 0;            % IGNORE 
% end
% RH update in an attempt to generalise to multiple instruments, though
% only the ZLB on the interest rate (assumed to be the final instrument 
% in the vector) is included
if Terminal_bind == 0    % (nothing binds in the terminal regime)
    J_T  = zeros(dx,dx); % ZLB non binding       (RR = 0) 
    J_C1 = zeros(dx,dx);
    J_C1(dx,dx) = 1;     % ZLB regime            (RR = 1)
    J_C2 = zeros(dx,dx);            % IGNORE
    J_C3 = zeros(dx,dx);            % IGNORE
elseif Terminal_bind == 1; % (Q=R binding in the terminal regime)
    J_T  = zeros(dx,dx);
    J_T(dx,dx) = 1;      % ZLB regime            (RR = 0)
    J_C1 = zeros(dx,dx);            % ZLB non binding       (RR = 1)
    J_C2 = zeros(dx,dx);            % IGNORE 
    J_C3 = zeros(dx,dx);            % IGNORE 
end



%% INITIAL GUESS
% Now put in some initial guesses for equilibrium decision rules
H1 = zeros(dy);     % y on y
H2 = zeros(dy,dx);  % y on x
H4 = zeros(dy,1);   % y on constant
% (don't need to initialise any 'x on...'  since expected future values 
% of the controls don't enter the model's equations.)

%% STARTING VALUES 
% Starting at zero values tends to deliver a more benign discretionary 
% equilibrium, where possible.
V_x  = zeros(dx);
V_yx = zeros(dy,dx);
V_y  = zeros(dy);
V_yc = zeros(dy,1);
V_xc = zeros(dx,1);

%% SOLVE ZLB DISCRETION
Tzlb = TzlbGuess;
conditionsSatisfied = 0;
while not(conditionsSatisfied) && Tzlb>0
    
    [H1S,H2S,H3S,H4S,F1S,F2S,F3S,F4S,VyS,VyxS,VxS,VycS,VxcS,MUS] = ...
        ZLB_discretion(A0,A1,A2,A3,A5,A6,S,s,J_T,J_C1,J_C2,J_C3,W,...
        Tzlb,RR,H1,H2,H4,V_x,V_y,V_yx,V_yc,V_xc,beta,tol,step);
    
    Xmat = compute_IRFs_disc_stacked(...
        H1S,H2S,H3S,H4S,F1S,F2S,F3S,F4S,MUS,dy,dx,dv,dmu,Tzlb,v,X0,H);

% OLD CODE: ASSUMED THERE IS ONLY ONE INSTRUMENT    
%     boundLgrng = Xmat(dy+dx+1,1:Tzlb);
%     boundLgrngAllPos = all(boundLgrng>0);
%     
%     xVals = Xmat(dy+dx,Tzlb+1:end);
%     xValsAllPos = all(xVals>s);

% NEW CODE: BASED ON ASSUMPTION OF MULTIPLE INSTRUMENTS
boundLgrngAllOK = true;
xValsAllPos = true;
for iInst = 1:dmu
    % Test contemporary slackness condition
    iBoundLgrng = Xmat(dy+dx+iInst,1:Tzlb);
    iLgrndIndicator = S(iInst,iInst);
	iBoundLgrngOK = all(iBoundLgrng>0) || (iLgrndIndicator==0);
    boundLgrngAllOK = boundLgrngAllOK && iBoundLgrngOK;
    % Test if instrument satisfies cound
    ixVals = Xmat(dy+dx-dmu+iInst,Tzlb+1:end);
	ixValsPos = all(ixVals>s(iInst));
    xValsAllPos = xValsAllPos && ixValsPos;
end
    conditionsSatisfied = boundLgrngAllOK && xValsAllPos;
    
    Tzlb = Tzlb-1;
    
end
Tzlb=Tzlb+1;
Texit=Tzlb+1;
discEqmExits  = conditionsSatisfied;

end