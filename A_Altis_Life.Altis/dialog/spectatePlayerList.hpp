class spectatePlayerList {
	idd = 345100;
	name = "spectatePlayerList";
	movingEnable = 0;
	enableSimulation = 1;

	class controls {
		class Title: Life_RscTitle {
			idc = 159100;
			text = "Players (click to spectate)";
			x = 0.005 * safezoneW + safezoneX;
			y = 0.42 * safezoneH + safezoneY;
			w = 0.145625 * safezoneW;
			h = 0.025 * safezoneH;
			colorBackground[] = {0.4, 0, 0, 0.7};
		};

		class HideButton: Life_AdminRscButtonMenu {
			idc = 159101;
			text = "Hide";
			onButtonClick = "[2] call life_fnc_spectatePlayerList;";
			x = 0.005 * safezoneW + safezoneX;
			y = 0.446 * safezoneH + safezoneY;
			w = (0.145625 * safezoneW - 2 * (0.001 * safezoneW)) / 3;
			h = 0.03 * safezoneH;
		};

		class AZButton: Life_AdminRscButtonMenu {
			idc = 159102;
			text = "A-Z";
			onButtonClick = "[3] call life_fnc_spectatePlayerList;";
			x = 0.005 * safezoneW + safezoneX + (0.145625 * safezoneW - 2 * (0.001 * safezoneW)) / 3 + 0.001 * safezoneW;
			y = 0.446 * safezoneH + safezoneY;
			w = (0.145625 * safezoneW - 2 * (0.001 * safezoneW)) / 3;
			h = 0.03 * safezoneH;
		};

		class GroupButton: Life_AdminRscButtonMenu {
			idc = 159103;
			text = "Group";
			onButtonClick = "[4] call life_fnc_spectatePlayerList;";
			x = 0.005 * safezoneW + safezoneX + 2 * ((0.145625 * safezoneW - 2 * (0.001 * safezoneW)) / 3 + 0.001 * safezoneW);
			y = 0.446 * safezoneH + safezoneY;
			w = (0.145625 * safezoneW - 2 * (0.001 * safezoneW)) / 3;
			h = 0.03 * safezoneH;
		};

		class PlayerListBox: Life_RscListBox {
			idc = 159104;
			x = 0.005 * safezoneW + safezoneX;
			y = 0.446 * safezoneH + safezoneY + 0.03 * safezoneH + 0.004 * safezoneH;
			w = 0.145625 * safezoneW;
			h = 0.32 * safezoneH;
			colorBackground[] = {0, 0, 0, 0.5};
			onLBSelChanged = "_this call life_fnc_spectateSwitchTarget;";
		};
	};
};
