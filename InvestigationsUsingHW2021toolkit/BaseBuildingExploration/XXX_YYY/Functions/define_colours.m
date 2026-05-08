function [BoE_darkblue,BoE_blue,BoE_lightblue,BoE_skyblue,BoE_lightblue2,...
    BoE_crimson,BoE_gray2,BoE_gray,BoE_gold,BoE_green,BoE_pink,DarkGreen,...
    DarkPurple,LightPurple,DarkOrchid,MedOrchid,Turquoise,DarkOrange,...
    Orange,Plum,ppTheme] = define_colours()

BoE_darkblue = [12,20,32]/255;
BoE_blue = [15,68,128]/255;
BoE_lightblue = [55,208,208]/255; 
BoE_skyblue = [75,180,230]/255;
BoE_lightblue2 = [154,234,234]/255;
BoE_crimson = [159,16,51]/255;
BoE_gray2 = [152,135,111]/255;
BoE_gray = [184,189,196]/255;
BoE_gold = [202,161,42]/255;
BoE_green = [95,186,57]/255;
BoE_pink = [196,105,162]/255;

DarkGreen = [57,107,35]/255;
DarkPurple = [71,60,139]/255;
LightPurple = [131,111,255]/255;
DarkOrchid = [104, 34, 139]/255;
MedOrchid = [224,102,255]/255;
Turquoise = [0,229,238]/255;
DarkOrange = [0.8500 0.3250 0.0980];
Orange = [255, 165, 0]/255;
Plum = [157, 7, 89]/255;

% as per PowerPoint classic theme
ppTheme = struct();
ppTheme.boeDarkBlue = [18,39,63]/255;
ppTheme.boeAcqua = [60,215,217]/255;

ppTheme.boeOrange = [255,115,0]/255;
ppTheme.boePurple = [158,113,254]/255;
ppTheme.boeGold = [212,175,55]/255;
ppTheme.boeStone = [196,201,207]/255;

ppTheme.boeGreen =[165,215,0]/255;
ppTheme.boePink = [255,80,200]/255;
ppTheme.boeLightBlue = [82,151,255]/255;
ppTheme.boeYellow = [255,210]/255;
ppTheme.boeSalmon = [255,145,115]/255;
ppTheme.boeRedish = [254,1,91]/255;

end
