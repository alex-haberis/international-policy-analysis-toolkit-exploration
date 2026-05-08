function [basePolicyRule,basePolicyFixed] = ...
    full_invert_ant_and_remove_policy_shocks(Model,base,YtildeFcast,H)

[YtildeMnems,zMnems] = unpack_model(Model,{'YtildeMnems';'zMnems'});
nYtilde = size(YtildeMnems,1);
nz = size(zMnems,1);
etarInd = lookup_index_numbers_in_string_array(zMnems,'etar');

%% Full invert, policy fixed
YtildeToFix = YtildeMnems;
cpisaInd = lookup_index_numbers_in_string_array(YtildeMnems,'cpisa');
YtildeToFix(cpisaInd,:) = [];
YtildeFcastToFix = YtildeFcast;
YtildeFcastToFix(cpisaInd,:) = [];
Judgements = struct();
for iYt = 1:nYtilde-1
    Judgements.AnticipatedFixes.rawObservables(iYt,:) = ...
        {YtildeToFix{iYt} YtildeFcastToFix(iYt,:)};
end
for iz = 1:nz
    Judgements.AnticipatedFixes.shockUsages(iz,:) = ...
        {zMnems{iz} ones(1,H)};
end
basePolicyFixed = impose_judgement_using_LSS_model(Model,...
    base,Judgements);

%% Remove policy shocks
shockJudgements = struct();
shockMat = basePolicyFixed.Forecast.Shocks.anticipated;
shockMat(etarInd,:) = zeros(1,H);
for iz = 1:nz
    shockJudgements.Shocks.anticipated(iz,:) = ...
        {zMnems{iz} shockMat(iz,:)};
end
basePolicyRule = impose_judgement_using_LSS_model(Model,...
    base,shockJudgements);

end