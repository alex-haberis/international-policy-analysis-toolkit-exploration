function aMultMat = create_ant_shock_mult_mat_for_specific_vars(Model,...
    shockMnems,varMnems,H)
% This function computes response of the model variables to a sequence of
% anticipated shocks to shockMnems
%
% INPUTS:
%   -> Model: MAPS LSS model
%   -> shockMnems: Mnemonics of the shocks that will have the anticipated
%      deviations
%   -> varMnems: Mnemonics of the model variables whose responses are to be
%      collated.
%   -> H: horizon of interest
%
% OUTPUTS:
%   -> aMultMat: matrix of response of the model variables to anticipated
%   shocks to shocksMnems
%
% DETAILS:
%   -> Each column stacks the H periods of responses for each variable to 
%      the shock.  E.g. in column 1, rows 1-H are the responses of variable 
%      1 to the anticipated shock in period 1.
%
% This version: 23/04/2014

%% UNPACK MODEL INFO
[B,PHI,F,zMnems,xMnems] = unpack_model(Model,{'B','PHI','F','zMnems',...
    'xMnems'});

%% NUMBER OF VARIABLES AND SHOCKS
[nx,nz] = size(PHI);

%% SET UP FIX INPUTS FOR project_LSS_model_variables
shockInd =  lookup_index_numbers_in_string_array(zMnems,shockMnems);
nShocks = size(shockInd,1);
ShocksCell = cell(nShocks*H,1);
for iShocks = 1:nShocks
    for iPer = 1:H
    a = zeros(nz,H);
    a(shockInd(iShocks),iPer) = 1;
    Shocks.anticipated = a;
    ShocksCell{(iShocks-1)*H+iPer,1} = Shocks;
    end
end

%% INITIAL CONDITION
xT = zeros(nx,1);

%% SIMULATE MODEL VARIABLES USING CALCULATED SHOCKS
xfs = cell(nShocks*H,1);
for iPer = 1:nShocks*H
    xfs{iPer,1} = ...
        project_LSS_model_variables(B,PHI,F,xT,ShocksCell{iPer,1});
end

%% INDICES OF VARIABLES TO COLLATE FOR ANTICIPATED SHOCK MULTIPLIER MATRIX
varIndices = lookup_model_index_numbers(xMnems,varMnems);
nv = size(varMnems,1);

%% CONSTRUCT ANTICIPATED SHOCK MULTIPLIERS MATRIX
aMultMat = nan(nv*H,nShocks*H);
for iPer = 1:nShocks*H
    xfs_i = xfs{iPer,1};
    xfs_i = xfs_i(varIndices,:);
    xfs_i_T = xfs_i';
    xfVec = xfs_i_T(:);
    aMultMat(:,iPer) = xfVec;
end

end