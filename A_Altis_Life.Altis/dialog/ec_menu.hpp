class life_event_coordinator_menu {
	idd = 14900;
	name= "life_event_coordinator_menu";
	movingEnable = false;
	enableSimulation = true;
	onLoad = "[] spawn life_fnc_eventCoordinatorMenu;";

	class controlsBackground {
		class MainBackground: Life_RscText
		{
			idc = -1;

			x = 0.0184062 * safezoneW + safezoneX;
			y = 0.0292 * safezoneH + safezoneY;
			w = 0.96525 * safezoneW;
			h = 0.9394 * safezoneH;
			colorBackground[] = {0.12,0.12,0.12,0.8};
		};
		class MainHeader: Life_RscText
		{
			idc = 14901;

			text = " Asylum Event Coordinator Menu"; //--- ToDo: Localize;
			x = 0.0184062 * safezoneW + safezoneX;
			y = 0.0292 * safezoneH + safezoneY;
			w = 0.96525 * safezoneW;
			h = 0.0374 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class PlayersHeaderTab: Life_RscTitle
		{
			idc = 14902;
			style = 2;

			text = "PLAYERS "; //--- ToDo: Localize;
			x = 0.0287187 * safezoneW + safezoneX;
			y = 0.093 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 0.044 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class ActionsTab: Life_RscTitle
		{
			idc = 14903;
			style = 2;

			text = "ACTIONS"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.093 * safezoneH + safezoneY;
			w = 0.128906 * safezoneW;
			h = 0.044 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class ActionSelectedTab: Life_RscTitle
		{
			idc = 14904;
			style = 2;

			text = "SELECTED"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.0629064 * safezoneW;
			h = 0.044 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class ActionSelfTab: Life_RscTitle
		{
			idc = 14905;
			style = 2;

			text = "SELF"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.0629064 * safezoneW;
			h = 0.044 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class vehiclesTab: Life_RscTitle
		{
			idc = 14906;
			style = 2;

			text = "VEHICLES"; //--- ToDo: Localize;
			x = 0.819687 * safezoneW + safezoneX;
			y = 0.093 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 0.044 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class eventStuffTab: Life_RscTitle
		{
			idc = 14907;
			style = 2;

			text = "Event Tools"; //--- ToDo: Localize;
			x = 0.474219 * safezoneW + safezoneX;
			y = 0.093 * safezoneH + safezoneY;
			w = 0.128906 * safezoneW;
			h = 0.044 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class dominationTab: Life_RscTitle
		{
			idc = 14908;
			style = 2;

			text = "Domination"; //--- ToDo: Localize;
			x = 0.649531 * safezoneW + safezoneX;
			y = 0.093 * safezoneH + safezoneY;
			w = 0.128906 * safezoneW;
			h = 0.044 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5686,0.3176,0.0941,0.7};
		};
		class confidentialTab: Life_RscTitle
		{
			idc = 14909;
			style = 2;

			text = "CONFIDENTIAL"; //--- ToDo: Localize;
			x = 0.345312 * safezoneW + safezoneX;
			y = 0.852 * safezoneH + safezoneY;
			w = 0.309375 * safezoneW;
			h = 0.11 * safezoneH;
			colorText[] = {0.5686,0.3176,0.0941,1};
			sizeEx = 5 * GUI_GRID_H * GUI_GRID_H;
		};
	};

	class controls {
		class PlayerList: Life_RscListBox
		{
			idc = 14950;
			onLBSelChanged = "";

			x = 0.0287187 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 0.803 * safezoneH;
			colorBackground[] = {0.12,0.12,0.12,0.5};

			sizeEx = 0.04;
			font = "puristaMedium";
		};
		class Spectate: Life_AdminRscButtonMenu
		{
			idc = 14951;
			onButtonClick = "['specA3'] spawn life_fnc_ecFunctions;";

			text = "Spectate (A3)"; //--- ToDo: Localize;
			x = 0.649531 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.128906 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class Invisible: Life_AdminRscButtonMenu
		{
			idc = 14952;
			onButtonClick = "['invisible'] spawn life_fnc_ecFunctions;";

			text = "Invisible"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.1964 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class eventMode: Life_AdminRscButtonMenu
		{
			idc = 14953;
			onButtonClick = "['eventMode'] spawn life_fnc_ecFunctions;";

			text = "Event Mode"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.2316 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class TPtoME: Life_AdminRscButtonMenu
		{
			idc = 14954;
			onButtonClick = "['tptome'] spawn life_fnc_ecFunctions;";

			text = "TO ME"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.1964 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class TPtoTHEM: Life_AdminRscButtonMenu
		{
			idc = 14955;
			onButtonClick = "['tptothem'] spawn life_fnc_ecFunctions;";

			text = "TO THEM"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.2316 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class ReviveBtn: Life_AdminRscButtonMenu
		{
			idc = 14956;
			onButtonClick = "['revive'] spawn life_fnc_ecFunctions;";

			text = "Revive"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.2668 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1608: Life_AdminRscButtonMenu
		{
			idc = 14957;
			onButtonClick = "['restrain'] spawn life_fnc_ecFunctions;";

			text = "Restrain"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.302 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1609: Life_AdminRscButtonMenu
		{
			idc = 14958;
			onButtonClick = "['unrestrain'] spawn life_fnc_ecFunctions;";

			text = "Un-Restrain"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.3372 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class Teleport: Life_AdminRscButtonMenu
		{
			idc = 14959;
			onButtonClick = "['maptp'] spawn life_fnc_ecFunctions;";

			text = "Teleport"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.2668 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1612: Life_AdminRscButtonMenu
		{
			idc = 14960;
			onButtonClick = "[] spawn life_fnc_adminEventMenu;";

			text = "Event Menu"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.302 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1613: Life_AdminRscButtonMenu
		{
			idc = 14961;
			onButtonClick = "[1] spawn life_fnc_adminCircleClient;";

			text = "Event Circle"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.3372 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1614: Life_AdminRscButtonMenu
		{
			idc = 14962;
			onButtonClick = "[2] spawn life_fnc_adminCircleClient;";

			text = "Event Circle (Off)"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.4220 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.045 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1615: Life_AdminRscButtonMenu
		{
			idc = 14963;

			text = "Placeholder"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.4428 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1617: Life_AdminRscButtonMenu
		{
			idc = 14964;

			text = "Admin Jail"; //--- ToDo: Localize;
			onButtonClick = "['jail'] spawn life_fnc_ecFunctions;";

			x = 0.195781 * safezoneW + safezoneX;
			y = 0.3724 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1618: Life_AdminRscButtonMenu
		{
			idc = 14965;

			text = "Placeholder"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.3372 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1621: Life_AdminRscButtonMenu
		{
			idc = 14966;
			onButtonClick = "['add'] spawn life_fnc_adminSpawnsClient;";

			text = "Event Spawn (Add)"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.4076 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class RscButton_1622: Life_AdminRscButtonMenu
		{
			idc = 14967;
			onButtonClick = "['delete'] spawn life_fnc_adminSpawnsClient;";

			text = "Event Spawn (Del)"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.4428 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class setPosSel: Life_AdminRscButtonMenu
		{
			idc = 14968;
			onButtonClick = "['setposinput', [false]] spawn life_fnc_ecFunctions;";

			text = "SET POS (X,Y,Z)"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.698 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class setPosSelf: Life_AdminRscButtonMenu
		{
			idc = 14969;
			onButtonClick = "['setposinput', [true]] spawn life_fnc_ecFunctions;";

			text = "SET POS (X,Y,Z)"; //--- ToDo: Localize;
			x = 0.26075 * safezoneW + safezoneX;
			y = 0.698 * safezoneH + safezoneY;
			w = 0.0629063 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
		class posEdit: Life_RscEdit
		{
			idc = 14970;

			text = "[0, 0, 0]"; //--- ToDo: Localize;
			x = 0.195781 * safezoneW + safezoneX;
			y = 0.7376 * safezoneH + safezoneY;
			w = 0.128906 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class spawnVeh: Life_AdminRscButtonMenu
		{
			idc = 14971;
			text = "SPAWN VEHICLE";
			onButtonClick = "['spawnvehicle', [true]] spawn life_fnc_ecFunctions;";
			x = 0.819688 * safezoneW + safezoneX;
			y = 0.8828 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 0.033 * safezoneH;
		};

		class deleteVeh: Life_AdminRscButtonMenu
		{
			idc = 14974;
			text = "DELETE ALL EVENT VEHICLES (1KM)";
			onButtonClick = "['spawnvehicle', [false]] spawn life_fnc_ecFunctions;";
			x = 0.819688 * safezoneW + safezoneX;
			y = 0.918 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 0.033 * safezoneH;
		};

		class vehiclesList: Life_RscListBox
		{
			idc = 14972;
			sizeEx = 0.04;
			x = 0.819687 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.149531 * safezoneW;
			h = 0.726 * safezoneH;
			colorBackground[] = {0.12,0.12,0.12,0.5};
		};

		class showVehs: Life_AdminRscButtonMenu
		{
			idc = 14973;
			onButtonClick = "if (isnil ""life_admin_showVeh"") then {life_admin_showVeh = true;} else {life_admin_showVeh = nil;}; [] spawn life_fnc_eventVehMarkers;";

			text = "Show Vehicles"; //--- ToDo: Localize;
			x = 0.474219 * safezoneW + safezoneX;
			y = 0.148 * safezoneH + safezoneY;
			w = 0.128906 * safezoneW;
			h = 0.033 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			sizeEx = (((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1) * GUI_GRID_H * GUI_GRID_H;
		};
	};
};