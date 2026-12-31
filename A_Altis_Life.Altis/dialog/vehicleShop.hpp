class ASY_vehicleShop {
	idd = 100100;
	name = "ASY_vehicleShop";
	movingEnable = false;
	enableSimulation = true;
	location = "fadeOnly";

	class controlsBackground {
		class Life_RscTitleBackground: Life_RscText
		{
			idc = -1;

			x = 0.0995;
			y = 0.2;
			w = 0.801058;
			h = 0.04;
			colorBackground[] = {0.4,0,0,0.7};
		};
		class MainBackground: Life_RscText
		{
			idc = -1;

			x = 0.0995;
			y = 0.244;
			w = 0.801058;
			h = 0.612;
			colorBackground[] = {0,0,0,0.7};
		};
		class Title: Life_RscTitle
		{
			idc = 100101;

			x = 0.0995;
			y = 0.2;
			w = 0.801058;
			h = 0.04;
			colorText[] = {0.95,0.95,0.95,1};
		};
		class VehicleTitleHeader: Life_RscText
		{
			idc = -1;

			text = "Available";
			x = 0.107;
			y = 0.252;
			w = 0.300397;
			h = 0.04;
			colorBackground[] = {0.4,0,0,0.7};
		};
		class VehicleInfoHeader: Life_RscText
		{
			idc = -1;

			text = "Vehicle Information";
			x = 0.4125;
			y = 0.252;
			w = 0.480635;
			h = 0.04;
			colorBackground[] = {0.4,0,0,0.7};
		};
		/*
		class VehicleInfoBackground: Life_RscText
		{
			idc = -1;

			text = "";
			x = 0.463859 * safezoneW + safezoneX;
			y = 0.39 * safezoneH + safezoneY;
			w = 0.198262 * safezoneW;
			h = 0.275 * safezoneH;
			colorBackground[] = {0.1,0.1,0.1,0.2};
		};
		*/
	};

	class controls {
		class VehicleList: Life_RscListBoxVehShop
		{
			onLBSelChanged = "_this call life_fnc_vehicleShopLBChange;";
			idc = 100102;
			colorSelectBackground[] = {0.95,0.95,0.95,0.4};
			colorSelectBackground2[] = {0.95,0.95,0.95,0.4};
			rowHeight = 0.05;
			period = 0;
			sizeEx = 0.032;

			x = 0.107;
			y = 0.298;
			w = 0.300898;
			h = 0.502;
			colorBackground[] = {0,0,0,0.2};
		};
		class VehicleDetails: Life_RscStructuredText
		{
			idc = 100103;

			x = 0.4125;
			y = 0.38;
			w = 0.481203;
			h = 0.42;
			colorBackground[] = {0.1,0.1,0.1,0.2};
		};
		class VehicleTitle: Life_RscStructuredText
		{
			idc = 100104;

			x = 0.4125;
			y = 0.3;
			w = 0.480628;
			h = 0.0752728;
			colorBackground[] = {0.1,0.1,0.1,0.2};
		};
		class SkinList: Life_RscCombo
		{
			idc = 100105;

			x = 0.413;
			y = 0.8088;
			w = 0.48;
			h = 0.038;
			colorBackground[] = {0.1,0.1,0.1,0.7};
		};
		// class SecurityAlarm: Life_RscCheckbox
		// {
		// 	idc = 100106;
		// 	strings[] = {"No Alarm Installed"};
		// 	checked_strings[] = {"Alarm Installed ($500)"};
		// 	colorText[] = {1,0,0,1};
		// 	colorTextSelect[] = {0,0.9,0,1};
		// 	colorSelectedBg[] = {0.12,0.12,0.12,1};

		// 	x = 0.107;
		// 	y = 0.8088;
		// 	w = 0.3004;
		// 	h = 0.038;
		// 	colorBackground[] = {0,0,0,0};
		// };
		class PurchaseButton: Life_RscButtonMenu
		{
			onButtonClick = "";
			idc = 100107;

			text = "Purchase";
			x = 0.259;
			y = 0.86;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class CloseButton: Life_RscButtonMenu
		{
			onButtonClick = "closeDialog 0;";

			idc = 1011;
			text = "Close";
			x = 0.09875;
			y = 0.86;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
	};
};
