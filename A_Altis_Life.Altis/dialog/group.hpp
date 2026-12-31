class groupMenuMain {
	idd = 2620;
	name= "groupMenuMain";
	movingEnable = false;
	enableSimulation = true;
	onLoad = "[] spawn life_fnc_groupManagement;";

	class controlsBackground {
		class Life_RscTitleBackground: Life_RscText {
			idc = -1;
			x = 0.344281 * safezoneW + safezoneX;
			y = 0.3196 * safezoneH + safezoneY;
			w = 0.310406 * safezoneW;
			h = 0.0242 * safezoneH;
			colorBackground[] = {0.4, 0, 0, 0.7};
		};

		class MainBackground: Life_RscText {
			colorBackground[] = {0, 0, 0, 0.7};
			idc = -1;
			x = 0.344281 * safezoneW + safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.310406 * safezoneW;
			h = 0.3762 * safezoneH;
		};

		class CloseButtonKey: LifeRscExitButton
		{
			idc = -1;
			onButtonClick = "closeDialog 0;";
			x = 0.643034 * safezoneW + safezoneX;
			y = 0.3196 * safezoneH + safezoneY;
			w = 0.0108281 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
	};

	class controls {
		class Title: Life_RscTitle {
			idc = 2628;
			text = "Group Management";
			x = 0.346344 * safezoneW + safezoneX;
			y = 0.3196 * safezoneH + safezoneY;
			w = 0.2475 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
		};

		class GroupMemberList: Life_RscListBox {
			idc = 2621;
			x = 0.345312 * safezoneW + safezoneX;
			y = 0.3482 * safezoneH + safezoneY;
			w = 0.211406 * safezoneW;
			h = 0.3707 * safezoneH;
			colorBackground[] = {0,0,0,0.8};
			sizeEx = 0.038;
		};

		class GroupLeave: Life_RscButtonMenu {
			idc = -1;
			text = "Leave";
			onButtonClick = "[] call life_fnc_leaveGroup";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.3482 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.5,0,0,0.5};
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class GroupPass: Life_RscButtonMenu {
			idc = 2623;
			text = "Set Pass";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "['groupMenuSetPassword'] call life_fnc_createDialog;";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.3779 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class GroupKick: Life_RscButtonMenu {
			idc = 2624;
			text = "Kick";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_kickGroup";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.4076 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class GroupLeader: Life_RscButtonMenu {
			idc = 2625;
			text = "Set Leader";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_setGroupLeader";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.4373 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class GroupUnlock: Life_RscButtonMenu {
			idc = 2626;
			text = "Unlock";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_unlockGroup";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.467 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class GroupLock: Life_RscButtonMenu {
			idc = 2627;
			text = "Lock";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_lockGroup";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.4967 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

	};
};

class groupMenuBrowse {
	idd = 2520;
	name= "groupMenuBrowse";
	movingEnable = false;
	enableSimulation = true;
	onLoad = "[] spawn life_fnc_groupBrowser";

	class controlsBackground {
		class Life_RscTitleBackground: Life_RscText {
			colorBackground[] = {0.4, 0, 0, 0.7};
			idc = -1;
			x = 0.1;
			y = 0.2;
			w = 0.6;
			h = (1 / 25);
		};

		class MainBackground: Life_RscText {
			colorBackground[] = {0, 0, 0, 0.7};
			idc = -1;
			x = 0.1;
			y = 0.2 + (11 / 250);
			w = 0.6;
			h = 0.6 - (22 / 250);
		};
	};

	class controls {
		class Title: Life_RscTitle {
			colorBackground[] = {0, 0, 0, 0};
			idc = -1;
			text = "Group Management - Current Groups";
			x = 0.1;
			y = 0.2;
			w = 0.6;
			h = (1 / 25);
		};

		class GroupList: Life_RscListBox {
			idc = 2521;
			text = "";
			sizeEx = 0.035;
			x = 0.12;
			y = 0.26;
			w = 0.56;
			h = 0.370;
		};

		class GroupJoin: Life_RscButtonMenu {
			idc = 2522;
			text = "Join";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_joinGroup";
			x = 0.22;
			y = 0.65;
			w = (6.25 / 40);
			h = (1 / 25);
		};

		class makeGroup: Life_RscButtonMenu {
			idc = 2523;
			text = "Create";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "['groupMenuCreate'] call life_fnc_createDialog;";
			x = 0.42;
			y = 0.65;
			w = (6.25 / 40);
			h = (1 / 25);
		};

		class CloseLoadMenu: Life_RscButtonMenu {
			idc = -1;
			text = "Close";
			onButtonClick = "closeDialog 0; [] call life_fnc_p_updateMenu;";
			x = -0.06 + (6.25 / 40) + (1 / 250 / (safezoneW / safezoneH));
			y = 0.8 - (1 / 25);
			w = (6.25 / 40);
			h = (1 / 25);
		};
	};
};

class groupMenuCreate {
	idd = 2530;
	name= "groupMenuCreate";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class Life_RscTitleBackground: Life_RscText {
			colorBackground[] = {0.4, 0, 0, 0.7};
			idc = -1;
			x = 0.1;
			y = 0.2;
			w = 0.5;
			h = (1 / 25);
		};

		class MainBackground: Life_RscText {
			colorBackground[] = {0, 0, 0, 0.7};
			idc = -1;
			x = 0.1;
			y = 0.2 + (11 / 250);
			w = 0.5;
			h = 0.3 - (22 / 250);
		};
	};

	class controls {
		class InfoMsg: Life_RscStructuredText {
			idc = -1;
			sizeEx = 0.020;
			text = "<t align='center'>Creating a group is free!</t>";
			x = 0.1;
			y = 0.25;
			w = 0.5;
			h = (1 / 24);
		};

		class Title: Life_RscTitle {
			colorBackground[] = {0, 0, 0, 0};
			idc = -1;
			text = "Group Management";
			x = 0.1;
			y = 0.2;
			w = 0.5;
			h = (1 / 25);
		};

		class GroupCreateField: Life_RscButtonMenu {
			idc = -1;
			text = "Create";
			colorBackground[] = {0.5, 0, 0, 1};
			onButtonClick = "[] call life_fnc_createGroup";
			x = 0.27;
			y = 0.5 - (1 / 25);
			w = (6.25 / 40);
			h = (1 / 25);
		};

		class CreateGroupText: Life_RscEdit {
			idc = 2531;
			text = "Your Group Name";
			x = 0.04 + (6.25 / 40) + (1 / 250 / (safezoneW / safezoneH));
			y = 0.30;
			w = (13 / 40);
			h = (1 / 25);
		};

		class GroupPassText: Life_RscEdit {
			idc = 2532;
			text = "Your Group Password";
			x = 0.04 + (6.25 / 40) + (1 / 250 / (safezoneW / safezoneH));
			y = 0.35;
			w = (13 / 40);
			h = (1 / 25);
		};

		class CloseLoadMenu: Life_RscButtonMenu {
			idc = -1;
			text = "Close";
			onButtonClick = "closeDialog 0;[] call life_fnc_p_updateMenu;";
			x = -0.06 + (6.25 / 40) + (1 / 250 / (safezoneW / safezoneH));
			y = 0.5 - (1 / 25);
			w = (6.25 / 40);
			h = (1 / 25);
		};
	};
};

class groupMenuPassword {
	idd = 2540;
	name = "groupMenuPassword";
	movingEnabled = false;
	enableSimulation = true;

	class controlsBackground {
		class Life_RscTitleBackground: Life_RscText {
			colorBackground[] = {0.4, 0, 0, 0.7};
			idc = -1;
			x = 0.412344 * safezoneW + safezoneX;
			y = 0.365916 * safezoneH + safezoneY;
			w = 0.185625 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class MainBackground: Life_RscText {
			colorBackground[] = {0, 0, 0, 0.7};
			idc = -1;
			x = 0.412344 * safezoneW + safezoneX;
			y = 0.39 * safezoneH + safezoneY;
			w = 0.185625 * safezoneW;
			h = 0.088 * safezoneH;
		};
	};

	class controls {
		class Title: Life_RscTitle {
			colorBackground[] = {0, 0, 0, 0};
			idc = -1;
			text = "Group Password Required";
			x = 0.412344 * safezoneW + safezoneX;
			y = 0.365916 * safezoneH + safezoneY;
			w = 0.185625 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class GroupPasswordMessage: Life_RscStructuredText {
			idc = 2542;
			text = "<t align='center'>Enter the password</t>";
			x = 0.4175 * safezoneW + safezoneX;
			y = 0.401 * safezoneH + safezoneY;
			w = 0.170156 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class inputBox: Life_RscEdit {
			idc = 2543;
			text = "";
			sizeEx = 0.030;
			x = 0.422656 * safezoneW + safezoneX;
			y = 0.434 * safezoneH + safezoneY;
			w = 0.165 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class submitButton: Life_RscButtonMenu {
			idc = 2544;
			text = "OK";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_joinGroup;";
			x = 0.540469 * safezoneW + safezoneX;
			y = 0.481472 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class cancelButton: Life_RscButtonMenu {
			idc = -1;
			text = "Cancel";
			colorBackground[] = { 0.5, 0, 0, 0.5 };
			onButtonClick = "[] spawn life_fnc_groupMenu;";
			x = 0.482187 * safezoneW + safezoneX;
			y = 0.481472 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
		};
	};
};

class groupMenuSetPassword {
	idd = 2550;
	name = "groupMenuSetPassword";
	movingEnabled = false;
	enableSimulation = true;

	class controlsBackground {
		class Life_RscTitleBackground: Life_RscText {
			colorBackground[] = {0.4, 0, 0, 0.7};
			idc = -1;
			x = 0.412344 * safezoneW + safezoneX;
			y = 0.365916 * safezoneH + safezoneY;
			w = 0.185625 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class MainBackground: Life_RscText {
			colorBackground[] = {0, 0, 0, 0.7};
			idc = -1;
			x = 0.412344 * safezoneW + safezoneX;
			y = 0.39 * safezoneH + safezoneY;
			w = 0.185625 * safezoneW;
			h = 0.088 * safezoneH;
		};
	};

	class controls {
		class Title: Life_RscTitle {
			colorBackground[] = {0, 0, 0, 0};
			idc = -1;
			text = "";
			x = 0.412344 * safezoneW + safezoneX;
			y = 0.365916 * safezoneH + safezoneY;
			w = 0.185625 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class GroupPasswordMessage: Life_RscStructuredText {
			idc = -1;
			text = "<t align='center'>Enter the new password</t>";
			x = 0.4175 * safezoneW + safezoneX;
			y = 0.401 * safezoneH + safezoneY;
			w = 0.170156 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class inputBox: Life_RscEdit {
			idc = 2551;
			text = "Enter Password";
			sizeEx = 0.030;
			x = 0.422656 * safezoneW + safezoneX;
			y = 0.434 * safezoneH + safezoneY;
			w = 0.165 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class submitButton: Life_RscButtonMenu {
			idc = -1;
			text = "OK";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_setGroupPass;";
			x = 0.540469 * safezoneW + safezoneX;
			y = 0.481472 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class cancelButton: Life_RscButtonMenu {
			idc = -1;
			text = "Cancel";
			colorBackground[] = { 0.5, 0, 0, 0.5 };
			onButtonClick = "[] spawn life_fnc_groupMenu;";
			x = 0.482187 * safezoneW + safezoneX;
			y = 0.481472 * safezoneH + safezoneY;
			w = 0.0567187 * safezoneW;
			h = 0.022 * safezoneH;
		};
	};
};
