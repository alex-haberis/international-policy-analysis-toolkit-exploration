clear all
clc

%% LOAD INFO
load('FRBUS_mcap_shocks_info.mat')

%% BUILD SHOCKS TEXT
nShocks = size(shock_names,1);
shocksText = 'shocks;';
for iShock = 1:nShocks
    varLine = ['var      ',shock_names{iShock,1},';'];
    stdLine = ['stderr   ',num2str(shocks_vc(iShock,iShock)),';'];
    shocksText = [shocksText newline varLine newline stdLine];
end
shocksText = [shocksText newline 'end;'];

%% BUILD STEADY STATE INFO
endo_names_str = M_.endo_names;
nEndo = size(endo_names_str,1);
ssText = '';
for iEndo = 1:nEndo
    ssEquation = [endo_names(iEndo,:),' = 0;'];
    ssText = [ssText newline ssEquation];
end