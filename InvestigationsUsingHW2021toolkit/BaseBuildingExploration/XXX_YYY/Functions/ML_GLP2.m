function logML = ML_GLP2(Y , Xexo, p,lam)
    %ML_GLP Summary of this function goes here
    %   Detailed explanation goes here
    nreg = size(Xexo,2);
    
    [prior, hyperprior] = get_GLP_prior2(Y, nreg, p, lam); 
    
    Ylag = lagmatrix(Y,1:p);
    ynp = Y(p+1:end,:); 
    [Tnp ,n ] = size(ynp);
    xnp = [Xexo(p+1:end,:),Ylag(p+1:end,:)];
    lambda = lam(1); 
    alpha = lam(2); 
    
    %% output
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % posterior mode of the VAR coefficients
    omega = prior.omega;
    b     = prior.b;
    d     = prior.d; 
    psi   = prior.psi;
    
    %xd = prior.Xd; yd = prior.yd; Td = prior.Td;
    %x = [xd; xnp]; y = [yd; ynp]; T = Tnp + Td;
    x =  xnp; y = ynp; T = Tnp;

    betahat=(x'*x+diag(1./omega))\(x'*y+diag(1./omega)*b);

    % VAR residuals
    epshat = y - x*betahat;

    % Posterior mode of the covariance matrix
    % sigmahat=(epshat'*epshat + prior.PSI + (betahat-b)'*diag(1./omega)*(betahat-b))/(T+d+n+1);

    % logML
    aaa = diag(sqrt(omega))*(x'*x)*diag(sqrt(omega));
    bbb = diag(1./sqrt(psi))*(epshat'*epshat + (betahat-b)'*diag(1./omega)*(betahat-b))*diag(1./sqrt(psi));

    eigaaa=real(eig(aaa)); eigaaa(eigaaa<1e-12)=0; eigaaa=eigaaa+1;
    eigbbb=real(eig(bbb)); eigbbb(eigbbb<1e-12)=0; eigbbb=eigbbb+1;

    logML = - n*T*log(pi)/2 + sum(gammaln((T+d-[0:n-1])/2)-gammaln((d-[0:n-1])/2)) +...
        - T*sum(log(psi))/2 - n*sum(log(eigaaa))/2 - (T+d)*sum(log(eigbbb))/2;

    % %% Substract the ML of the Dummys: 
    % betahatd=b;     % this is the case for our priors (the line above delivers the same but is numerically not very stable)
    % epshatd =  yd-xd*betahatd;
    % aaa=diag(sqrt(omega))*(xd'*xd)*diag(sqrt(omega));
    % bbb=diag(1./sqrt(psi))*(epshatd'*epshatd + (betahatd-b)'*diag(1./omega)*(betahatd-b))*diag(1./sqrt(psi));
    % eigaaa=real(eig(aaa)); eigaaa(eigaaa<1e-12)=0; eigaaa=eigaaa+1;
    % eigbbb=real(eig(bbb)); eigbbb(eigbbb<1e-12)=0; eigbbb=eigbbb+1;
    % norm = - n*Td*log(pi)/2 + sum(gammaln((Td+d-[0:n-1])/2)-gammaln((d-[0:n-1])/2)) +...
    %     - Td*sum(log(psi))/2 - n*sum(log(eigaaa))/2 - (Td+d)*sum(log(eigbbb))/2;
    % logML=logML-norm;


    % Add hyperpriors
    logML = logML + logGammapdf(lambda,hyperprior.lambda.k,hyperprior.lambda.theta)...
                  + logGammapdf(alpha, hyperprior.alpha.k, hyperprior.alpha.theta);
    %     + logGammapdf(d,hyperprior.d.k,hyperprior.d.theta);
    if length(lam)>2
        logML = logML + sum(logIG2pdf(psi/(d-n-1),hyperprior.psi.alpha,hyperprior.psi.beta));
    end  
    % [~,maxeval] = StationarityCheck2(betahat(2:end,:)',n,p,inf);
    % 
    % if maxeval>0
    %     logMLadd = -0.5*(maxeval-1).^2./0.000000001;
    %     logML = logML + logMLadd;
    % end

end

function r = logGammapdf(x,k,theta)
    r = (k-1)*log(x) - x/theta - k*log(theta) - gammaln(k);
end

function r = logIG2pdf(x,alpha,beta)
    r = alpha*log(beta) - (alpha+1)*log(x) - beta./x-gammaln(alpha);
end