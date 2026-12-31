class gangGarage {
	idd = 10300;
	name = "gangGarage";
	movingEnable = false;
	enableSimulation = true;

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

		class Title: Life_RscText {
			idc = 10306;
			text = "Gang Vehicle Garage";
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
			onLBSelChanged = "_this call life_fnc_gangGarageLBChange;";
			//onLBDblClick = "_this spawn life_fnc_gangGaragePull;";
			idc = 10301;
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
			idc = 10302;
			x = 0.4125;
			y = 0.3;
			w = 0.480628;
			h = 0.0752728;
			colorBackground[] = {0.1,0.1,0.1,0.2};
		};

		class VehicleDetails: Life_RscStructuredText {
			idc = 10303;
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

		class GetButton: Life_RscButtonMenu {
			idc = 10304;
			text = "Get Vehicle";
			x = 0.259;
			y = 0.86;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class RepairButton: Life_RscButtonMenu {
			onButtonClick = "";
			idc = 10305;
			text = "Repair";
			x = 0.42;
			y = 0.86;
			w = 0.156457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class DestroyButton: Life_RscButtonMenu {
			onButtonClick = "";
			idc = 10307;
			text = "Destroy";
			x = 0.581;
			y = 0.86;
			w = 0.158457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class ModButton: Life_RscButtonMenu {
			onButtonClick = "";
			idc = 10308;
			text = "Mod Vehicle";
			x = 0.742;
			y = 0.86;
			w = 0.158457;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
	};
};
