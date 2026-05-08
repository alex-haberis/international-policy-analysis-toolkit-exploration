function output = draw_BVAR_ss(input)
    %% Load input
    Y = input.Y;
    p = input.p;
    ndraw = input.ndraw;
    nburn = input.nburn;
    Xexo = input.Xexo; 

    %% Go
    Ylag = lagmatrix(Y,1:p);
    shortY = Y(p+1:end,:);
    [T , n ] = size(shortY);
    X =  Ylag(p+1:end,:) ; % 
    % [hfc, ~]=size(CF{1}.fbar); 
    nreg = size(Xexo,2);  
    VA0 = input.prior.omega(nreg+1:end);  %remove intercept
    A0 = input.prior.b(nreg+1:end,:);
    k = size(A0,1); 
    %% prior
    S0 = input.prior.PSI; nu0 = input.prior.d;
    nuh0 = 5; Sh0 = .01*(nuh0-1); 
    rho0 = .9; Vrho = .2^2;
    nuub = 100; %% upperbound for nu  

    %% SS priors   
    iVpsi = diag(1./vec(input.prior.trend_pV));
    psi_pm = vec(input.prior.trend_pm); 
    iVpm = iVpsi*psi_pm;   
    muY = Xexo*input.prior.trend_pm';  
    Xlagdt = lagmatrix(Xexo,1:p);
    Qv =  Xlagdt(p+1:end,:); 
    Wv = X;  



    % %D = [Xexo, -lagmatrix(Xexo,1:p)];
    % %D = D(p+1:end,:);  
    % %dt = Xexo(p+1:end,:); 
    % mu = dt*trend_pm'; 
    % Xdet = dt(p+1:end,:);
    % Xlagdt = lagmatrix(Xexo,1:p); 
    % nl = size(Xdet,2); 


    %% initialize for storage 
    store_Sig = zeros(n,n,ndraw); 
    store_A = zeros(k,n,ndraw);
    store_h = zeros(ndraw,T);
    store_lam = zeros(ndraw,T);
    store_theta = zeros(ndraw,3);
    store_mu = zeros(ndraw,n); 
    store_U = NaN(length(Y),n,ndraw);  
    store_CSig = zeros(n,n);

    counth = 0; countrho = 0; countnu = 0; 

    %% initialize the chain
    h = zeros(T,1);
    nu = 15;
    rho = .8;
    sigh2 = .1; 
    lam = 1./gamrnd(nu/2,2/nu,T,1);

    %% MCMC starts here
    %randn('seed',sum(clock*100)); rand('seed',sum(clock*1000));
    start_time = clock;

    n_draws_made = 0;
    n_accepted   = 0;

    for isim = 1:ndraw + nburn

            %% sample Sig and A    
        Ydemeaned = Y - muY;
        Ylagdemeaned = lagmatrix(Ydemeaned,1:p);
        shortY2 = Ydemeaned(p+1:end,:);
        X2 = Ylagdemeaned(p+1:end,:);   

        %idV = [ones(pr.Td,1);exp(-h)./lam];
        iOm = sparse(1:T,1:T,exp(-h)./lam); %+pr.Td    idV
        XiOm = X2'*iOm;
        KA = sparse(1:k,1:k,1./VA0) + XiOm*X2;
        Ahat = KA\(sparse(1:k,1:k,VA0)\A0 + XiOm*shortY2);
        Shat = S0 + A0'*sparse(1:k,1:k,1./VA0)*A0 + shortY2'*iOm*shortY2 ...
            - Ahat'*KA*Ahat;
        Shat = (Shat+Shat')/2; % adjust for rounding errors

        if isim <= nburn
            % For the burn-in draws, we accept everything
            Sig = iwishrnd(Shat,nu0+T); %+pr.Td
            CSig = chol(Sig,'lower');
            A = Ahat + (chol(KA,'lower')'\randn(k,n))*CSig';
            n_draws_made = n_draws_made + 1;
            n_accepted   = n_accepted + 1;

        else
            % Once we're past the burn-in threshold, we repeatedly draw until
            % we find one that meets our stationarity requirement.

            DI = chol(inv(Shat)); % Helps with speed
            stat = 1; 
            while stat==1
                Sig = iwishrnd(Shat,nu0+T,DI);%+pr.Td
                CSig = chol(Sig,'lower');
                A = Ahat + (chol(KA,'lower')'\randn(k,n))*CSig';
                [stat,mad] = StationarityCheck2(A',n,p,input.mev_bound); % (2:end,:) 
                n_draws_made = n_draws_made + 1;
            end
            n_accepted = n_accepted + 1;
        end

            %% sample h
        %U = shortY - X*A;
        U0 = shortY2 - X2*A;
        tmp = (U0/CSig');
        s2 = sum(tmp.^2,2)./lam;
        [h, flag] = sample_h(s2,rho,sigh2,h,n);
        counth = counth + flag;

            %% sample lam
        %U = shortY - X*A;
    %     U0 = shortY2 - X2*A;
    %     tmp = (U0/CSig');
        s2 = sum(tmp.^2,2)./exp(h);
        lam = 1./gamrnd((n+nu)/2,2./(s2+nu)); 
            %% sample nu        
        [nu, flag, fnu] = sample_nu(lam,nu,nuub);
        countnu = countnu + flag;    

            %% sample sigh2
        eh = [h(1)*sqrt(1-rho^2);  h(2:end)-rho*h(1:end-1)];    
        sigh2 = 1/gamrnd(nuh0+T/2,1/(Sh0 + sum(eh.^2)/2));

            %% sample rho
        Krho = 1/Vrho + sum(h(1:T-1).^2)/sigh2;
        rhohat = Krho\(rho0/Vrho + h(1:T-1)'*h(2:T)/sigh2);
        rhoc = rhohat + sqrt(Krho)'\randn;
        grho = @(x) -.5*log(sigh2./(1-x.^2))-.5*(1-x.^2)/sigh2*h(1)^2;
        if abs(rhoc)<.9999
            alpMH = exp(grho(rhoc)-grho(rho));
            if alpMH>rand
                rho = rhoc;
                countrho = countrho+1; 
            end
        end 

        %% sample mu 
        iPsi = inv(Sig);
        is12 = exp(-h/2)./sqrt(lam);
        Ygam = is12.*(shortY - Wv*A);
        B = is12.*[Xexo(p+1:end,:),-Qv];
        Fp(:,1:n*nreg) =  eye(n*nreg);
        for j = 1:p
            Fp(:,(n*nreg)*j+1:(n*nreg)*(j+1)) = kron(eye(nreg),A(n*(j-1)+1:j*n,:))  ;
        end
        iVlam = (iVpsi + Fp*kron(B'*B,iPsi)*Fp');
        mu_hat = iVlam\( iVpm + Fp*vec(iPsi*Ygam'*B));
        vmu = mu_hat + chol(iVlam)\randn(n*nreg,1);
        mus  = reshape(vmu,n,nreg); 
        muY = Xexo*mus';    
        muf = mus(:,end) ;    
    %     Ynew = shortY - X*A;  %that's kind of "cte+e"
    %     U=eye(n*nreg);
    %     jj=1;
    %     for jx=1:p
    %         betai = A(jj:jj+n-1,:);
    %         U =[U;kron(eye(nreg),betai')];  %U will have: in the first column all the lagged values of the first variable; in the second column ....
    %         jj=jj+n;
    %     end
    %     iOm = sparse(1:T,1:T,exp(-h)./lam); %+pr.Td    idV
    %     Vpsipost = inv(U'*kron(D'*iOm*D,inv(Sig))*U+iVpsi); %Omega_{psi} in the paper
    %     vecpsi2 = Vpsipost*(U'*vec(Sig\Ynew'*iOm*D) + iVpm); %posterior mean   %term ...U'*vec(sigma\Ynew'*D)... "transforms "cte" in mu"
    %     vecpsi_post = vecpsi2+(randn(1,n*nreg)*chol(Vpsipost))';
    %     
    %     if nreg == 2
    %         mu = ([vecpsi_post(1:n) vecpsi_post(n+1:end)]*[repmat(d1,1,tbreak+p) repmat(d2,1,T-tbreak)])';
    %     else
    %         mu = repmat(vecpsi_post(1:n)',T+p,1);     
    %     end 
    %     muf = vecpsi_post(1:n) ;    
        if isim > nburn
            isave = isim - nburn; 
            store_A(:,:,isave) = A;
            store_Sig(:,:,isave) = Sig;
            store_h(isave,:) = h';
            store_lam(isave,:) = lam';
            store_theta(isave,:) = [nu, rho, sigh2]; 
            store_mu(isave,:) = muf; 
            store_U(p+1:end,:,isave) = U0;
            store_CSig(:,:,isave) = CSig;     
        end

        if ( mod(isim, 100) ==0 )
            disp(  [ num2str(isim) ' loops (acceptance rate: ' num2str(100 * n_accepted / n_draws_made,'%.1f') '%) ...' ] )
            n_draws_made = 0;
            n_accepted = 0;
        end 
    end
    disp( ['MCMC takes '  num2str( etime( clock, start_time) ) ' seconds' ] );
    disp(' ' ); 


    output.ResidualsHat = mean(store_U,3);  
    output.beta = store_A;
    output.sigma = store_Sig;
    output.h = store_h;
    output.lam = store_lam;
    output.theta = store_theta;
    output.mu = store_mu; 
    output.CSig = store_CSig;
    output.Y = Y; 
    output.rho = rho;

end





% This script samples the common stochastic volatility h
%
% See:
% Chan, J.C.C. (2020). Large Bayesian VARs: A flexible Kronecker error 
% covariance structure, Journal of Business and Economic Statistics, 
% 38(1), 68-79.

function [h,is_accept] = sample_h(s2,rho,sigh2,h,n)
is_accept = 0;
T = size(s2,1);
Hrho = speye(T) - rho*sparse(2:T,1:(T-1),ones(1,T-1),T,T);
HiSH = Hrho'*sparse(1:T,1:T,[(1-rho^2)/sigh2; 1/sigh2*ones(T-1,1)])*Hrho;
errh = 1; ht = h;
while errh> 10^(-3)
    eht = exp(ht);
    sieht = s2./eht; 
    fh = -n/2 + .5*sieht;
    Gh = .5*sieht;
    Kh = HiSH + sparse(1:T,1:T,Gh);
    newht = Kh\(fh+Gh.*ht);
    errh = max(abs(newht-ht));
    ht = newht;          
end
CKh = chol(Kh,'lower');     
% AR-step
hstar = ht;    
logc = -.5*hstar'*HiSH*hstar - n/2*sum(hstar) - .5*exp(-hstar)'*s2 + log(3);
flag = 0;
while flag == 0
    hc = ht + CKh'\randn(T,1);        
    alpARc = -.5*hc'*HiSH*hc - n/2*sum(hc) - .5*exp(-hc)'*s2 ...
        + .5*(hc-ht)'*Kh*(hc-ht) - logc;
    if alpARc > log(rand)
        flag = 1;
    end
end        
% MH-step    
alpAR = -.5*h'*HiSH*h - n/2*sum(h) -.5*exp(-h)'*s2 + .5*(h-ht)'*Kh*(h-ht) - logc;
if alpAR < 0
    alpMH = 1;
elseif alpARc < 0
    alpMH = - alpAR;
else
    alpMH = alpARc - alpAR;
end    
if alpMH > log(rand)
    h = hc; 
    is_accept = 1;
end
end


% This script samples the degree of freedom parameter in the t models
%
% See:
% Chan, J.C.C. (2020). Large Bayesian VARs: A flexible Kronecker error 
% covariance structure, Journal of Business and Economic Statistics, 
% 38(1), 68-79.

function [nu,flag,fnu] = sample_nu(lam,nu,nuub)
flag = 0;
T = size(lam,1);
sum1 = sum(log(lam));
sum2 = sum(1./lam);
fnu = @(x) T*(x/2.*log(x/2)-gammaln(x/2)) - (x/2+1)*sum1 - x/2*sum2;
f1 = @(x) T/2*(log(x/2)+1-psi(x/2)) - .5*(sum1+sum2);
f2 = @(x) T/(2*x) - T/4*psi(1,x/2);
err_nu = 1;
nut = nu;
while abs(err_nu) > 10^(-5) % stopping criteria
    err_nu = f1(nut);
    Knu = -f2(nut);         % infomation matrix
    nut = nut + Knu\err_nu;
    if nut<5
        nut = 5;
        Knu = -f2(nut);
        break;
    end
end
sqrtDnu = sqrt(1/Knu);
nuc = nut + sqrtDnu*randn; 
if nuc>2 && nuc < nuub
    alp_MH = exp(fnu(nuc)-fnu(nu)) ... 
        * normpdf(nu,nut,sqrtDnu)/normpdf(nuc,nut,sqrtDnu);
    if alp_MH > rand
        nu = nuc;
        flag = 1;
    end    
end    
    
end
