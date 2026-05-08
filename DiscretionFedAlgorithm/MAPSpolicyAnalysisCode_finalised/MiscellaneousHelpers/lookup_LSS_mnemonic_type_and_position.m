function variableInfo = ...
    lookup_LSS_mnemonic_type_and_position(Model,mnemonicList)
% This function analyses the structure of an LSS model and extracts
% information about the position of mnemonics in a forecast run data
% structure.
%
% INPUTS
% Model: LSS model
% mnemonicList: nV x 1 cell vector of strings containing valid mnemonics 
% for variables in the model
%
% OUTPUTS
% variableInfo: nV x 3 cell array of information about the variables. First
% column is the mnemonic, second column is the type (eg "rawObservables"),
% third column is the index number within that type.
%
% Author: Richard Harrison
% Last modified: 18 April 2013

%% INITIAL CHECKS AND VALIDATION


%% GATHER INFORMATION ABOUT LSS MODEL
[xMnems,zMnems,xNames,zNames,modelHasMeasurementEqs] = ...
    unpack_model(Model,{'xMnems';'zMnems';'xNames';'zNames';'modelHasMeasurementEqs'});
if modelHasMeasurementEqs
    [Ymnems,YtildeMnems,Ynames,YtildeNames] = unpack_model(Model,{...
        'Ymnems';'YtildeMnems';'Ynames';'YtildeNames'});
end

%% INITIALISE OUTPUTS
nVars = size(mnemonicList,1);
variableInfo = cell(nVars,4);

%% APPEND SHOCK MNEMS FOR ANTICIPATED OR UNANTICIPATED ASSUMPTION
zMnems_u = append_strings(zMnems,'_u');
zMnems_a = append_strings(zMnems,'_a');

%% LOOP THROUGH VARIABLES AND POPULATE CELL ARRAY
for iVar = 1:nVars
    iMnem = mnemonicList{iVar};
    rowToSelect = nan;
    if ~isempty(intersect(iMnem,xMnems))
        rowToSelect = lookup_model_index_numbers(xMnems,iMnem);
        varType = 'modelVariables';
        name = xNames{rowToSelect,1};
    elseif ~isempty(intersect(iMnem,zMnems))
        varType = 'Shocks';
        rowToSelect = lookup_model_index_numbers(zMnems,iMnem);
        name = zNames{rowToSelect,1};
    elseif ~isempty(intersect(iMnem,zMnems_u))
        varType = 'Shocks.unanticipated';
        rowToSelect = lookup_model_index_numbers(zMnems_u,iMnem);
        name = [zNames{rowToSelect,1},': unanticipated'];
    elseif ~isempty(intersect(iMnem,zMnems_a))
        varType = 'Shocks.anticipated';
        rowToSelect = lookup_model_index_numbers(zMnems_a,iMnem);
        name = [zNames{rowToSelect,1},': anticipated'];
    elseif modelHasMeasurementEqs
        if ~isempty(intersect(iMnem,Ymnems))
            varType = 'modelObservables';
            rowToSelect = lookup_model_index_numbers(Ymnems,iMnem);
            name = Ynames{rowToSelect,1};
        elseif ~isempty(intersect(iMnem,YtildeMnems))
            varType = 'rawObservables';
            rowToSelect = lookup_model_index_numbers(YtildeMnems,iMnem);
            name = YtildeNames{rowToSelect,1};
        end
    end
    if isnan(rowToSelect)
        error('Variable mnemonic not found as an endogenous variable in model structure.');
    end
    variableInfo{iVar,1} = iMnem;
    variableInfo{iVar,2} = varType;
    variableInfo{iVar,3} = rowToSelect;
    variableInfo{iVar,4} = name;
end

