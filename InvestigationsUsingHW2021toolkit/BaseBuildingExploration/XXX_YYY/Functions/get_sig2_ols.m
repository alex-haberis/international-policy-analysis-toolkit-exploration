% This function computes the residuals of univariate AR(p) models
function [sig2 ] = get_sig2_ols(Y,p)
    % sig2 = iqr(diff(Y))';
    [T,n] = size(Y);
    sig2 = zeros(n,1);
    for i = 1:n
        X = lagmatrix(Y(:,i),1:p);
        X = [ones(T-p,1),X(p+1:end,:)];
        Yi = Y(p+1:end,i);
        Bhat = (X'*X)\(X'*Yi);
        Ui = Yi - X*Bhat;
        sig2(i) = mean(Ui.^2);
    end 
end