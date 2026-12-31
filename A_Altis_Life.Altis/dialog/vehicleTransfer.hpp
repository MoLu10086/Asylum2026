class ASY_vehicleTransfer {
	idd = 100185;
	name = "ASY_vehicleTransfer";
	movingEnable = false;
	enableSimulation = true;
	location = "fadeOnly";

	class controlsBackground {
		class TitleBackground: Life_RscText {
			idc = -1;
			x = 0.3;
			y = 0.2;
			w = 0.4;
			h = 0.04;
			colorBackground[] = {0.4,0,0,0.7};
		};

		class MainBackground: Life_RscText {
			idc = -1;
			x = 0.3;
			y = 0.244;
			w = 0.4;
			h = 0.42;
			colorBackground[] = {0,0,0,0.7};
		};

		class Title: Life_RscTitle {
			idc = -1;
			text = "Transfer Vehicle Ownership";
			x = 0.3;
			y = 0.2;
			w = 0.4;
			h = 0.04;
			colorText[] = {0.95,0.95,0.95,1};
		};
	};

	class controls {
		class VehicleInfo: Life_RscStructuredText {
			idc = 100186;
			x = 0.31;
			y = 0.255;
			w = 0.38;
			h = 0.05;
			colorBackground[] = {0.1,0.1,0.1,0.2};
		};

		class PlayerListHeader: Life_RscText {
			idc = -1;
			text = "Select a Player";
			x = 0.31;
			y = 0.31;
			w = 0.38;
			h = 0.03;
			colorBackground[] = {0.4,0,0,0.5};
		};

		class PlayerList: Life_RscListBox {
			idc = 100187;
			x = 0.31;
			y = 0.345;
			w = 0.38;
			h = 0.27;
			colorBackground[] = {0,0,0,0.2};
			colorSelectBackground[] = {0.95,0.95,0.95,0.4};
			colorSelectBackground2[] = {0.95,0.95,0.95,0.4};
			rowHeight = 0.045;
			period = 0;
			sizeEx = 0.030;
		};

		class ConfirmButton: Life_RscButtonMenu {
			idc = 100188;
			text = "Confirm Transfer";
			x = 0.31;
			y = 0.625;
			w = 0.183;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};

		class CancelButton: Life_RscButtonMenu {
			onButtonClick = "closeDialog 0;";
			idc = -1;
			text = "Cancel";
			x = 0.507;
			y = 0.625;
			w = 0.183;
			h = 0.04;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
	};
};
