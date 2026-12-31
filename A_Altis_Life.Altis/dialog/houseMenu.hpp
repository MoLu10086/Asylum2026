class Life_HouseMenuButton: Life_AdminRscButtonMenu {
	size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.68)";

	class TextPos {
		left = "0.25 * (((safezoneW / safezoneH) min 1.2) / 40)";
		top = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 20) - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.95)) / 2";
		right = 0.005;
		bottom = 0.0;
	};
};

class houseMenu {
	idd = 2100;
	location = "fadeOnly";
	movingEnable = 0;
	enableSimulation = 1;

	class controlsBackground {
		class MainBackground: Life_RscText
		{
			idc = -1;

			x = 0.335 * safezoneW + safezoneX;
			y = 0.313 * safezoneH + safezoneY;
			w = 0.33 * safezoneW;
			h = 0.374 * safezoneH;
			colorBackground[] = {0,0,0,0.8};
		};
		class TitleBackground: Life_RscTitle
		{
			idc = -1;

			x = 0.335 * safezoneW + safezoneX;
			y = 0.2888 * safezoneH + safezoneY;
			w = 0.33 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.4,0,0,0.7};
		};
		class Title: Life_RscTitle
		{
			idc = 2101;
			style = 2;

			text = "House Management"; //--- ToDo: Localize;
			x = 0.335 * safezoneW + safezoneX;
			y = 0.2888 * safezoneH + safezoneY;
			w = 0.33 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.4,0,0,0.7};
		};
	};

	class controls {
		class HouseInfo: Life_RscStructuredText
		{
			idc = 2102;

			text = ""; //--- ToDo: Localize;
			x = 0.340156 * safezoneW + safezoneX;
			y = 0.324 * safezoneH + safezoneY;
			w = 0.108281 * safezoneW;
			h = 0.297 * safezoneH;
			colorBackground[] = {0,0,0,0.5};
		};
		class ButtonClose : life_RscButtonMenu
		{
			idc = 2103;
			text = "Close";
			onButtonClick = "closeDialog 0;";
			x = 0.335 * safezoneW + safezoneX;
			y = 0.6892 * safezoneH + safezoneY;
			w = 0.0644531 * safezoneW;
			h = 0.0249999 * safezoneH;
		};
		class LightsColor: Life_RscXListBox
		{
			idc = 2104;

			x = 0.340156 * safezoneW + safezoneX;
			y = 0.6298 * safezoneH + safezoneY;
			w = 0.108281 * safezoneW;
			h = 0.0249999 * safezoneH;
		};
		class LightsButton: Life_HouseMenuButton
		{
			idc = 2105;

			text = "Turn Lights On"; //--- ToDo: Localize;
			x = 0.340156 * safezoneW + safezoneX;
			y = 0.65796 * safezoneH + safezoneY;
			w = 0.108281 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class ViewStorage: Life_HouseMenuButton
		{
			idc = 2106;

			text = "View Storage"; //--- ToDo: Localize;
			x = 0.45875 * safezoneW + safezoneX;
			y = 0.324 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class UnlockStorage: Life_HouseMenuButton
		{
			idc = 2107;

			text = "Unlock Storage"; //--- ToDo: Localize;
			x = 0.559812 * safezoneW + safezoneX;
			y = 0.324 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class UpgradeVirtual: Life_HouseMenuButton
		{
			idc = 2108;

			text = "Upgrade Virtual Inv"; //--- ToDo: Localize;
			x = 0.45875 * safezoneW + safezoneX;
			y = 0.357 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class UpgradePhysical: Life_HouseMenuButton
		{
			idc = 2109;

			text = "Upgrade Physical Inv"; //--- ToDo: Localize;
			x = 0.559812 * safezoneW + safezoneX;
			y = 0.357 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class ManageKeys: Life_HouseMenuButton
		{
			idc = 2110;

			text = "Manage Keys"; //--- ToDo: Localize;
			x = 0.45875 * safezoneW + safezoneX;
			y = 0.39 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class ViewKeyholders: Life_HouseMenuButton
		{
			idc = 2111;

			text = "View Key Holders"; //--- ToDo: Localize;
			x = 0.559812 * safezoneW + safezoneX;
			y = 0.39 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class SellMarket: Life_HouseMenuButton
		{
			idc = 2112;

			text = "Sell to Market"; //--- ToDo: Localize;
			x = 0.45875 * safezoneW + safezoneX;
			y = 0.423 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class ListSale: Life_HouseMenuButton
		{
			idc = 2113;

			text = "List for Sale"; //--- ToDo: Localize;
			x = 0.559812 * safezoneW + safezoneX;
			y = 0.423 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class AddAgingBarrel: Life_HouseMenuButton
		{
			idc = 2114;

			text = ""; //--- ToDo: Localize;
			x = 0.45875 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class tempButton1: Life_HouseMenuButton
		{
			idc = 2115;

			x = 0.559812 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class tempButton2: Life_HouseMenuButton
		{
			idc = 2116;

			x = 0.45875 * safezoneW + safezoneX;
			y = 0.489 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class tempButton3: Life_HouseMenuButton
		{
			idc = 2117;

			x = 0.559812 * safezoneW + safezoneX;
			y = 0.489 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class tempButton4: Life_HouseMenuButton
		{
			idc = 2118;

			x = 0.45875 * safezoneW + safezoneX;
			y = 0.522 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
		class tempButton5: Life_HouseMenuButton
		{
			idc = 2119;

			x = 0.559812 * safezoneW + safezoneX;
			y = 0.522 * safezoneH + safezoneY;
			w = 0.094875 * safezoneW;
			h = 0.0249999 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H;
		};
	};
};
