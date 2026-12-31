class Life_vehicles_menu {
	idd = 31900;
	name= "life_vehicles_menu";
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

			text = "images\phone.paa";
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
			tooltip = "Go back to home screen";
		};
		class VehiclesList: Life_RscListBox
		{
			idc = 31901;
			colorSelectBackground[] = {0.6,0.6,0.6,0.25};
			colorSelectBackground2[] = {0.6,0.6,0.6,0.25};
			rowHeight = 0.05;
			sizeEx = GUI_TEXT_SIZE_SMALL;
			onLBSelChanged = "_this call life_fnc_vehiclesMenuSelect";

			x = -6.95 * UI_GRID_W + UI_GRID_X;
			y = -12.08 * UI_GRID_H + UI_GRID_Y;
			w = 13.638 * UI_GRID_W;
			h = 20 * UI_GRID_H;
			colorBackground[] = {0,0,0,0.5};
		};
		class VehicleTitle: Life_RscStructuredText
		{
			idc = 31902;

			x = -6.95 * UI_GRID_W + UI_GRID_X;
			y = -13.50 * UI_GRID_H + UI_GRID_Y;
			w = 13.638 * UI_GRID_W;
			h = 1.35 * UI_GRID_H;
			colorBackground[] = {0,0,0,0.5};
		};
		class PriceLabel: Life_RscText
		{
			idc = -1;
			text = "Price:";
			x = -6.95 * UI_GRID_W + UI_GRID_X;
			y = 8.30 * UI_GRID_H + UI_GRID_Y;
			w = 3 * UI_GRID_W;
			h = 0.8 * UI_GRID_H;
			sizeEx = GUI_TEXT_SIZE_SMALL;
			colorBackground[] = {0,0,0,0.5};
		};
		class PriceDisplay: Life_RscText
		{
			idc = 31903;
			text = "$0";
			x = -3.8 * UI_GRID_W + UI_GRID_X;
			y = 8.30 * UI_GRID_H + UI_GRID_Y;
			w = 4 * UI_GRID_W;
			h = 0.8 * UI_GRID_H;
			sizeEx = GUI_TEXT_SIZE_SMALL;
			colorBackground[] = {0,0,0,0.5};
			colorText[] = {0.2,0.8,0.2,1};
		};
		class PurchaseButton: Life_RscButtonMenu
		{
			idc = 31904;
			text = "Purchase";
			onButtonClick = "[] spawn life_fnc_vehiclesPurchase";
			x = -6.95 * UI_GRID_W + UI_GRID_X;
			y = 9.35 * UI_GRID_H + UI_GRID_Y;
			w = 13.638 * UI_GRID_W;
			h = 1 * UI_GRID_H;
			colorBackground[] = {0.2,0.2,0.2,0.8};
		};
	};
};
