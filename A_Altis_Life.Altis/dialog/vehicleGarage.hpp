#define GUI_GRID_X (0)
#define GUI_GRID_Y (0)
#define GUI_GRID_W (0.025)
#define GUI_GRID_H (0.04)
#define GUI_GRID_WAbs (1)
#define GUI_GRID_HAbs (1)

class ASY_vehicleGarage {
	idd = 100150;
	name = "ASY_vehicleGarage";
	movingEnable = false;
	enableSimulation = true;
	location = "fadeOnly";

	class controlsBackground {
		class TitleBackground: Life_RscText {
			idc = -1;
			x = 0.0995;
			y = 0.2;
			w = 0.801058;
			h = 0.04;
			colorBackground[] = {0.4,0,0,0.7};
		};

		class MainBackground: Life_RscText {
			idc = -1;
			x = 0.0995;
			y = 0.244;
			w = 0.801058;
			h = 0.612;
			colorBackground[] = {0,0,0,0.7};
		};

		class Title: Life_RscTitle {
			idc = -1;
			text = "Personal Vehicle Garage";
			x = 0.0995;
			y = 0.2;
			w = 0.801058;
			h = 0.04;
			colorText[] = {0.95,0.95,0.95,1};
		};

		class VehicleTitleHeader: Life_RscText {
			idc = -1;
			text = "Currently Available";
			x = 0.107;
			y = 0.252;
			w = 0.300397;
			h = 0.04;
			colorBackground[] = {0.4,0,0,0.7};
		};

		class VehicleInfoHeader: Life_RscText {
			idc = -1;
			text = "Vehicle Information";
			x = 0.4125;
			y = 0.252;
			w = 0.480635;
			h = 0.04;
			colorBackground[] = {0.4,0,0,0.7};
		};
	};

	class controls {
		class VehicleList: Life_RscListBox {
			onLBSelChanged = "_this call life_fnc_vehicleGarageLBChange;";
			onLBDblClick = "_this spawn life_fnc_vehicleGaragePull;";
			idc = 100151;
			colorSelectBackground[] = {0.95,0.95,0.95,0.4};
			colorSelectBackground2[] = {0.95,0.95,0.95,0.4};
			rowHeight = 0.05;
			period = 0;
			sizeEx = 0.032;

			x = 0.107;
			y = 0.298;
			w = 0.300898;
			h = 0.55;
			colorBackground[] = {0,0,0,0.2};
		};

		class VehicleTitle: Life_RscStructuredText {
			idc = 100152;
			x = 0.4125;
			y = 0.3;
			w = 0.480628;
			h = 0.0752728;
			colorBackground[] = {0.1,0.1,0.1,0.2};
		};

		class VehicleDetails: Life_RscStructuredText {
			idc = 100153;
			x = 0.4125;
			y = 0.38;
			w = 0.481203;
			h = 0.468;
			colorBackground[] = {0.1,0.1,0.1,0.2};
		};

		class CloseButton: Life_RscButtonMenu {
			onButtonClick = "closeDialog 0;";
			idc = 1008;
			text = "Close";
			x = 0.09875;
			y = 0.86;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class SellButton: Life_RscButtonMenu {
			onButtonClick = "[] spawn life_fnc_vehicleGarageSell";
			idc = 100154;
			text = "Sell Vehicle";
			x = 0.259;
			y = 0.86;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class GetButton: Life_RscButtonMenu {
			onButtonClick = "";
			idc = 100155;
			text = "Get Vehicle";
			x = 0.42;
			y = 0.86;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class ExchangeButton: Life_RscButtonMenu {
			idc = 100156;
			text = "Mod Vehicle";
			x = 0.581;
			y = 0.86;
			w = 0.158457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class RepairRefuelButton: Life_RscButtonMenu {
			idc = 100169;

			text = "Repair";
			x = 0.742;
			y = 0.86;
			w = 0.158457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class GangGarage: Life_RscButtonMenu {
			idc = 100170;
			onLoad = "(_this select 0) ctrlShow false";

			text = "To Gang";
			x = 0.742;
			y = 0.905;
			w = 0.158457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class TransferButton: Life_RscButtonMenu {
			idc = 100178;
			onLoad = "(_this select 0) ctrlShow false";
			text = "Transfer Owner";
			x = 0.09875;
			y = 0.905;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class InsureButton: Life_RscButtonMenu {
			idc = 100179;
			text = "Insure";
			x = 0.259;
			y = 0.905;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
	};
};


class ASY_garageMods {
	idd = 100210;
	name = "ASY_garageMods";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class TitleBackground: Life_RscText
		{
			idc = -1;
			x = 0.98 * GUI_GRID_W + GUI_GRID_X;
			y = 5 * GUI_GRID_H + GUI_GRID_Y;
			w = 38.0423 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0.4,0,0,0.7};
		};

		class MainBackground: Life_RscText {
			idc = -1;
			x = 1 * GUI_GRID_W + GUI_GRID_X;
			y = 6.1 * GUI_GRID_H + GUI_GRID_Y;
			w = 38 * GUI_GRID_W;
			h = 18 * GUI_GRID_H;
			colorBackground[] = {0,0,0,0.7};
		};

		class Title: Life_RscTitle {
			idc = -1;
			text = "Vehicle Modifications";
			x = 0.98 * GUI_GRID_W + GUI_GRID_X;
			y = 5 * GUI_GRID_H + GUI_GRID_Y;
			w = 38.0423 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorText[] = {0.95,0.95,0.95,1};
		};

		class VehicleInfoHeader: Life_RscText {
			idc = -1;
			text = "Current Modifications";
			x = 1.28 * GUI_GRID_W + GUI_GRID_X;
			y = 6.3 * GUI_GRID_H + GUI_GRID_Y;
			w = 12.0159 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0.4,0,0,0.7};
		};

		class AvailableMods: Life_RscText {
			idc = -1;
			text = "Available Modifications";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 6.3 * GUI_GRID_H + GUI_GRID_Y;
			w = 24 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0.4,0,0,0.7};
		};
	};

	class controls {
		class CurrentModsList: Life_RscStructuredText {
			idc = 100151;
			x = 1.3 * GUI_GRID_W + GUI_GRID_X;
			y = 7.4 * GUI_GRID_H + GUI_GRID_Y;
			w = 12 * GUI_GRID_W;
			h = 14.5 * GUI_GRID_H;
			colorBackground[] = {0,0,0,0.2};
		};

		class LicText: Life_RscText {
			idc = 100158;
			text = "License Plate:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 7.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class LicField: Life_RscEdit {
			idc = 100157;
			text = "";
			sizeEx = 0.030;
			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 7.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class skinChange: Life_RscText {
			idc = -1;
			text = "Paint Job:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 9 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class skinCombo: Life_RscCombo {
			idc = 100153;
			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 9 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class hornText: Life_RscText {
			idc = -1;
			text = "Custom Horn:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 10.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class hornCombo: Life_RscCombo {
			idc = 100154;
			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 10.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class HandlingText: Life_RscText {
			idc = -1;
			text = "Vehicle Handling:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 12 * GUI_GRID_H + GUI_GRID_Y;
			w = 8 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class HandlingCombo: Life_RscCombo {
			idc = 100155;
			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 12 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class NitrousText: Life_RscText {
			idc = -1;

			text = "Nitrous:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 13.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class NitrousCombo: Life_RscCombo {
			idc = 100170;

			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 13.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class trunkUpgrade: Life_RscText {
			idc = -1;
			text = "Virtual Storage:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 15 * GUI_GRID_H + GUI_GRID_Y;
			w = 8 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class trunkCombo: Life_RscCombo {
			idc = 100152;
			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 15 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class pStorageText: Life_RscText {
			idc = -1;

			text = "Processor:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 16.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 8 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class pStorageCombo: Life_RscCombo {
			idc = 100171;

			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 16.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class HardenedLocksText: Life_RscText {
			idc = -1;
			text = "Hardened Locks:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 18 * GUI_GRID_H + GUI_GRID_Y;
			w = 8 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};
		class HardenedLocksCombo: Life_RscCombo {
			idc = 100172;
			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 18 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class TrackerText: Life_RscText {
			idc = -1;
			text = "Tracker:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 21 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class TrackerCombo: Life_RscCombo
		{
			idc = 100173;

			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 21 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class AlarmText: Life_RscText {
			idc = -1;
			text = "Alarm:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 19.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class AlarmCombo: Life_RscCombo
		{
			idc = 100174;

			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 19.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};

		class DoorsText: Life_RscText
		{
			idc = 100176;

			text = "Doors:";
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 22.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};
		class DoorsCombo: Life_RscCombo
		{
			idc = 100175;

			x = 21.5 * GUI_GRID_W + GUI_GRID_X;
			y = 22.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 16 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorBackground[] = {0,0,0,1};
		};


		class upgradeText: Life_RscText {
			idc = -1;
			text = "Upgrade Cost:";
			x = 1.2 * GUI_GRID_W + GUI_GRID_X;
			y = 22.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 7 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
		};

		class costText: Life_RscText {
			idc = 100162;
			text = "";
			x = 7.8 * GUI_GRID_W + GUI_GRID_X;
			y = 22.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 5.5 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorText[] = {0,0.8,0,1};
		};

		class CloseButton: Life_RscButtonMenu {
			onButtonClick = "closeDialog 0; life_modShopMods = nil; life_modShopChanges = nil; life_modShopCosts = nil; life_modShopIsGang = nil; life_modShopGangID = nil;";
			idc = -1;
			text = "Close";
			x = 1 * GUI_GRID_W + GUI_GRID_X;
			y = 24.2 * GUI_GRID_H + GUI_GRID_Y;
			w = 6.25828 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class SaveButton: Life_RscButtonMenu {
			idc = 100160;
			text = "Purchase Mods";
			x = 7.4 * GUI_GRID_W + GUI_GRID_X;
			y = 24.2 * GUI_GRID_H + GUI_GRID_Y;
			w = 8.25828 * GUI_GRID_W;
			h = 1 * GUI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};


		/*
		class BackButton: Life_RscButtonMenu {
			onButtonClick = "life_modShopMods = nil; life_modShopChanges = nil; life_modShopCosts = nil; ['ASY_vehicleGarage'] call life_fnc_createDialog; [life_garageData] spawn life_fnc_vehicleGarageMenu;";
			idc = 100161;
			text = "Back To Garage";
			x = 0.42 + 0.05;
			y = 0.86;
			w = 0.2;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};*/
	};
};
