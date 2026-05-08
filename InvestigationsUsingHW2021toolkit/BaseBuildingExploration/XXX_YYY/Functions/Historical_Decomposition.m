function [ yhat , ehat] = Historical_Decomposition( AA, J, B, u , variables) %  , mu % , v
%   Detailed explanation goes here
[T, K]=size(u);
MAinf=irfvar(AA,J,B,K,T-1);
ehat=B\(u');
nv = length(variables);
yhat = zeros(T,K,nv);
% Kp = size(AA,2);
% VV=zeros(Kp,1);
% VV(1:K)=v;
% mu = J*((eye(Kp)-AA)\VV);
for ii = 1:nv
    var = variables(ii);
    for i=1:T
        for k = 1:K
            yhat(i,k,ii)=dot(MAinf( (k-1)*K+var,1:i),ehat(k,i:-1:1));
        end
    end
end
ehat = ehat';
end

function [IRF]=irfvar(AA,J,B,K,H)
IRF = zeros(K^2,H+1);
IRF(:,1)=reshape(J*AA^0*J'*B,K^2,1);
Apoweri = AA;
for i=1:H
    IRF(:,i+1)=reshape(J*Apoweri*J'*B,K^2,1);
    Apoweri = Apoweri * AA;
end
end
