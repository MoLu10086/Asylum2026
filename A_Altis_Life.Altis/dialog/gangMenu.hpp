class gangMenuPrimary {
	idd = 9620;
	name = "gangMenuPrimary";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class TitleBackground: Life_RscText {
			idc = -1;
			x = 0.344281 * safezoneW + safezoneX;
			y = 0.3196 * safezoneH + safezoneY;
			w = 0.310406 * safezoneW;
			h = 0.0242 * safezoneH;
			colorBackground[] = {0.4, 0, 0, 0.7};
		};

		class MainBackground: Life_RscText {
			idc = -1;
			x = 0.344281 * safezoneW + safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.310406 * safezoneW;
			h = 0.3762 * safezoneH;
			colorBackground[] = {0, 0, 0, 0.7};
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

			idc = 9522;
			text = "Gang Management";
			x = 0.346344 * safezoneW + safezoneX;
			y = 0.3196 * safezoneH + safezoneY;
			w = 0.2475 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
		};

		class GangMemberList: Life_RscListBox {
			idc = 9621;
			x = 0.345312 * safezoneW + safezoneX;
			y = 0.3482 * safezoneH + safezoneY;
			w = 0.211406 * safezoneW;
			h = 0.3707 * safezoneH;
			colorBackground[] = {0,0,0,0.8};
			sizeEx = 0.038;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class GangLeave: Life_RscButtonMenu {
			idc = -1;
			text = "Leave"; //--- ToDo: Localize;
			onButtonClick = "[] spawn life_fnc_gangLeave";			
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

		class GangInvite: Life_RscButtonMenu {
			idc = 9622;
			text = "Invite";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_gangInviteMenu";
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

		class GangKick: Life_RscButtonMenu {
			idc = 9624;
			text = "Kick";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] spawn life_fnc_gangKick";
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

		class GangPromote: Life_RscButtonMenu {
			idc = 9625;
			text = "Promote";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[1] spawn life_fnc_manageRank";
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

		class GangDemote: Life_RscButtonMenu {
			idc = 9630;
			text = "Demote";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[2] spawn life_fnc_manageRank";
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

		class GangWars: Life_RscButtonMenu {
			idc = 9635;
			text = "Wars";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "createDialog 'life_gang_wars_diag'; [] call life_fnc_gan1gWarsMenu;";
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

		class disband: Life_RscButtonMenu {
			idc = 1337;
			text = "Disband";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] spawn life_fnc_gangDisband;";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.5264 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class setTag: Life_RscButtonMenu {
			idc = 9637;
			text = "Set Tag";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[2] spawn life_fnc_setGangTag;";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.5561 * safezoneH + safezoneY;
			w = 0.0953906 * safezoneW;
			h = 0.0264 * safezoneH;
			class Attributes {
				font = "PuristaLight";
				color = "#E5E5E5";
				align = "center";
				shadow = "false";
			};
		};

		class transferOwner: Life_RscButtonMenu {
			idc = 9636;
			text = "Transfer Ownership";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] spawn life_fnc_gangTransferOwner;";
			x = 0.55775 * safezoneW + safezoneX;
			y = 0.5858 * safezoneH + safezoneY;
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

class gangCreationMenu {
	idd = 9520;
	name= "gangCreationMenu";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class TitleBackground: Life_RscText {
			colorBackground[] = {0.4, 0, 0, 0.7};
			idc = -1;
			x = 0.391719 * safezoneW + safezoneX;
			y = 0.379 * safezoneH + safezoneY;
			w = 0.216563 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class MainBackground: Life_RscText {
			colorBackground[] = {0, 0, 0, 0.7};
			idc = -1;
			x = 0.391719 * safezoneW + safezoneX;
			y = 0.401 * safezoneH + safezoneY;
			w = 0.216563 * safezoneW;
			h = 0.132 * safezoneH;
		};
	};

	class controls {
		class InfoMsg: Life_RscStructuredText {
			idc = -1;
			sizeEx = 0.020;
			text = "<t align='center'><t size='.9px'>Creating a gang will cost $25,000.</t>";
			x = 0.396875 * safezoneW + safezoneX;
			y = 0.412 * safezoneH + safezoneY;
			w = 0.20625 * safezoneW;
			h = 0.0495 * safezoneH;
		};

		class Title: Life_RscTitle {
			colorBackground[] = {0, 0, 0, 0};
			idc = -1;
			text = "Gang Creation";
			x = 0.391719 * safezoneW + safezoneX;
			y = 0.379 * safezoneH + safezoneY;
			w = 0.216563 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class CloseLoadMenu: Life_RscButtonMenu {
			idc = -1;
			text = "Close";
			onButtonClick = "closeDialog 0;";
			x = 0.391719 * safezoneW + safezoneX;
			y = 0.5352 * safezoneH + safezoneY;
			w = 0.0644531 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class GangCreateField: Life_RscButtonMenu {
			idc = -1;
			text = "Create";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "closeDialog 0; [] call life_fnc_createGang;";
			x = 0.463906 * safezoneW + safezoneX;
			y = 0.5 * safezoneH + safezoneY;
			w = 0.0721875 * safezoneW;
			h = 0.022 * safezoneH;
		};

		class CreateGangText: Life_RscEdit {
			idc = 9522;
			text = "Your Gang Name";
			x = 0.432969 * safezoneW + safezoneX;
			y = 0.467 * safezoneH + safezoneY;
			w = 0.134062 * safezoneW;
			h = 0.022 * safezoneH;
		};
	};
};


class gangMenuInv {
	idd = 9550;
	name= "gangMenuInv";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class TitleBackground: Life_RscText {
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
			text = "<t align='center'><t size='.8px'>Select the player you wish to invite.</t></t>";
			x = 0.1;
			y = 0.25;
			w = 0.5; h = 0.05;
		};

		class Title: Life_RscTitle {
			colorBackground[] = {0, 0, 0, 0};
			idc = -1;
			text = "Gang Management";
			x = 0.1;
			y = 0.2;
			w = 0.5;
			h = (1 / 25);
		};

		class GangInviteField: Life_RscButtonMenu {
			idc = -1;
			text = "Invite";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_invite2Gang;";
			x = 0.27;
			y = 0.40;
			w = (6.25 / 40);
			h = (1 / 25);
		};

		class PlayerList: Life_RscCombo {
			idc = 9555;
			x = 0.04 + (6.25 / 40) + (1 / 250 / (safezoneW / safezoneH));
			y = 0.30;
			w = 0.3;
			h = (1 / 25);
		};
	};
};

class life_gang_wars_diag {
	idd = 9580;
	name= "life_gang_wars_diag";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class TitleBackgroundWars: Life_RscText {
			idc = -1;
			x = 0.344281 * safezoneW + safezoneX;
			y = 0.3196 * safezoneH + safezoneY;
			w = 0.310406 * safezoneW;
			h = 0.0242 * safezoneH;
			colorBackground[] = {0.4, 0, 0, 0.7};
		};

		class MainBackground: Life_RscText {
			idc = -1;
			x = 0.344281 * safezoneW + safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.310406 * safezoneW;
			h = 0.3762 * safezoneH;
			colorBackground[] = {0, 0, 0, 0.7};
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
		class Title : Life_RscTitle {
			colorBackground[] = {0, 0, 0, 0};
			idc = 9585;
			text = "Gang War Management";
			x = 0.346344 * safezoneW + safezoneX;
			y = 0.3196 * safezoneH + safezoneY;
			w = 0.2475 * safezoneW;
			h = 0.022 * safezoneH;
			colorText[] = {0.95,0.95,0.95,1};
		};

		class GangMemberList : Life_RscListBox
		{
			idc = 9581;
			text = "";
			sizeEx = 0.035;
			onLBSelChanged = "_this call life_fnc_gangWarsMenuLBChange";

			x = 0.345312 * safezoneW + safezoneX;
			y = 0.3482 * safezoneH + safezoneY;
			w = 0.211406 * safezoneW;
			h = 0.3707 * safezoneH;
			colorBackground[] = {0,0,0,0.8};
		};

		class GangChallenge : Life_RscButtonMenu {
			idc = 9582;
			text = "Challenge";
			onButtonClick = "[] call life_fnc_challengeWar";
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

		class GangAccept : Life_RscButtonMenu
		{
			idc = 9583;
			text = "Accept";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_acceptWar";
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

		class GangCancel : Life_RscButtonMenu
		{
			idc = 9584;
			text = "Surrender";
			colorBackground[] = {0.5, 0, 0, 0.5};
			onButtonClick = "[] call life_fnc_surrenderWar";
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

	};
};
