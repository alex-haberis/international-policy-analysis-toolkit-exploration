function aMultMat = create_ant_shock_mult_mat_for_specific_vars(Model,...
    shockMnems,varMnems,H)
% This function computes response of the model variables to a sequence of
% anticipated shocks to shockMnems
%
%
% INPUTS:
%   -> Model: MAPS LSS model
%   -> shockMnems: Mnemonics of the shocks that will have the anticipated
%      deviations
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

%% INDICES OF VARIABLES TO TRACK
varIndices = lookup_model_index_numbers(xMnems,varMnems);
nv = size(varMnems,1);

%% SELECTOR MATRIX TO PICK UP EFFECTS ON SELECTED VARIABLES ONLY
Sv = zeros(nv,nx);
for iv = 1:nv
    Sv(iv,varIndices(iv)) = 1;
end
vSelector = zeros(nv*H,nx*H);
for ih = 1:H
    vSelector(nv*(ih-1)+1:ih*nv,nx*(ih-1)+1:ih*nx) = Sv;
end


%% COMPUTE THE SHOCK IMPACT FACTORS
ShockInd =  lookup_index_numbers_in_string_array(zMnems,shockMnems);
nShocks = size(ShockInd,1);
aMultMat = nan(nv*H,nShocks*H);
for iShock = 1:nShocks
    iPHI = PHI(:,ShockInd(iShock));
    iFactor = iPHI;
    iMultipliers = zeros(nx,H);
    for iPer = 1:H
        iMultipliers(:,iPer) = iFactor;
        % Update anticipated shock multiplier
        iFactor = F*iFactor;
    end
    for iPer = 1:H
        xLag = zeros(nx,1);
        xEffects = nan(nx,H);
        for jPer = 1:H
            if jPer <= iPer
                jAddition = iMultipliers(:,iPer-jPer+1);
            else
                jAddition = zeros(nx,1);
            end
            xEffects(:,jPer) = B*xLag + jAddition;
            xLag = xEffects(:,jPer);
        end
        vEffects = (Sv*xEffects)';
        aMultMat(:,(iShock-1)*H+iPer) = vEffects(:);
    end
end

% %% SET UP FIX INPUTS FOR project_LSS_model_variables
% ShockInd =  lookup_index_numbers_in_string_array(zMnems,shockMnems);
% nShocks = size(ShockInd,1);
% ShocksCell = cell(nShocks*H,1);
% for iShocks = 1:nShocks,
%     for iPer = 1:H
%     a = zeros(nz,H);
%     a(ShockInd(iShocks),iPer) = 1;
%     Shocks.anticipated = a;
%     ShocksCell{(iShocks-1)*H+iPer,1} = Shocks;
%     end
% end
% 
% %% INITIAL CONDITION
% xT = zeros(nx,1);
% 
% %% SIMULATE MODEL VARIABLES USING CALCULATED SHOCKS
% xfs = cell(nShocks*H,1);
% for iPer = 1:nShocks*H
%     xfs{iPer,1} = ...
%         project_LSS_model_variables(B,PHI,F,xT,ShocksCell{iPer,1});
% end
% 
% %% CONSTRUCT ANTICIPATED SHOCK MULTIPLIERS MATRIX
% aMultMat = nan(nv*H,nShocks*H);
% for iPer = 1:nShocks*H
%     xfs_i_T = xfs{iPer,1};
%     xfs_i_T = xfs_i_T(varIndices,:);
%     xfs_i_T = xfs_i_T';
%     xfVec = xfs_i_T(:);
%     aMultMat(:,iPer) = xfVec;
% end

end