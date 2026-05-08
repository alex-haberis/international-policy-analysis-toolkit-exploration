classdef ChartSeriesComponentOPPs < ReportComponent
    % This m file defines a concrete chart series report component class.
    % It captures the content from a collection of existing figure
    % handles and adds it to a report. 
    %
    % PUBLIC PROPERTIES:
    %  -> None
    %
    % PUBLIC METHODS:
    %  -> constructor: requires a vector of figure handles
    %  author
    %  -> AddTo: adds the chart component to a report object or section, 
    %  taking the report object (or section) and component as inputs.
    %
    % DETAILS:
    %  -> This m file defines a concrete instance of the reportComponent
    %  class - charts for a report. It contains public methods to instantiate
    %  charts and defines how that can be added to the report object. 
    %  -> This m file, and MAPS's report generator in general, provides an
    %  interface between the user and Matlab's own, complex, report
    %  generation code. 
    %
    % This version: 13/13/2013
    % Author(s): David Bradnum & Kate Reinold
    %
    %% PROPERTIES
    properties(GetAccess = 'private', SetAccess = 'private')
        figureHandles;
        uniqueId;
    end
    %% PUBLIC METHODS
    methods
        %% CONSTRUCTOR
        function obj = ChartSeriesComponentOPPs(figureHandles)
            % Class constructor.
            % INPUTS:
            %   ->  figureHandles: Vector of figure handles from which to
            %   capture content 
            %
            % OUTPUTS:
            %   -> obj: instance of chart series object
            %
            %% CHECK INPUTS
            if nargin<1
                errId = ['MAPS:',mfilename('class'),':BadConstructNargin'];
                generate_and_throw_MAPS_exception(errId,{num2str(nargin)});
            elseif ~is_finite_positive_numeric_column_vector(figureHandles)
                errId = ['MAPS:',mfilename('class'),':BadConstructInput1'];
                generate_and_throw_MAPS_exception(errId);
            end
            
            %% INITIALISE PROPERTIES
            obj.figureHandles = figureHandles;
            obj.uniqueId = char(java.util.UUID.randomUUID().toString());
            
            %% TAG FIGURES WITH UNIQUE ID TO THEM IDENTIFY LATER
            nHandles = size(obj.figureHandles,1);
            for iHandle = 1:nHandles
                try
                iFigure = figure(obj.figureHandles(iHandle));
                catch %#ok<CTCH>
                    errId = ['MAPS:',mfilename('class'),':BadFigHandle'];
                    generate_and_throw_MAPS_exception(errId);
                end
                set(iFigure,'Tag',obj.uniqueId);
            end
        end
        %% ADD TO
        function AddTo(obj,parent)
            % Lay out our collection of figures' content in the specified
            % report object. 
            % INPUTS:
            %   ->  parent: the object to write into (a report or a
            %   section)
            %
            %% CHECK INPUTS
            if nargin<2
                errId = ['MAPS:',mfilename('class'),':AddToBadNargin'];
                generate_and_throw_MAPS_exception(errId,{num2str(nargin-1)});
            elseif ~isa(parent,'RptgenML.CReport')&&...
                    ~isa(parent,'rptgen.cfr_section')
                errId = ['MAPS:',mfilename('class'),':AddToBadInput1'];
                generate_and_throw_MAPS_exception(errId);                
            end            
            %% REFRESH OUTPUT GRAPHICS & INITIALISE DIMENSIONS
            drawnow; 
            figureDisplayDimensions = [13.75 8.25];
            %% ADD FIGURE LOOP (SPECIFYING UNIQUE ID)
            figureLoop = rptgen_hg.chg_fig_loop('TagList',...
                {obj.uniqueId},'LoopType','TAG','ObjectAnchor',true);
            setParent(figureLoop,parent);           
            %% ADD FIGURE SNAPSHOT TO LOOP
            figureSnapshot = rptgen_hg.chg_fig_snap(...
                'ImageFormat','jpeg90',...
                'InvertHardcopy','none',...
                'TitleType','none',...
                'isInline',false,...
                'isResizeFigure','manual',...
                'PrintSize',figureDisplayDimensions*1,...
                'MaxViewportSize',figureDisplayDimensions,...
                'ViewportSize',figureDisplayDimensions,...
                'ViewportType','fixed'...
                );
            %% ADD TO REPORT
            setParent(figureSnapshot,figureLoop);
        end
    end
end