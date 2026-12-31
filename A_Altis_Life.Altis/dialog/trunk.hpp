class Life_TrunkRscButtonMenu: Life_RscShortcutButton {
	idc = -1;
	type = 16;
	style = "0x02 + 0xC0";
	default = 0;
	shadow = 0;
	x = 0;
	y = 0;
	w = 0.095589;
	h = 0.039216;
	animTextureNormal = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureDisabled = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureOver = "#(argb,8,8,3)color(1,1,1,0.5)";
	animTextureFocused = "#(argb,8,8,3)color(1,1,1,1)";
	animTexturePressed = "#(argb,8,8,3)color(1,1,1,1)";
	animTextureDefault = "#(argb,8,8,3)color(1,1,1,1)";
	colorBackground[] = {0, 0, 0, 0.8};
	colorBackground2[] = {1, 1, 1, 0.5};
	color[] = {1, 1, 1, 1};
	color2[] = {1, 1, 1, 1};
	colorText[] = {1, 1, 1, 1};
	colorDisabled[] = {1, 1, 1, 0.25};
	period = 1.2;
	periodFocus = 1.2;
	periodOver = 1.2;
	size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.80)";
	sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";

	class TextPos {
		left = "0.20 * (((safezoneW / safezoneH) min 1.2) / 40)";
		top = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 20) - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.75)) / 2";
		right = 0.005;
		bottom = 0.0;
	};

  class Attributes {
		font = "PuristaMedium";
		color = "#E5E5E5";
		align = "center";
		shadow = "false";
	};

	class ShortcutPos {
		left = "(6.25 *(((safezoneW / safezoneH) min 1.2) / 40)) - 0.0225 - 0.005";
		top = 0.005;
		w = 0.0225;
		h = 0.03;
	};
};

class TrunkMenu {
	idd = 4500;
	name = "TrunkMenu";
	movingEnable = 0;
	enableSimulation = 1;

	class controlsBackground {
		class RscTitleBackground: Life_RscText
		{
			idc = -1;

			x = 0.350469 * safezoneW + safezoneX;
			y = 0.291 * safezoneH + safezoneY;
			w = 0.299062 * safezoneW;
			h = 0.022 * safezoneH;
			colorBackground[] = {0.4,0,0,0.7};
		};
		class RscBackground: Life_RscText
		{
			idc = -1;

			x = 0.350469 * safezoneW + safezoneX;
			y = 0.313 * safezoneH + safezoneY;
			w = 0.299062 * safezoneW;
			h = 0.396 * safezoneH;
			colorBackground[] = {0,0,0,0.7};
		};
		class RscTitleText: Life_RscTitle
		{
			idc = 4501;

			x = 0.350469 * safezoneW + safezoneX;
			y = 0.291 * safezoneH + safezoneY;
			w = 0.299062 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
		};
		class VehicleWeight: Life_RscTitle
		{
			idc = 4504;
			style = 1;

			x = 0.350469 * safezoneW + safezoneX;
			y = 0.291 * safezoneH + safezoneY;
			w = 0.299062 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
		};
		class RscTrunkText: Life_RscText
		{
			idc = -1;
			sizeEx = 0.04;

			text = "Trunk Inventory";
			x = 0.360781 * safezoneW + safezoneX;
			y = 0.357 * safezoneH + safezoneY;
			w = 0.12375 * safezoneW;
			h = 0.022 * safezoneH;
			colorBackground[] = {0.4,0,0,0.7};
		};
		class RscPlayerText: Life_RscText
		{
			idc = -1;
			sizeEx = 0.04;

			text = "Player Inventory";
			x = 0.515469 * safezoneW + safezoneX;
			y = 0.357 * safezoneH + safezoneY;
			w = 0.12375 * safezoneW;
			h = 0.022 * safezoneH;
			colorBackground[] = {0.4,0,0,0.7};
		};
	};

	class Controls {
		class TrunkGear: Life_RscListBox
		{
			idc = 4502;
			onLBDblClick = "if (life_is_virtual) then {[4502,4505,true,false] call life_fnc_doubleClickItem;} else {[4502,4505,true,true] call life_fnc_doubleClickItem;};";
			sizeEx = 0.030;

			x = 0.360781 * safezoneW + safezoneX;
			y = 0.379 * safezoneH + safezoneY;
			w = 0.12375 * safezoneW;
			h = 0.253 * safezoneH;
		};
		class PlayerGear: Life_RscListBox
		{
			idc = 4503;
			onLBDblClick = "if (life_is_virtual) then {[4503,4506,false,false] call life_fnc_doubleClickItem;} else {[4503,4506,false,true] call life_fnc_doubleClickItem;};";
			sizeEx = 0.030;

			x = 0.515469 * safezoneW + safezoneX;
			y = 0.379 * safezoneH + safezoneY;
			w = 0.12375 * safezoneW;
			h = 0.253 * safezoneH;
		};
		class TrunkEdit: Life_RscEdit
		{
			idc = 4505;
			sizeEx = 0.030;

			text = "0";
			x = 0.360781 * safezoneW + safezoneX;
			y = 0.6408 * safezoneH + safezoneY;
			w = 0.12375 * safezoneW;
			h = 0.0176 * safezoneH;
		};
		class PlayerEdit: Life_RscEdit
		{
			idc = 4506;
			sizeEx = 0.030;

			text = "0";
			x = 0.515469 * safezoneW + safezoneX;
			y = 0.6408 * safezoneH + safezoneY;
			w = 0.12375 * safezoneW;
			h = 0.0176 * safezoneH;
		};
		class SwitchType: Life_RscButtonMenu
		{
			onButtonClick = "if (life_is_virtual) then {((findDisplay 4500) displayCtrl 4518) ctrlSetText ""Switch to Virtual Inventory""; ctrlShow [4509, false]; life_is_virtual = false;	if !(life_adminForce) then {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;} else {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshAdminInventory;}; ctrlEnable[4518,false];	[]spawn{uiSleep 0.5;ctrlEnable[4518,true];};} else {((findDisplay 4500) displayCtrl 4518) ctrlSetText ""Switch to Physical Inventory""; ctrlShow [4509, true]; life_is_virtual = true; if !(life_adminForce) then {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;} else {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshAdminInventory;}; ctrlEnable[4518,false]; []spawn{uiSleep 0.5;ctrlEnable[4518,true];};};";
			idc = 4518;

			x = 0.360781 * safezoneW + safezoneX;
			y = 0.324 * safezoneH + safezoneY;
			w = 0.278437 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};
		};
		class MoveUp: Life_TrunkRscButtonMenu
		{
			onButtonClick = "[life_is_virtual, true] call life_fnc_moveItemInventory";
			idc = 4519;

			text = "/\";
			x = 0.492781 * safezoneW + safezoneX;
			y = 0.445 * safezoneH + safezoneY;
			w = 0.0154688 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};
			tooltip = "Move item up";
		};
		class MoveDown: Life_TrunkRscButtonMenu
		{
			onButtonClick = "[life_is_virtual, false] call life_fnc_moveItemInventory";
			idc = 4520;
			sizeEx = 0.0001;

			text = "\/";
			x = 0.492781 * safezoneW + safezoneX;
			y = 0.533 * safezoneH + safezoneY;
			w = 0.0154688 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};
			tooltip = "Move item down";
		};
		class DropTrunkItem: Life_RscButtonMenu
		{
			idc = 4521;
			onButtonClick = "[] spawn life_fnc_dropTrunkInventory;";

			text = "Drop";
			x = 0.427812 * safezoneW + safezoneX;
			y = 0.665 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};
		};
		class TakeItem: Life_RscButtonMenu
		{
			idc = 4507;
			onButtonClick = "[] call life_fnc_takeInventory; ctrlEnable[4507,false];ctrlEnable[4508,false];ctrlEnable[4522,false];ctrlEnable[4521,false];[]spawn{uiSleep 0.5; ctrlEnable[4507,true];ctrlEnable[4508,true];};";

			text = "Take";
			x = 0.360781 * safezoneW + safezoneX;
			y = 0.665 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};
		};
		class DropPlayerItem: Life_RscButtonMenu
		{
			idc = 4522;
			onButtonClick = "[] spawn life_fnc_dropPlayerInventory;";

			text = "Drop";
			x = 0.5825 * safezoneW + safezoneX;
			y = 0.665 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};
		};
		class StoreItem: Life_RscButtonMenu
		{
			idc = 4508;
			onButtonClick = "[] call life_fnc_storeInventory; ctrlEnable[4507,false];ctrlEnable[4508,false];ctrlEnable[4522,false];ctrlEnable[4521,false];[]spawn{uiSleep 0.5; ctrlEnable[4507,true];ctrlEnable[4508,true];if !(life_is_virtual) then {ctrlEnable[4522,true];ctrlEnable[4521,true];};};";

			text = "Store";
			x = 0.515469 * safezoneW + safezoneX;
			y = 0.665 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};
		};
		class ButtonClose: Life_RscButtonMenu
		{
			onButtonClick = "closeDialog 0;";

			idc = 1017;
			text = "Close";
			x = 0.350469 * safezoneW + safezoneX;
			y = 0.7134 * safezoneH + safezoneY;
			w = 0.061875 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class SwapButton: Life_TrunkRscButtonMenu
		{
			idc = 4509;
			onButtonClick = "[] call life_fnc_vehSwapItem;";
			size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.7)";

			text = "Swap";
			x = 0.488656 * safezoneW + safezoneX;
			y = 0.491 * safezoneH + safezoneY;
			w = 0.0237188 * safezoneW;
			h = 0.0308 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.4,0,0,0.7};

			class TextPos {
				left = "0.20 * (((safezoneW / safezoneH) min 1.2) / 40)";
				top = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 20) - (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 0.675)) / 2";
				right = 0.005;
				bottom = 0.0;
			};
		};
	};
};
