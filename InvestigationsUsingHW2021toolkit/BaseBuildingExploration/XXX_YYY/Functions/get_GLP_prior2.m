function [prior, hyperprior] = get_GLP_prior2(Y,nreg, p, lam)
    %GET_GLP_PRIOR Summary of this function goes here
    %   Detailed explanation goes here
    [TpP,n] = size(Y);
    
    %y0 = mean(Y(1:p,:),1);
    k = n*p + nreg;
    d = n+2; 
    % d = lam(3);
    lambda = lam(1);
    alpha = lam(2);
    SSE = get_sig2_ols(Y,4);
    if length(lam)>2
        psi = lam(3:end); 
    else  
        psi = SSE*(d-n-1);
    end  
    prior.PSI = diag(psi);
    prior.psi = psi;
    prior.d = d;
    omega = zeros(k,1);
    omega(1:nreg) = 100; % intercept
    for i=1:p
        omega((i-1)*n+nreg+1:nreg+i*n) = (d-n-1)*(lambda^2)*(1/(i^alpha))./psi;
    end

    prior.omega         = omega; 
    b                   = zeros(k,n);
    diagb               = .85*ones(n,1); 
    b(nreg+1:n+nreg,:)  = diag(diagb);
    % b(2:n+1,:)  = diag(diagb);
    prior.b             = b;


    % xdsur = [0 (1/theta)*repmat(y0,1,p)] ; %1/theta
    % ydsur = (1/theta)*y0 ;  
    % ydnoc = (1/miu)*diag(y0); 
    % xdnoc = [zeros(n,1) (1/miu)*repmat(diag(y0),1,p)];    
    % prior.Xd = [xdsur; xdnoc] ; 
    % prior.yd = [ydsur; ydnoc] ; 
    % prior.Td = 1 + n; 
    prior.d = d;

    % Hyperpriors:
    mode.lambda=.5;     % hyperpriors modes
    % mode.miu = 1;
    % mode.theta = 1;
    mode.alpha = 2;
    % mode.d = 4;
    sd.lambda = 1;       % hyperpriors std
    % sd.miu = 4;
    % sd.theta = 4;
    sd.alpha = .5;
    % sd.d = n/2;


    hyperprior.lambda=GammaCoef(mode.lambda,sd.lambda);  % coefficients of hyperpriors
    % hyperprior.miu=GammaCoef(mode.miu,sd.miu);
    % hyperprior.theta=GammaCoef(mode.theta,sd.theta);
    hyperprior.alpha=GammaCoef(mode.alpha,sd.alpha);
    % hyperprior.d=GammaCoef(mode.d,sd.d);

    if length(lam)>2
    %     scalePSI=0.02^2;    % scale and shape of the IG on psi/(d-n-1) 
        T_hypothetical = 5; % 10 obs
        sse_hypothetical = (SSE*(d-n-1)).*T_hypothetical;
        hyperprior.psi.alpha=T_hypothetical;
        hyperprior.psi.beta=sse_hypothetical'; 
       % hyperprior.psi = 
    end
end

function r = GammaCoef(mode,sd)
    r.k = (2+mode^2/sd^2+sqrt((4+mode^2/sd^2)*mode^2/sd^2))/2;
    r.theta = sqrt(sd^2/r.k);
end



