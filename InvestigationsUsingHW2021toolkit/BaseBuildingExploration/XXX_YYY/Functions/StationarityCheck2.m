%function to check the stationarity of draws, no constant
function [stat,mav] = StationarityCheck2(Beta,n,p,maxval)
    stat = 1; 
    if size(Beta,2) == n
        b = Beta';
    else
        b = Beta;
    end
    LP = [eye(n*(p-1)),zeros(n*(p-1),n)];
    A = [b;LP];  
    mav = max(abs(eig(A)));
    if sum(abs(eig(A))<=maxval) == n*p 
        stat = 0;
    end

end