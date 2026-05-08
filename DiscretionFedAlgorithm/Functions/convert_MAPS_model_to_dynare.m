function convert_MAPS_model_to_dynare(Model,dynareFileName)
% This function converts a MAPS model object to dynare format and produces
% a dynare ".mod" file containing the model equations
%
% INPUTS
% Model -> A MAPS model structure
% dynareFileName -> Name of the dynare text file to produce (should include
% .mod extension)
%
% OUTPUTS
% none (dynare file created as a side effect)
%
% Author: Richard Harrison
% This version: 13 Feb 2013
%
% Planned enhancements:
% - Options to be passed as optional function arguments

%% OPTIONS FOR DYNARE FILE PROPERTIES
includeMetaData = true;
includeEqnDescriptions = true;
includeParDescriptions = true;
includeSimulCommand = true;

%% ANALYSE MODEL OBJECT & COLLECT INFORMATION
[xMnems,xEqStrs,thetaMnems,theta,zMnems,modelHasSteadyStateEqs] = ...
   unpack_model(Model,{'xMnems';'xEqStrs';'thetaMnems';'theta';...
   'zMnems';'modelHasSteadyStateEqs'});
parNames = thetaMnems;
if modelHasSteadyStateEqs
    [ssEqStrs,ssMnems] = unpack_model(Model,{'ssEqStrs';'ssMnems'});
    parNames = [thetaMnems; ssMnems];
    ssEqStrs = block_order_system_of_equations(ssEqStrs,ssMnems);
end
nz = size(zMnems,1);
nx = size(xMnems,1);
nTheta = size(theta,1);
% Extract additional information if required
if includeMetaData
    [metadataFields,metadataDescriptors] = ...
    unpack_model(Model,{'metadataFields';'metadataDescriptors'});
    nMDfields = size(metadataFields,1);
end
if includeParDescriptions
    thetaNames = unpack_model(Model,{'thetaNames'});
end
if includeEqnDescriptions
    xEqNames = unpack_model(Model,{'xEqNames'});
end

%% WRITE OUTPUT TO FILE
% File system operations surrounded by try-catch to try to ensure file
% closed if an error is encountered during the process.
try
    % Open the file
    fileHandle = fopen(dynareFileName,'wt');
    % Write out metadata if required
    if includeMetaData      
        for iMD = 1:nMDfields
            stringToWrite = '% ';
            stringToWrite = [stringToWrite metadataFields{iMD} ': ' ...
                metadataDescriptors{iMD}];
            write_string_to_file(fileHandle,stringToWrite);
        end
    end
    % Write out declaration of variables
    varString = create_padded_string_from_cell_array(xMnems);
    varStringToWrite = ['var ' varString ';'];
    write_string_to_file(fileHandle,varStringToWrite);
    write_string_to_file(fileHandle,'');
    write_string_to_file(fileHandle,'');
    % Write out declaration of shocks
    shockString = create_padded_string_from_cell_array(zMnems);
    shockStringToWrite = ['varexo ' shockString ';'];
    write_string_to_file(fileHandle,shockStringToWrite);
    write_string_to_file(fileHandle,'');
    write_string_to_file(fileHandle,'');
    % Declare parameters
    parameterString = create_padded_string_from_cell_array(parNames);
    parameterStringToWrite = ['parameters ' parameterString ';'];
    write_string_to_file(fileHandle,parameterStringToWrite);
    write_string_to_file(fileHandle,'');
    write_string_to_file(fileHandle,'');
    % Write out parameters
    for iTheta = 1:nTheta
        thetaString = ...
            [thetaMnems{iTheta} ' = ' num2str(theta(iTheta)) ';'];
        if includeParDescriptions
            thetaString = [thetaString ' % ' thetaNames{iTheta}];
        end
        write_string_to_file(fileHandle,thetaString);
    end
    write_string_to_file(fileHandle,'');
    write_string_to_file(fileHandle,'');
    % Write out derived parameters if they exist
    if modelHasSteadyStateEqs
        nSSeqns = size(ssEqStrs,1);
        for iSSeqn = 1:nSSeqns
            ssEqnToWrite = [ssEqStrs{iSSeqn} ';'];
            write_string_to_file(fileHandle,ssEqnToWrite);
        end
    end
    % Write out model equations
    write_string_to_file(fileHandle,'model(linear);');
    for iEqn = 1:nx
        if includeEqnDescriptions
            eqnDescription = ['% ' xEqNames{iEqn} ':'];
            write_string_to_file(fileHandle,eqnDescription);
        end
        mapsEqnString = xEqStrs{iEqn};
        dynareEqnString = convert_MAPS_eqn_to_dynare_eqn(mapsEqnString);
        write_string_to_file(fileHandle,dynareEqnString);
    end
    write_string_to_file(fileHandle,'end;');
    write_string_to_file(fileHandle,'');
    write_string_to_file(fileHandle,'');
    % Write out additional commands to solve steady state and check
    % Blanchard-Kahn conditions
    write_string_to_file(fileHandle,'steady;');
    write_string_to_file(fileHandle,'check;');
    write_string_to_file(fileHandle,'');
    write_string_to_file(fileHandle,'');
    % Add equations to define variances of shocks
    stdErrStr = 'stderr 1;';
    write_string_to_file(fileHandle,'shocks;');
    for iz = 1:nz
        varStringToWrite = ['var ' zMnems{iz} ';'];
        write_string_to_file(fileHandle,varStringToWrite);
        write_string_to_file(fileHandle,stdErrStr);
    end
    write_string_to_file(fileHandle,'end;');
    write_string_to_file(fileHandle,'');
    write_string_to_file(fileHandle,'');
    % Add commands to produce irfs if required
    if includeSimulCommand
        simulString = 'stoch_simul(periods=0,irf=40,noprint,nograph);';
        write_string_to_file(fileHandle,simulString);
    end
    % Close the file
    fclose(fileHandle);
catch texFileError
    % Attempt to close the file on error
    fclose(fileHandle);
    % Throw error
    throw(texFileError);
end


end

%% SUBFUNCTIONS

%% SUBFUNCTION TO WRITE A STRING TO THE FILE
function write_string_to_file(fileHandle,stringToWrite)
% Sub-function to write string to an open file
% INPUTS
% fileHandle -> Handle of the file to write to
% stringToWrite -> String object to write
%
% OUTPUTS
% none (string written to file as side-effect)
fprintf(fileHandle,'%s',stringToWrite);  
fprintf(fileHandle,'\n');

end

%% FUNCTION TO CREATE A SINGLE STRING PADDED WITH SPACES FROM CELL VECTOR
function paddedString = create_padded_string_from_cell_array(cellArray)
nCells = size(cellArray,1);
paddedString = '';
for iCell = 1:nCells
    stringToAdd = cellArray{iCell};
    paddedString = [paddedString ' ' stringToAdd];
end
end

%% SUBFUNCTION TO CREATE DYNARE EQUATION STRING FROM MAPS EQUATION STRING
function dynareEqnString = convert_MAPS_eqn_to_dynare_eqn(mapsEqnString)
dynareEqnString = strrep(mapsEqnString,'{t}','');
dynareEqnString = strrep(dynareEqnString,'{t+1}','(+1)');
dynareEqnString = strrep(dynareEqnString,'{t-1}','(-1)');
dynareEqnString = [dynareEqnString ';'];
end
