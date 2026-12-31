#define BGX 0.35
#define BGY 0.2
#define BGW 0.3

class Life_Button_Invisible_CBX : Life_RscButtonMenu {
    animTextureNormal = "#(argb,8,8,3)color(1,1,1,0)";
    animTextureDisabled = "#(argb,8,8,3)color(1,1,1,0)";
    animTextureOver = "#(argb,8,8,3)color(1,1,1,0)";
    animTextureFocused = "#(argb,8,8,3)color(1,1,1,0)";
    animTexturePressed = "#(argb,8,8,3)color(1,1,1,0)";
    animTextureDefault = "#(argb,8,8,3)color(1,1,1,0)";
    colorBackground[] = {0, 0, 0, 0};
    colorBackground2[] = {1, 1, 1, 0};
    color[] = {1, 1, 1, 0};
    color2[] = {1, 1, 1, 0};
    colorText[] = {1, 1, 1, 0};
    colorDisabled[] = {1, 1, 1, 0};
};

class pInteraction_Menu_Full {
    idd = 37400;
    onUnload = "";
    movingEnable = false;
    enableSimulation = true;
    class controls {

		class Picture_1: life_RscPictureKeepAspect
		{
			idc = 36450;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = 0.2475 * safezoneW;
			h = 0.44 * safezoneH;
		};
		class Picture_logo: life_RscPictureKeepAspect
		{
			idc = 36453;
            moving = 1;
			text = "images\interactionMenu\asylum_logo.paa";
			onload = "(_this select 0) ctrlSetFade 0.5; (_this select 0) ctrlCommit 0;";
		 	x = ((safeZoneW - ((0.2475 / 2.2) * safeZoneW)) / 1.91 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 2.2) * safeZoneH)) / 1.872 + safeZoneY);
			w = (0.2475 / 2.2) * safezoneW;
			h = (0.44 / 2.2) * safezoneH;
		};
		class Text_1: life_RscPictureKeepAspect
		{
			idc = 38450;
			text = "";
		 	x = ((safeZoneW - ((0.2 / 1.2) * safeZoneW)) / 1.975 + safeZoneX);
			y = 0.33 * safezoneH + safezoneY;
			w = 0.2 * safezoneW;
			h = 0.08 * safezoneH;
		};
		class Button_1: Life_Button_Invisible_CBX
		{
			idc = 37450;
			x = 0.395 * safezoneW + safezoneX;
			y = 0.315 * safezoneH + safezoneY;
			w = 0.25 * safezoneW;
			h = 0.45 * safezoneH;
		};
    };
};


class pInteraction_Menu_Half  {
    idd = 37400;
    onUnload = "";
    movingEnable = true;
    enableSimulation = true;
    class controls {

		class Picture_1: life_RscPictureKeepAspect
		{
			idc = 36450;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = 0.2475 * safezoneW;
			h = 0.44 * safezoneH;
		};
		class Picture_2: life_RscPictureKeepAspect
		{
			idc = 36451;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = 0.2475 * safezoneW;
			h = 0.44 * safezoneH;
		};
		class Picture_logo: life_RscPictureKeepAspect
		{
			idc = 36453;
            moving = 1;
			text = "images\interactionMenu\asylum_logo.paa";
			onload = "(_this select 0) ctrlSetFade 0.5; (_this select 0) ctrlCommit 0;";
		 	x = ((safeZoneW - ((0.2475 / 2.2) * safeZoneW)) / 1.91 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 2.2) * safeZoneH)) / 1.872 + safeZoneY);
			w = (0.2475 / 2.2) * safezoneW;
			h = (0.44 / 2.2) * safezoneH;
		};
		class Text_1: life_RscPictureKeepAspect
		{
			idc = 38450;
			text = "";
			x = 0.515 * safezoneW + safezoneX;
			y = 0.48 * safezoneH + safezoneY;
			w = 0.2 * safezoneW;
			h = 0.08 * safezoneH;
		};
		class Text_2: life_RscPictureKeepAspect
		{
			idc = 38451;
			text = "";
			x = 0.33 * safezoneW + safezoneX;
			y = 0.48 * safezoneH + safezoneY;
			w = 0.2 * safezoneW;
			h = 0.08 * safezoneH;
		};
		class Button_1: Life_Button_Invisible_CBX
		{
			idc = 37450;
            moving = 1;
			x = 0.52 * safezoneW + safezoneX;
			y = 0.32 * safezoneH + safezoneY;
			w = 0.13 * safezoneW;
			h = 0.43 * safezoneH;
		};
        class Button_2: Life_Button_Invisible_CBX
		{
			idc = 37451;
            moving = 1;
			x = 0.39 * safezoneW + safezoneX;
			y = 0.32 * safezoneH + safezoneY;
			w = 0.13 * safezoneW;
			h = 0.43 * safezoneH;
		};

    };
};

///

class pInteraction_Menu_fourth  {
    idd = 37400;
    onUnload = "";
    movingEnable = true;
    enableSimulation = true;
    class controls {

		class Picture_1: life_RscPictureKeepAspect
		{
			idc = 36450;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_2: life_RscPictureKeepAspect
		{
			idc = 36451;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_3: life_RscPictureKeepAspect
		{
			idc = 36452;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_4: life_RscPictureKeepAspect
		{
			idc = 36453;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_logo: life_RscPictureKeepAspect
		{
			idc = 36453;
            moving = 1;
			text = "images\interactionMenu\asylum_logo.paa";
			onload = "(_this select 0) ctrlSetFade 0.5; (_this select 0) ctrlCommit 0;";
		 	x = ((safeZoneW - ((0.2475 / 2.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 2.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 2.2) * safezoneW;
			h = (0.44 / 2.2) * safezoneH;
		};
		class Text_1: life_RscPictureKeepAspect
		{
			idc = 38450;
			text = "";
			x = 0.473 * safezoneW + safezoneX;
			y = 0.375 * safezoneH + safezoneY;
			w = 0.17 * safezoneW;
			h = 0.07 * safezoneH;
		};
		class Text_2: life_RscPictureKeepAspect
		{
			idc = 38451;
			text = "";
			x = 0.473 * safezoneW + safezoneX;
			y = 0.55 * safezoneH + safezoneY;
			w = 0.17 * safezoneW;
			h = 0.07 * safezoneH;
		};
		class Text_3: life_RscPictureKeepAspect
		{
			idc = 38452;
			text = "";
			x = 0.355 * safezoneW + safezoneX;
			y = 0.55 * safezoneH + safezoneY;
			w = 0.17 * safezoneW;
			h = 0.07 * safezoneH;
		};
		class Text_4: life_RscPictureKeepAspect
		{
			idc = 38453;
			text = "";
			x = 0.355 * safezoneW + safezoneX;
			y = 0.375 * safezoneH + safezoneY;
			w = 0.17 * safezoneW;
			h = 0.07 * safezoneH;
		};
		class Button_1: Life_Button_Invisible_CBX
		{
			idc = 37450;
            moving = 1;
			x = 0.50 * safezoneW + safezoneX;
			y = 0.32 * safezoneH + safezoneY;
			w = 0.11 * safezoneW;
			h = 0.18 * safezoneH;
		};
		class Button_2: Life_Button_Invisible_CBX
		{
			idc = 37451;
            moving = 1;
			x = 0.50 * safezoneW + safezoneX;
			y = 0.5 * safezoneH + safezoneY;
			w = 0.11 * safezoneW;
			h = 0.18 * safezoneH;
		};
        class Button_3: Life_Button_Invisible_CBX
		{
			idc = 37452;
            moving = 1;
			x = 0.39 * safezoneW + safezoneX;
			y = 0.50 * safezoneH + safezoneY;
			w = 0.11 * safezoneW;
			h = 0.18 * safezoneH;
		};
		class Button_4: Life_Button_Invisible_CBX
		{
			idc = 37453;
            moving = 1;
			x = 0.39 * safezoneW + safezoneX;
			y = 0.32 * safezoneH + safezoneY;
			w = 0.11 * safezoneW;
			h = 0.18 * safezoneH;
		};
    };
};
////

class pInteraction_Menu_eighth  {
    idd = 37400;
    onUnload = "";
    movingEnable = true;
    enableSimulation = true;
    class controls {


		class Picture_1: life_RscPictureKeepAspect
		{
			idc = 36450;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_2: life_RscPictureKeepAspect
		{
			idc = 36451;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_3: life_RscPictureKeepAspect
		{
			idc = 36452;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_4: life_RscPictureKeepAspect
		{
			idc = 36453;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_5: life_RscPictureKeepAspect
		{
			idc = 36454;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_6: life_RscPictureKeepAspect
		{
			idc = 36455;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_7: life_RscPictureKeepAspect
		{
			idc = 36456;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_8: life_RscPictureKeepAspect
		{
			idc = 36457;
            moving = 1;
			text = "";
		 	x = ((safeZoneW - ((0.2475 / 1.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 1.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 1.2) * safezoneW;
			h = (0.44 / 1.2) * safezoneH;
		};
		class Picture_logo: life_RscPictureKeepAspect
		{
			idc = 36453;
            moving = 1;
			text = "images\interactionMenu\asylum_logo.paa";
			onload = "(_this select 0) ctrlSetFade 0.5; (_this select 0) ctrlCommit 0;";
		 	x = ((safeZoneW - ((0.2475 / 2.2) * safeZoneW)) / 2 + safeZoneX);
     		y = ((safeZoneH - ((0.44 / 2.2) * safeZoneH)) / 2 + safeZoneY);
			w = (0.2475 / 2.2) * safezoneW;
			h = (0.44 / 2.2) * safezoneH;
		};
		class Text_1: life_RscPictureKeepAspect
		{
			idc = 38450;
			text = "";
			x = 0.51 * safezoneW + safezoneX;
			y = 0.34 * safezoneH + safezoneY;
			w = 0.0402188 * safezoneW;
			h = 0.055 * safezoneH;
		};
		class Text_2: life_RscPictureKeepAspect
		{
			idc = 38451;
			text = "";
			x = 0.555 * safezoneW + safezoneX;
			y = 0.426 * safezoneH + safezoneY;
			w = 0.0402188 * safezoneW;
			h = 0.055 * safezoneH;
		};
		class Text_3: life_RscPictureKeepAspect
		{
			idc = 38452;
			text = "";
			x = 0.555 * safezoneW + safezoneX;
			y = 0.52 * safezoneH + safezoneY;
			w = 0.0402188 * safezoneW;
			h = 0.055 * safezoneH;
		};
		class Text_4: life_RscPictureKeepAspect
		{
			idc = 38453;
			text = "";
			x = 0.51 * safezoneW + safezoneX;
			y = 0.61 * safezoneH + safezoneY;
			w = 0.0402188 * safezoneW;
			h = 0.055 * safezoneH;
		};
		class Text_5: life_RscPictureKeepAspect
		{
			idc = 38454;
			text = "";
			x = 0.45 * safezoneW + safezoneX;
			y = 0.61 * safezoneH + safezoneY;
			w = 0.0402188 * safezoneW;
			h = 0.055 * safezoneH;
		};
		class Text_6: life_RscPictureKeepAspect
		{
			idc = 38455;
			text = "";
			x = 0.406125 * safezoneW + safezoneX;
			y = 0.52 * safezoneH + safezoneY;
			w = 0.0391876 * safezoneW;
			h = 0.0528 * safezoneH;
		};
		class Text_7: life_RscPictureKeepAspect
		{
			idc = 38456;
			text = "";
			x = 0.405 * safezoneW + safezoneX;
			y = 0.426 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.055 * safezoneH;
		};
		class Text_8: life_RscPictureKeepAspect
		{
			idc = 38457;
			text = "";
			x = 0.45 * safezoneW + safezoneX;
			y = 0.34 * safezoneH + safezoneY;
			w = 0.0391876 * safezoneW;
			h = 0.0528 * safezoneH;
		};
        class Button_1: Life_Button_Invisible_CBX
		{
			idc = 37450;
            moving = 1;
			x = 0.5 * safezoneW + safezoneX;
			y = 0.32 * safezoneH + safezoneY;
			w = 0.065 * safezoneW;
			h = 0.11 * safezoneH;
		};
		class Button_2: Life_Button_Invisible_CBX
		{
			idc = 37451;
            moving = 1;
			x = 0.545 * safezoneW + safezoneX;
			y = 0.4 * safezoneH + safezoneY;
			w = 0.06 * safezoneW;
			h = 0.1 * safezoneH;
		};
		class Button_3: Life_Button_Invisible_CBX
		{
			idc = 37452;
            moving = 1;
			x = 0.545 * safezoneW + safezoneX;
			y = 0.505 * safezoneH + safezoneY;
			w = 0.06 * safezoneW;
			h = 0.1 * safezoneH;
		};
		class Button_4: Life_Button_Invisible_CBX
		{
			idc = 37453;
            moving = 1;
			x = 0.5 * safezoneW + safezoneX;
			y = 0.575 * safezoneH + safezoneY;
			w = 0.065 * safezoneW;
			h = 0.11 * safezoneH;
		};
		class Button_5: Life_Button_Invisible_CBX
		{
			idc = 37454;
            moving = 1;
			x = 0.435 * safezoneW + safezoneX;
			y = 0.575 * safezoneH + safezoneY;
			w = 0.065 * safezoneW;
			h = 0.11 * safezoneH;
		};
		class Button_6: Life_Button_Invisible_CBX
		{
			idc = 37455;
            moving = 1;
			x = 0.4 * safezoneW + safezoneX;
			y = 0.505 * safezoneH + safezoneY;
			w = 0.06 * safezoneW;
			h = 0.1 * safezoneH;
		};
		class Button_7: Life_Button_Invisible_CBX
		{
			idc = 37456;
            moving = 1;
			x = 0.4 * safezoneW + safezoneX;
			y = 0.4 * safezoneH + safezoneY;
			w = 0.06 * safezoneW;
			h = 0.1 * safezoneH;
		};
		class Button_8: Life_Button_Invisible_CBX
		{
			idc = 37457;
            moving = 1;
			x = 0.435 * safezoneW + safezoneX;
			y = 0.32 * safezoneH + safezoneY;
			w = 0.065 * safezoneW;
			h = 0.11 * safezoneH;
		};
    };
};

