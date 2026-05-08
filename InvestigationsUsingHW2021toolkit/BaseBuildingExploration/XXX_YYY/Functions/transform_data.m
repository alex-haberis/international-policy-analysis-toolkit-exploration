function [ytrans,yinv] = transform_data(y,operation,yrawj)
%TRANSFORM Transforms
T = length(y);
if contains(operation, "Level")
    ytrans = y; yinv = y;
elseif contains(operation, "Log")
    ytrans = 100*log(y); yinv = exp(y./100);
    
elseif contains(operation, "ALD")
    if nargout>1
        idxnan = find(isnan(yrawj));
        %         if isempty(idxnan) %for the conditioning fiscal variables that have values throughout the entire forecasting period, not used now since only first 5 years are used to condition
        %             idx = size(y,1)-12 + 1; %automate this 12
        %             yinv = cumsum(y./400);
        %             yinv = exp( yinv - yinv(idx-1) + log(yrawj(idx-1 )) );
        %             %yinv = y; %expression above should be equivalent to this
        %         else
        idx = idxnan(1);
        yinv = cumsum(y./400);
        yinv = exp( yinv - yinv(idx-1) + log(yrawj(idx-1 )) );
        %        end
    end
    ytrans = NaN(T,1);
    ly = log(y);
    ytrans(2:end) = 400*(ly(2:end) - ly(1:end-1));
    
elseif contains(operation, "YoY")

    ytrans = NaN(T,1); 
    ly = log(y);
    ytrans(5:end) = 100*(ly(5:end) - ly(1:end-4));
    if nargout >1
        yinv = log(yrawj);
        idxnan = find(isnan(yrawj)); 
        for i = 1:size(idxnan,1)
            yinv(idxnan(i)) = yinv(idxnan(i)-4) + y(idxnan(i))/100;
        end
        yinv = exp(yinv); 
    end
elseif contains(operation, "LD")
    if nargout>1
        idxnan = find(isnan(yrawj)); idx = idxnan(1);
        yinv = cumsum(y./100);
        yinv = exp( yinv - yinv(idx-1) + log(yrawj(idx-1 )) );
    end
    
    ytrans = NaN(T,1);
    ly = log(y);
    ytrans(2:end) = 100*(ly(2:end) - ly(1:end-1));
        
    
elseif contains(operation, "D")
    if nargout>1
        idxnan = find(isnan(yrawj));     idx = idxnan(1);
        yinv = cumsum(y);
    yinv = yinv - yinv(idx-1) +  yrawj(idx-1 ) ;   
    end
    ytrans = NaN(T,1);  
    ytrans(2:end) = diff(y);
end


end

