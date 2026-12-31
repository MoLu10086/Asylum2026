class Life_inventory_menu {
	idd = 361000;
	name= "life_inventory_menu";
	movingEnable = false;
	enableSimulation = true;

	class Life_PhoneButton: Life_RscButtonMenu {
		animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureOver = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
		animTexturePressed = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
		onLoad = "(_this select 0) ctrlShow false";
	};

	class controlsBackground {

		class PhoneWallpaper: Life_RscPictureKeepAspect
		{
			idc = 90300;
			onLoad = "(_this select 0 ) ctrlSetText ('images\wallpapers\' + ((life_wallpapers select (life_wallpapers findIf {(_x select 0) isEqualTo life_wallpaper})) select 1))";

			x = -28.96 * UI_GRID_W + UI_GRID_X;
			y = -16.44 * UI_GRID_H + UI_GRID_Y;
			w = 57.6002 * UI_GRID_W;
			h = 32.1625 * UI_GRID_H;
			colorBackground[] = {0,0,0,0};
		};
		class PhoneFrame: Life_RscPictureKeepAspect
		{
			idc = -1;

			text = "images\phone.paa"; //--- ToDo: Localize;
			x = -28.96 * UI_GRID_W + UI_GRID_X;
			y = -16.2 * UI_GRID_H + UI_GRID_Y;
			w = 57.6002 * UI_GRID_W;
			h = 31.8655 * UI_GRID_H;
			colorBackground[] = {0,0,0,0};
		};
		class StatusTextLeft: Life_RscStructuredText
		{
			idc = 90301;
			onLoad = "(_this select 0) ctrlShow false";

			x = -6.51 * UI_GRID_W + UI_GRID_X;
			y = -15.36 * UI_GRID_H + UI_GRID_Y;
			w = 13.248 * UI_GRID_W;
			h = 0.675001 * UI_GRID_H;
		};
		class StatusTextCenter: Life_RscStructuredText
		{
			idc = 90302;
			onLoad = "(_this select 0) ctrlShow false";

			x = -7.01 * UI_GRID_W + UI_GRID_X;
			y = -15.36 * UI_GRID_H + UI_GRID_Y;
			w = 13.248 * UI_GRID_W;
			h = 0.675001 * UI_GRID_H;
		};
		class StatusTextRight: Life_RscStructuredText
		{
			idc = 90303;
			onLoad = "(_this select 0) ctrlShow false";

			x = -7.51 * UI_GRID_W + UI_GRID_X;
			y = -15.36 * UI_GRID_H + UI_GRID_Y;
			w = 13.248 * UI_GRID_W;
			h = 0.675001 * UI_GRID_H;
		};
	};

	class controls {

		class HomeButton: Life_PhoneButton
		{
			onButtonClick = "closeDialog 0";
			onLoad = "(_this select 0) ctrlShow true";
			idc = 1005;

			x = -3.08 * UI_GRID_W + UI_GRID_X;
			y = 14.50 * UI_GRID_H + UI_GRID_Y;
			w = 5.66402 * UI_GRID_W;
			h = 1 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			tooltip = "Go back to home screen"; //--- ToDo: Localize;
		};
        class ItemList: Life_RscListBox
        {
        	idc = 361001;
        	colorSelectBackground[] = {0.6,0.6,0.6,0.25};
        	colorSelectBackground2[] = {0.6,0.6,0.6,0.25};
        	rowHeight = 0.045;

        	x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = -13.5 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 20.885 * UI_GRID_H;
        	colorBackground[] = {0,0,0,0.5};
        	sizeEx = GUI_TEXT_SIZE_SMALL;
        };
        class ItemSelectCount: Life_RscEdit
        {
        	idc = 361002;

        	text = "1"; //--- ToDo: Localize;
        	x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = 7.55 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 1.188 * UI_GRID_H;
        };
        class NearPlayers: Life_RscCombo
        {
        	idc = 361003;

        	x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = 8.88 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 1.161 * UI_GRID_H;
        	sizeEx = GUI_TEXT_SIZE_SMALL;
        };
        class GiveButton: Life_RscButtonMenu
        {
        	idc = 361004;

        	text = "Give"; //--- ToDo: Localize;
        	x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = 10.14 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 1.188 * UI_GRID_H;
        	colorText[] = {1,1,1,1};
        	colorBackground[] = {0.5,0,0,0.5};
        };
        class UseButton: Life_RscButtonMenu
        {
        	idc = 361005;

        	text = "Use"; //--- ToDo: Localize;
        	x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = 11.42 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 1.188 * UI_GRID_H;
        	colorText[] = {1,1,1,1};
        	colorBackground[] = {0.5,0,0,0.5};
        };
        class DropButton: Life_RscButtonMenu
        {
        	idc = 361006;

        	text = "Drop"; //--- ToDo: Localize;
        	x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = 12.7 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 1.188 * UI_GRID_H;
        	colorText[] = {1,1,1,1};
        	colorBackground[] = {0.5,0,0,0.5};
        };
	};
};
