function [aZLB,quadprogWorked,valueAtMinimum] = invert_under_endogenous_ELB(...
    xBase,aMultMat,ConstraintInfo)

%% FORECAST HORIZON
H = size(xBase,2);

%% UNPACK CONSTRAINT INFO
rInd = ConstraintInfo.rInd;
elb = ConstraintInfo.elb;

%% CONSTRUCT MULTIPLIER MATRIX FOR INTEREST RATE
aMultMatR = aMultMat((rInd-1)*H+1:rInd*H,:);

%% CREATE INFO ABOUT LOWER BOUND
rirf = xBase(rInd,:)';
elb = elb*ones(H,1);
v = rirf + elb;

%% ZLB BIT USING QUAD PROG
LB    = zeros(H,1);
X0    = zeros(H,1);
options = optimset(...
    'MaxIter',10^4,...
    'Display','off',...
    'Algorithm','active-set');
problem.H      = (aMultMatR+aMultMatR');        % Symmetric matrix
problem.f      = v';                            % Vector
problem.Aineq  = -aMultMatR;                    % Matrix for linear inequality constraints
problem.bineq  = v;             % Vector for linear inequality constraints
problem.Aeq    = [];            % Matrix for linear equality constraints
problem.beq    = [];            % Vector for linear equality constraints
problem.lb	   = LB;            % Vector of lower bounds
problem.ub	   = [];            % Vector of upper bounds
problem.x0     = X0; % Initial point for x
problem.solver = 'quadprog';    % solver 
problem.options = options;      % Options structure created with optimset
[aZLB,fval,exitflag,~,~] = quadprog(problem);
quadprogWorked = exitflag;

%% CHECK VALUE AT MINIMUM
valueAtMinimum = fval;
if abs(valueAtMinimum)>1e-8
    disp('Solution not admissable')
end

end