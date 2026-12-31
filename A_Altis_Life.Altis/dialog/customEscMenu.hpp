#include "\A3\ui_f\hpp\defineCommonGrids.inc"

class Life_EscapeMenuButton : Life_RscButtonMenu {

    animTextureNormal = "#(argb,8,8,3)color(1,1,1,1)";
    animTextureDisabled = "#(argb,8,8,3)color(1,1,1,1)";
    animTextureOver = "#(argb,8,8,3)color(1,1,1,1)";
    animTextureFocused = "#(argb,8,8,3)color(1,1,1,1)";
    animTexturePressed = "#(argb,8,8,3)color(1,1,1,1)";
    animTextureDefault = "#(argb,8,8,3)color(1,1,1,1)";
    colorBackground[] = {0,0,0,0.8};
    colorBackgroundFocused[] = {1,1,1,1};
    colorBackground2[] = {0.75,0.75,0.75,1};
    color[] = {1,1,1,1};
    colorFocused[] = {0,0,0,1};
    color2[] = {0,0,0,1};
    colorText[] = {1,1,1,1};
    colorDisabled[] = {1,1,1,0.25};
    colorSecondary[] = {1,1,1,1};
    colorFocusedSecondary[] = {0,0,0,1};
    color2Secondary[] = {0,0,0,1};
    colorDisabledSecondary[] = {1,1,1,0.25};
};

class Life_EscapeMenuHeader: Life_StructuredText {

    idc = -1;
    text = "";

    x = 1 * GUI_GRID_W + GUI_GRID_X;
    y = 8.6 * GUI_GRID_H + GUI_GRID_Y;
    w = 15 * (((safezoneW / safezoneH) min 1.2) / 40);
    h = 1 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25);
    colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.13])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.54])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.21])", "(profilenamespace getvariable ['GUI_BCG_RGB_A',0.8])"};
};

class AsylumWikiLinkButton : Life_EscapeMenuButton {url = "https://my.asylum-redux.com/wiki";};
class AsylumDiscordLinkButton : Life_EscapeMenuButton {url = "https://discord.gg/asylumredux";};
class AsylumMyAsylumButton : Life_EscapeMenuButton {url = "https://my.asylum-redux.com/";};
class AsylumTeamspeakLinkButton : Life_EscapeMenuButton {url = "ts3server://ts3.asylum-redux.com";};
class AsylumForumsLinkButton : Life_EscapeMenuButton {url = "https://my.asylum-redux.com/";};
