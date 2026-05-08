function input_CF = get_input_CF(fbar)
    %GET_INPUT_CF Summary of this function goes here
    %   Detailed explanation goes here
    [h, n]=size(fbar); 
    Cbar = speye(n*h);
    Cbar(vec(isnan(fbar')),:)=[];
    fbarvec = vec(fbar');
    fbarvec(isnan(fbarvec))=[];  
    
    input_CF.Cbar = Cbar; 
    input_CF.fbar = fbar;
    input_CF.fbarvec = fbarvec;
    input_CF.Sigmaf = 1e-20*speye(size(Cbar,1)); 
end

