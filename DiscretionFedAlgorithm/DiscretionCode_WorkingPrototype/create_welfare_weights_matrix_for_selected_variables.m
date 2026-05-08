function [LAMBDA] = ...
    create_welfare_weights_matrix_for_selected_variables(welfVarMnems,...
    welfVarWeights,beta,varMnems,H)
% This function creates the welfare weights matrix for a given optimal
% policy problem
% INPUTS:
%   -> InfoStructure: Structure containing relevant information for the
%   construction of the welfare weights matrix
%   -> varMnems: Mnemonics, in order to pick out the variables to put wiehgt
%               on
% OUTPUTS:
%   -> LAMBDA: Welfare weights matrix
%   -> H: Forecast horizon
%
%% UNPACK INFOSTRUCTURE AND INITIALISE
% welfVarMnems = eval(InfoStructure.objFunVariables{:});
% welfVarWeights = str2num(InfoStructure.objFunWeights{:});
% beta = str2double(InfoStructure.discFactor);

nx = size(varMnems,1);
nWelfVars = size(welfVarMnems,1);

%% POSITION OF VARIABLES WITH NON-ZERO WEIGHT IN LOSS FUNCTION
welfVarsInd = lookup_index_numbers_in_string_array(varMnems,welfVarMnems);

%% CONSTRUCT INSTANTANEOUS LAMBDA MATRIX
LAMBDAinst = zeros(nx,nx);
for iWelfVar = 1:nWelfVars
    ind = welfVarsInd(iWelfVar,1);
    LAMBDAinst(ind,ind) = welfVarWeights(iWelfVar,1);
end

%% CONSTRUCT MATRIX FOR DISCOUNTING
bigBeta = (beta.^(0:H-1));
discountMat = diag(bigBeta);

%% CONSTRUCT LAMDBA MATRIX FOR ALL t = 1,2,...,H
eyeH = eye(H);
LAMBDA = zeros(nx*H,nx*H);
for ix = 1:nx
    LAMBDA(1+(ix-1)*H:H*ix,1+(ix-1)*H:H*ix) = ...
        discountMat.*LAMBDAinst(ix,ix)*eyeH;
end

end
