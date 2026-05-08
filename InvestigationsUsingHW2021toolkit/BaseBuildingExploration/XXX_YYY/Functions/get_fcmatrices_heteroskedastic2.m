function [b,M] = get_fcmatrices_heteroskedastic2(Beta,P,h,Y,s,muf)
    % Constructs matrices as in Appendix A of scenario analysis paper
    % Beta = reduced form matrix
    % y_t = B*x + P* e_t     % REDUCED FORM 
    % y_t'*A_0 = x_t'* A_p + e_t'   % structural form
    % A_0' y_t = A_p' x_t + e_t      % structural form 2
    % P^{-1}' --> A_0
    % A_p = (P^{-1} B)' --> B*P^{-1}' --> B'*A_0  
    [~,K]=size(Y);
    inc=0; %inc was 1 before
    if inc == 1
        p = (size(Beta,2)-1)/K;
    else
        p = (size(Beta,2))/K;
    end
    [ Ac, Jc , nuc] = Companion( Beta , inc); 

    %Recover intercept using muf
    mu2=[];
    for i=1:p
        mu2=[mu2;muf];
    end
    C=(speye(size(Ac,1))-Ac)*mu2;  %recover constant
    nuc(1:K) = C(1:K);

    braw = zeros(h,K); % deterministic component
    nuh = nuc;
    YYt = vec(Y(end:-1:end-p+1,:)');
    AA = Ac;
    Mraw = zeros(K,K,h);
    Mraw(:,:,1) = s(1)*P';
    for i =1:h
        braw(i,:) = Jc*(nuh + AA*YYt);
        nuh = nuc + Ac*nuh;
        if i<h
        Mraw(:,:,i+1) =(Jc*AA*Jc'*s(i+1)*P)';
        end 
        AA = AA*Ac;
    end
    b = vec(braw');
    M = zeros(h*K);
    for j = 1:h
        M((j-1)*K+1:j*K,:) = [zeros(K,(j-1)*K),reshape(Mraw(:,:,1:h-j+1),K,K*(h-j+1))];
    end
end

function [ A, J , nu] = Companion( Bhat , inc)
    % Input: [c, A_1,...,A_p] of size (K, N*K+1)
    % Output: sparse A, VAR(1) form
    [K, Kpinc]=size(Bhat);
    p = (Kpinc-inc)/K; 
    nu = zeros(K*p,1);
    if inc == 1
        nu(1:K) = Bhat(:,1);
    end  
    A = [Bhat(:,1+inc:end);[speye(K*(p-1)),sparse(K*(p-1),K)]]; 
    J = [speye(K),sparse(K,K*(p-1))];   
end