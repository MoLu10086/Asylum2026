class Life_Clothing {
	idd = 3100;
	name= "Life_Clothing";
	movingEnable = false;
	enableSimulation = true;
	location = "fadeOnly";

	class controlsBackground {
		class Life_RscTitleBackground: Life_RscText
		{
			idc = -1;

			x = 0.159687 * safezoneW + safezoneX;
			y = 0.214 * safezoneH + safezoneY;
			w = 0.189166 * safezoneW;
			h = 0.0214815 * safezoneH;
			colorBackground[] = {0.4,0,0,0.7};
		};
		class MainBackground: Life_RscText
		{
			idc = -1;

			x = 0.159687 * safezoneW + safezoneX;
			y = 0.258 * safezoneH + safezoneY;
			w = 0.189166 * safezoneW;
			h = 0.254815 * safezoneH;
			colorBackground[] = {0,0,0,0.7};
		};
	};

	class controls
	{
		class ClothingList: Life_RscListBox
		{
			idc = 3101;
			colorSelectBackground[] = {0.95,0.95,0.95,0.4};
			colorSelectBackground2[] = {0.95,0.95,0.95,0.4};
			rowHeight = 0.05;
			period = 0;
			sizeEx = 0.032;
			default = 1;

			x = 0.160719 * safezoneW + safezoneX;
			y = 0.2624 * safezoneH + safezoneY;
			w = 0.187083 * safezoneW;
			h = 0.221296 * safezoneH;
			colorBackground[] = {0,0,0,0.2};
		};
		class FilterList: Life_RscCombo
		{
			idc = 3102;

			x = 0.159687 * safezoneW + safezoneX;
			y = 0.236 * safezoneH + safezoneY;
			w = 0.189166 * safezoneW;
			h = 0.0214815 * safezoneH;
			colorBackground[] = {0,0,0,0.7};
		};
		class Title: Life_RscTitle
		{
			idc = 3103;

			x = 0.159687 * safezoneW + safezoneX;
			y = 0.214 * safezoneH + safezoneY;
			w = 0.189166 * safezoneW;
			h = 0.0214815 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
		};
		class TotalLabel: Life_RscText
		{
			idc = 3104;
			style = 2;
			sizeEx = 0.034;

			text = "Total Cost";
			x = 0.160719 * safezoneW + safezoneX;
			y = 0.4846 * safezoneH + safezoneY;
			w = 0.0525 * safezoneW;
			h = 0.0274074 * safezoneH;
			colorBackground[] = {0,0,0,0.2};
		};
		class TotalValue: Life_RscText
		{
			idc = 3106;
			style = 2;
			sizeEx = 0.034;

			text = "0";
			x = 0.214344 * safezoneW + safezoneX;
			y = 0.4846 * safezoneH + safezoneY;
			w = 0.0395833 * safezoneW;
			h = 0.0274074 * safezoneH;
			colorText[] = {0.56,1,0.6,1};
			colorBackground[] = {0,0,0,0.2};
		};
		class PriceLabel: Life_RscText
		{
			idc = 3105;
			style = 2;
			sizeEx = 0.034;

			text = "Item Price";
			x = 0.255594 * safezoneW + safezoneX;
			y = 0.4846 * safezoneH + safezoneY;
			w = 0.0525 * safezoneW;
			h = 0.0274074 * safezoneH;
			colorBackground[] = {0,0,0,0.2};
		};
		class PriceValue: Life_RscText
		{
			idc = 3107;
			style = 2;
			sizeEx = 0.034;

			text = "0";
			x = 0.309219 * safezoneW + safezoneX;
			y = 0.4846 * safezoneH + safezoneY;
			w = 0.0391667 * safezoneW;
			h = 0.0274074 * safezoneH;
			colorText[] = {0.56,1,0.6,1};
			colorBackground[] = {0,0,0,0.2};
		};
		class CloseButtonKey: Life_RscButtonMenu
		{
			idc = 1000;
			onButtonClick = "closeDialog 0";

			text = "Cancel";
			x = 0.223609 * safezoneW + safezoneX;
			y = 0.51518 * safezoneH + safezoneY;
			w = 0.061875 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class BuyButtonKey: Life_RscButtonMenu
		{
			idc = 1001;

			text = "Buy";
			x = 0.159687 * safezoneW + safezoneX;
			y = 0.51518 * safezoneH + safezoneY;
			w = 0.061875 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class VisionButtonKey: Life_RscButtonMenu
		{
			idc = 1002;

			text = "Vision";
			x = 0.287 * safezoneW + safezoneX;
			y = 0.51518 * safezoneH + safezoneY;
			w = 0.061875 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
	};
};
