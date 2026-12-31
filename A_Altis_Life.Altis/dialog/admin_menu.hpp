class Life_AdminRscButtonMenu: Life_RscShortcutButton {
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
	colorBackgroundFocused[] = {0.3,0.3,0.3,0.8};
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
		left = "0.25 * (((safezoneW / safezoneH) min 1.2) / 40)";
		top = 0.005;
		right = 0.005;
		bottom = 0.005;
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

class life_admin_menu {
	idd = 12900;
	name= "life_admin_menu";
	movingEnable = false;
	enableSimulation = true;
	onLoad = "[] spawn life_fnc_adminMenu;";

	class controlsBackground {
		class MainBackground: Life_RscText {
			colorBackground[] = {0.12,0.12,0.12,0.8};
			idc = -1;
			x = 0.0184063 * safezoneW + safezoneX;
			y = 0.0292 * safezoneH + safezoneY;
			w = 0.96525 * safezoneW;
			h = 0.9394 * safezoneH;
		};
		class TextHeader: Life_RscText {
			idc = 12946;
			text = " Asylum Staff Menu";
			x = 0.0184062 * safezoneW + safezoneX;
			y = 0.0293 * safezoneH + safezoneY;
			w = 0.96525 * safezoneW;
			h = 0.0374 * safezoneH;
			sizeEx = 0.055;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.4,0,0,0.7};
		};

		class TabBackground: Life_RscText {
			idc = -1;
			colorBackground[] = {0.12,0.12,0.12,0.6};
			x = 0.0184062 * safezoneW + safezoneX;
			y = 0.0707 * safezoneH + safezoneY;
			w = 0.96525 * safezoneW;
			h = 0.045 * safezoneH;
		};
	};

	class controls {
		// ===== TAB BUTTONS =====
		class TabActions: Life_AdminRscButtonMenu {
			idc = 13001;
			text = "ACTIONS";
			onButtonClick = "[13001] call life_fnc_adminMenuTabSwitch;";
			x = 0.0287186 * safezoneW + safezoneX;
			y = 0.0715 * safezoneH + safezoneY;
			w = 0.19 * safezoneW;
			h = 0.033 * safezoneH;
			style = 2;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.5,0,0,0.7};
		};
class TabEventTools: Life_AdminRscButtonMenu {
			idc = 13003;
			text = "EVENT TOOLS";
			onButtonClick = "[13003] call life_fnc_adminMenuTabSwitch;";
			x = 0.23 * safezoneW + safezoneX;
			y = 0.0715 * safezoneH + safezoneY;
			w = 0.19 * safezoneW;
			h = 0.033 * safezoneH;
			style = 2;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.15,0.15,0.15,0.7};
		};
class TabWeaponsGear: Life_AdminRscButtonMenu {
			idc = 13004;
			text = "WEAPONS AND GEAR";
			onButtonClick = "[13004] call life_fnc_adminMenuTabSwitch;";
			x = 0.43 * safezoneW + safezoneX;
			y = 0.0715 * safezoneH + safezoneY;
			w = 0.19 * safezoneW;
			h = 0.033 * safezoneH;
			style = 2;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.15,0.15,0.15,0.7};
		};
		class TabVehicles: Life_AdminRscButtonMenu {
			idc = 13005;
			text = "VEHICLES";
			onButtonClick = "[13005] call life_fnc_adminMenuTabSwitch;";
			x = 0.63 * safezoneW + safezoneX;
			y = 0.0715 * safezoneH + safezoneY;
			w = 0.1511 * safezoneW;
			h = 0.033 * safezoneH;
			style = 2;
			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.15,0.15,0.15,0.7};
		};

		// ===== PLAYER LIST (Always visible) =====
		class PlayerList: Life_RscListBox {
			idc = 12901;
			x = 0.0287186 * safezoneW + safezoneX;
			y = 0.115 * safezoneH + safezoneY;
			w = 0.1495 * safezoneW;
			h = 0.82 * safezoneH;
			colorBackground[] = {0.12,0.12,0.12,0.5};
			onLBSelChanged = "[_this] spawn life_fnc_adminQuery";
			sizeEx = 0.04;
			font = "puristaMedium";
		};

		// ===== ACTIONS TAB CONTENT =====
		class ActionsPanel: Life_RscControlsGroup {
			idc = 13100;
			x = 0.195 * safezoneW + safezoneX;
			y = 0.115 * safezoneH + safezoneY;
			w = 0.79 * safezoneW;
			h = 0.82 * safezoneH;
			class VScrollbar {
				color[] = {1,1,1,0.6};
				width = 0.021;
				autoScrollSpeed = -1;
				autoScrollDelay = 5;
				autoScrollResize = 0;
				shadow = 0;
			};
			class HScrollbar {
				color[] = {1,1,1,0.6};
				height = 0.028;
			};
			class Controls {
				// Row 1: Spectate(A3), Spectate(ESP), Invisible
				class Spectate: Life_AdminRscButtonMenu {
					idc = 12902;
					text = "Spectate(A3)";
					onButtonClick = "[] spawn life_fnc_adminSpectate";
					x = 0.01 * safezoneW;
					y = 0.01 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class SpectateESP: Life_AdminRscButtonMenu {
					idc = 12960;
					text = "Spectate(ESP)";
					onButtonClick = "[] spawn life_fnc_spectateESP";
					x = 0.01 * safezoneW;
					y = 0.037 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class Invisible: Life_AdminRscButtonMenu {
					idc = 12903;
					text = "Invisible";
					onButtonClick = "[] call life_fnc_adminInvis";
					x = 0.15 * safezoneW;
					y = 0.172 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Row 2: TO ME, TO THEM, TO VEHICLE
				class TPtoME: Life_AdminRscButtonMenu {
					idc = 12905;
					text = "Teleport TO ME";
					onButtonClick = "[true, false] call life_fnc_adminTP;";
					x = 0.01 * safezoneW;
					y = 0.064 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class TPtoTHEM: Life_AdminRscButtonMenu {
					idc = 12906;
					text = "Teleport TO THEM";
					onButtonClick = "[false, true] call life_fnc_adminTP;";
					x = 0.01 * safezoneW;
					y = 0.091 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class ToVehicleTeleport: Life_AdminRscButtonMenu {
					idc = 12920;
					text = "Teleport to Veh";
					onButtonClick = "[false, false, true] call life_fnc_adminTP;";
					x = 0.01 * safezoneW;
					y = 0.118 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Row 3: Admin Jail, Revive, Revive All
				class adminJail: Life_AdminRscButtonMenu {
					idc = 12907;
					text = "ADMIN JAIL";
					onButtonClick = "[] spawn life_fnc_adminPrison;";
					x = 0.01 * safezoneW;
					y = 0.226 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class ReviveBtn: Life_AdminRscButtonMenu {
					idc = 12908;
					text = "REVIVE";
					onButtonClick = "[1] spawn life_fnc_adminRevive";
					x = 0.01 * safezoneW;
					y = 0.199 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class ReviveAllBtn: Life_AdminRscButtonMenu {
					idc = 12909;
					text = "REVIVE ALL";
					onButtonClick = "[2] spawn life_fnc_adminRevive";
					x = 0.15 * safezoneW;
					y = 0.145 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Row 4: Restrain, Un-Restrain, Admin Mode
				class RscButton_1608: Life_AdminRscButtonMenu {
					idc = 12910;
					text = "RESTRAIN";
					onButtonClick = "[] spawn life_fnc_adminRestrain";
					x = 0.01 * safezoneW;
					y = 0.145 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class RscButton_1609: Life_AdminRscButtonMenu {
					idc = 12911;
					text = "UN-RESTRAIN";
					onButtonClick = "[] spawn life_fnc_adminUnrestrain";
					x = 0.01 * safezoneW;
					y = 0.172 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class Godmode: Life_AdminRscButtonMenu {
					idc = 12904;
					text = "ADMIN MODE";
					onButtonClick = "[] call life_fnc_adminMode;";
					x = 0.15 * safezoneW;
					y = 0.091 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Row 5: Teleport, Event Menu, Admin Circle
				class Teleport: Life_AdminRscButtonMenu {
					idc = 12912;
					text = "TELEPORT";
					onButtonClick = "[false] spawn life_fnc_adminTP;";
					x = 0.15 * safezoneW;
					y = 0.01 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class RscButton_1612: Life_AdminRscButtonMenu {
					idc = 12914;
					text = "ADM CIRCLE";
					onButtonClick = "[1] spawn life_fnc_adminCircleClient;";
					x = 0.15 * safezoneW;
					y = 0.037 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Row 6: Admin Circle [Off], Admin Revive (Range), Warn
				class adminCircle: Life_AdminRscButtonMenu {
					idc = 12915;
					text = "ADM CIRCLE [OFF]";
					onButtonClick = "[2] spawn life_fnc_adminCircleClient;";
					x = 0.15 * safezoneW;
					y = 0.064 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class RscButton_1614: Life_AdminRscButtonMenu {
					idc = 12916;
					text = "ADM REVIVE (RNG)";
					onButtonClick = "[3] spawn life_fnc_adminRevive";
					x = 0.15 * safezoneW;
					y = 0.118 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Admin spawn points, up to 5 at a time
				class adminSpawnAdd: Life_AdminRscButtonMenu {
					idc = 12922;
					text = "ADM SPAWN [ADD]";
					onButtonClick = "['add'] spawn life_fnc_adminSpawnsClient;";
					x = 0.15 * safezoneW;
					y = 0.199 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class adminSpawnDel: Life_AdminRscButtonMenu {
					idc = 12923;
					text = "ADM SPAWN [DEL]";
					onButtonClick = "['delete'] spawn life_fnc_adminSpawnsClient;";
					x = 0.15 * safezoneW;
					y = 0.226 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class adminSpawnClear: Life_AdminRscButtonMenu {
					idc = 12924;
					text = "ADM SPAWN [CLEAR]";
					onButtonClick = "['clear'] spawn life_fnc_adminSpawnsClient;";
					x = 0.15 * safezoneW;
					y = 0.253 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class adminWarn: Life_AdminRscButtonMenu {
					idc = 12921;
					text = "WARN";
					onButtonClick = "[] spawn life_fnc_warningClientAdmin;";
					x = 0.01 * safezoneW;
					y = 0.253 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Row 7: Copy Pos buttons
				class copyPosSel: Life_AdminRscButtonMenu {
					idc = 12969;
					text = "COPY POS (SELECTED)";
					onButtonClick = "[false] spawn life_fnc_adminCopyPos;";
					x = 0.01 * safezoneW;
					y = 0.4085 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class copyPosSelf: Life_AdminRscButtonMenu {
					idc = 12970;
					text = "COPY POS (SELF)";
					onButtonClick = "[true] spawn life_fnc_adminCopyPos;";
					x = 0.01 * safezoneW;
					y = 0.4355 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class copyPlayerID: Life_AdminRscButtonMenu {
					idc = 12971;
					text = "COPY PLAYER ID";
					onButtonClick = "[] spawn life_fnc_adminCopyPlayerID;";
					x = 0.01 * safezoneW;
					y = 0.4625 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Money Input Label
				class moneyLabel: Life_RscText {
					idc = -1;
					text = "Money Amount:";
					x = 0.01 * safezoneW;
					y = 0.4895 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.025 * safezoneH;
					sizeEx = 0.035;
					colorText[] = {1,1,1,0.8};
				};

				// Row 8: Money Input
				class moneyEdit: Life_RscEdit {
					idc = 12918;
					text = "0";
					x = 0.01 * safezoneW;
					y = 0.5195 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.03 * safezoneH;
				};

				// Row 9: Add Money buttons
				class addMoneySel: Life_AdminRscButtonMenu {
					idc = 12919;
					text = "ADD MONEY (SELECTED)";
					onButtonClick = "[1] spawn life_fnc_adminAddMoney;";
					x = 0.01 * safezoneW;
					y = 0.564 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class addMoneySelf: Life_AdminRscButtonMenu {
					idc = 12926;
					text = "ADD MONEY (SELF)";
					onButtonClick = "[2] spawn life_fnc_adminAddMoney;";
					x = 0.01 * safezoneW;
					y = 0.591 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Position Input Label
				class posLabel: Life_RscText {
					idc = -1;
					text = "Position [X, Y, Z]:";
					x = 0.01 * safezoneW;
					y = 0.280 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.025 * safezoneH;
					sizeEx = 0.035;
					colorText[] = {1,1,1,0.8};
				};

				// Row 10: Position Input
				class posEdit: Life_RscEdit {
					idc = 12929;
					text = "[0, 0, 0]";
					x = 0.01 * safezoneW;
					y = 0.310 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.03 * safezoneH;
				};

				// Row 11: Set Position buttons
				class setPosSel: Life_AdminRscButtonMenu {
					idc = 12927;
					text = "SET POS (SELECTED)";
					onButtonClick = "[false] spawn life_fnc_adminSetPos;";
					x = 0.01 * safezoneW;
					y = 0.3545 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class setPosSelf: Life_AdminRscButtonMenu {
					idc = 12928;
					text = "SET POS (SELF)";
					onButtonClick = "[true] spawn life_fnc_adminSetPos;";
					x = 0.01 * safezoneW;
					y = 0.3815 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// MyAsylum profile link, populated by life_fnc_adminInfo
				class myAsylumLink: Life_RscStructuredText {
					idc = 12913;
					text = "";
					x = 0.15 * safezoneW;
					y = 0.591 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
					colorBackground[] = {0.12,0.12,0.12,0.4};
				};

				// Query Display
				class queryWindow: Life_RscText {
					idc = 12956;
					x = 0.01 * safezoneW;
					y = 0.629 * safezoneH;
					w = 0.57 * safezoneW;
					h = 0.253 * safezoneH;
					colorBackground[] = {0.12,0.12,0.12,0.4};
				};
				class queryTxt1: Life_RscStructuredText {
					idc = 12944;
					text = "";
					x = 0.02 * safezoneW;
					y = 0.639 * safezoneH;
					w = 0.26 * safezoneW;
					h = 0.233 * safezoneH;
				};
				class queryTxt2: Life_RscStructuredText {
					idc = 12945;
					text = "";
					x = 0.29 * safezoneW;
					y = 0.639 * safezoneH;
					w = 0.26 * safezoneW;
					h = 0.233 * safezoneH;
				};

				// ===== SERVER TOOLS BUTTONS (Column 4) =====
				class restartTypeHeader: Life_RscText {
					idc = -1;
					text = "RESTART TYPE";
					x = 0.43 * safezoneW;
					y = 0.01 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.025 * safezoneH;
					sizeEx = 0.035;
					colorText[] = {1,1,1,1};
					colorBackground[] = {0.3,0,0,0.5};
				};
				class restartTypeSoft: Life_AdminRscButtonMenu {
					idc = 12930;
					text = "SOFT";
					onButtonClick = "['type', 0] call life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.043 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTypeHard: Life_AdminRscButtonMenu {
					idc = 12931;
					text = "HARD";
					onButtonClick = "['type', 1] call life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.070 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTypeUpdate: Life_AdminRscButtonMenu {
					idc = 12932;
					text = "UPDATE";
					onButtonClick = "['type', 2] call life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.097 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTimeHeader: Life_RscText {
					idc = -1;
					text = "RESTART TIME";
					x = 0.43 * safezoneW;
					y = 0.124 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.025 * safezoneH;
					sizeEx = 0.035;
					colorText[] = {1,1,1,1};
					colorBackground[] = {0.3,0,0,0.5};
				};
				class restartTime5: Life_AdminRscButtonMenu {
					idc = 12933;
					text = "5 MIN";
					onButtonClick = "['time', 5] spawn life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.157 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTime15: Life_AdminRscButtonMenu {
					idc = 12934;
					text = "15 MIN";
					onButtonClick = "['time', 15] spawn life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.184 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTime30: Life_AdminRscButtonMenu {
					idc = 12935;
					text = "30 MIN";
					onButtonClick = "['time', 30] spawn life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.211 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTime60: Life_AdminRscButtonMenu {
					idc = 12936;
					text = "60 MIN";
					onButtonClick = "['time', 60] spawn life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.238 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTime90: Life_AdminRscButtonMenu {
					idc = 12937;
					text = "90 MIN";
					onButtonClick = "['time', 90] spawn life_fnc_srvCycAdjust;";
					x = 0.43 * safezoneW;
					y = 0.265 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class restartTypeSelected: Life_RscText {
					idc = 12938;
					text = "SELECTED: SOFT";
					x = 0.43 * safezoneW;
					y = 0.292 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.025 * safezoneH;
					sizeEx = 0.035;
					colorText[] = {1,1,1,1};
					colorBackground[] = {0.12,0.12,0.12,0.6};
				};
			};
		};

		// ===== EVENT TOOLS TAB CONTENT =====
		class EventToolsPanel: Life_RscControlsGroup {
			idc = 13102;
			x = 0.195 * safezoneW + safezoneX;
			y = 0.115 * safezoneH + safezoneY;
			w = 0.79 * safezoneW;
			h = 0.82 * safezoneH;
			show = 0;
			class VScrollbar {
				color[] = {1,1,1,0.6};
				width = 0.021;
				autoScrollSpeed = -1;
				autoScrollDelay = 5;
				autoScrollResize = 0;
				shadow = 0;
			};
			class HScrollbar {
				color[] = {1,1,1,0.6};
				height = 0.028;
			};
			class Controls {
				// Event utility buttons
				class showVehs: Life_AdminRscButtonMenu {
					idc = 12959;
					text = "SHOW VEHICLES";
					onButtonClick = "if (isnil ""life_admin_showVeh"") then {life_admin_showVeh = true;} else {life_admin_showVeh = nil;}; [] spawn life_fnc_eventVehMarkers;";
					x = 0.01 * safezoneW;
					y = 0.01 * safezoneH;
					w = 0.13 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class giftall: Life_AdminRscButtonMenu {
					idc = 12961;
					text = "GIVE GIFT - ALL";
					onButtonClick = "[[0], 'life_fnc_giveGift', civilian] spawn life_fnc_MP; closeDialog 0; ['You gave out gifts to the server.', 'basic'] spawn life_fnc_handleMessage;";
					x = 0.01 * safezoneW;
					y = 0.037 * safezoneH;
					w = 0.13 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class toggleSnow: Life_AdminRscButtonMenu {
					idc = 12963;
					text = "SNOW";
					onButtonClick = "['snow'] spawn life_fnc_adminWeather;";
					x = 0.01 * safezoneW;
					y = 0.064 * safezoneH;
					w = 0.13 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class toggleRain: Life_AdminRscButtonMenu {
					idc = 12964;
					text = "RAIN";
					onButtonClick = "['rain'] spawn life_fnc_adminWeather;";
					x = 0.01 * safezoneW;
					y = 0.091 * safezoneH;
					w = 0.13 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class Crate_CopMK: Life_AdminRscButtonMenu {
					idc = 12968;
					text = "COP MK-I CRATE";
					onButtonClick = "[0] spawn life_fnc_adminCrate;";
					x = 0.01 * safezoneW;
					y = 0.118 * safezoneH;
					w = 0.13 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class inventoryFix: Life_AdminRscButtonMenu {
					idc = 12962;
					text = "FIX INV ACCESS";
					onButtonClick = "cursorObject setVariable ['ga_activeTrunk', nil, true]; ['Done.', 'basic'] spawn life_fnc_handleMessage";
					x = 0.01 * safezoneW;
					y = 0.145 * safezoneH;
					w = 0.13 * safezoneW;
					h = 0.022 * safezoneH;
				};

				class spawnEventRebelCrate: Life_AdminRscButtonMenu {
					idc = -1;
					text = "Event Rebel Crate";
					onButtonClick = "[] spawn life_fnc_adminSpawnEventRebelCrate;";
					x = 0.16 * safezoneW;
					y = 0.01 * safezoneH;
					w = 0.17 * safezoneW;
					h = 0.022 * safezoneH;
				};

				// Event Menu Controls - Headers
				class EventListHeader: Life_RscText {
					idc = -1;
					text = "EVENTS";
					x = 0.01 * safezoneW;
					y = 0.19 * safezoneH;
					w = 0.28 * safezoneW;
					h = 0.018 * safezoneH;
					sizeEx = 0.035;
					colorText[] = {1,1,1,0.8};
				};
				class LocationListHeader: Life_RscText {
					idc = -1;
					text = "LOCATIONS";
					x = 0.31 * safezoneW;
					y = 0.19 * safezoneH;
					w = 0.28 * safezoneW;
					h = 0.018 * safezoneH;
					sizeEx = 0.035;
					colorText[] = {1,1,1,0.8};
				};

				// 50% width listboxes
				class EventList: Life_RscListBox {
					idc = 3901;
					x = 0.01 * safezoneW;
					y = 0.20 * safezoneH;
					w = 0.28 * safezoneW;
					h = 0.56 * safezoneH;
					colorBackground[] = {0.12,0.12,0.12,0.5};
					sizeEx = 0.04;
					font = "puristaMedium";
					onLBSelChanged = "_this call life_fnc_adminEventMenuLB";
				};
				class EventLocationList: Life_RscListBox {
					idc = 3902;
					x = 0.31 * safezoneW;
					y = 0.20 * safezoneH;
					w = 0.28 * safezoneW;
					h = 0.56 * safezoneH;
					colorBackground[] = {0.12,0.12,0.12,0.5};
					sizeEx = 0.04;
					font = "puristaMedium";
				};
				class StartEvent: Life_AdminRscButtonMenu {
					idc = -1;
					text = "START EVENT";
					onButtonClick = "[] spawn life_fnc_handleAdminEvent;";
					x = 0.01 * safezoneW;
					y = 0.79 * safezoneH;
					w = 0.13 * safezoneW;
					h = 0.022 * safezoneH;
				};
			};
		};

		// ===== WEAPONS & GEAR TAB CONTENT =====
		class WeaponsGearPanel: Life_RscControlsGroup {
			idc = 13103;
			x = 0.195 * safezoneW + safezoneX;
			y = 0.115 * safezoneH + safezoneY;
			w = 0.79 * safezoneW;
			h = 0.82 * safezoneH;
			show = 0;
			class VScrollbar {
				color[] = {1,1,1,0.6};
				width = 0.021;
				autoScrollSpeed = -1;
				autoScrollDelay = 5;
				autoScrollResize = 0;
				shadow = 0;
			};
			class HScrollbar {
				color[] = {1,1,1,0.6};
				height = 0.028;
			};
			class Controls {
				// Placeholder for future weapons & gear features
				class weaponsGearInfo: Life_RscText {
					idc = -1;
					text = "Weapons & Gear tools will be added here";
					x = 0.15 * safezoneW;
					y = 0.01 * safezoneH;
					w = 0.76 * safezoneW;
					h = 0.05 * safezoneH;
					sizeEx = 0.04;
					colorText[] = {1,1,1,0.6};
					colorBackground[] = {0.12,0.12,0.12,0.3};
				};
			};
		};

		// ===== VEHICLES TAB CONTENT =====
		class VehiclesPanel: Life_RscControlsGroup {
			idc = 13104;
			x = 0.0287186 * safezoneW + safezoneX;
			y = 0.115 * safezoneH + safezoneY;
			w = 0.96525 * safezoneW;
			h = 0.82 * safezoneH;
			show = 0;
			class VScrollbar {
				color[] = {1,1,1,0.6};
				width = 0.021;
				autoScrollSpeed = -1;
				autoScrollDelay = 5;
				autoScrollResize = 0;
				shadow = 0;
			};
			class HScrollbar {
				color[] = {1,1,1,0.6};
				height = 0.028;
			};
			class Controls {
				// Vehicles list (left side)
				class vehiclesList: Life_RscListBox {
					idc = 12943;
					sizeEx = 0.04;
					x = 0;
					y = 0.01 * safezoneH;
					w = 0.1495 * safezoneW;
					h = 0.82 * safezoneH;
					colorBackground[] = {0.12,0.12,0.12,0.5};
				};

				// Vehicle action buttons (next to list)
				class spawnVeh: Life_AdminRscButtonMenu {
					idc = 12942;
					text = "SPAWN";
					onButtonClick = "[1] spawn life_fnc_adminSpawnVehicle;";
					x = 0.195 * safezoneW;
					y = 0.01 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};
				class deleteVeh: Life_AdminRscButtonMenu {
					idc = 12966;
					text = "DELETE (1KM)";
					onButtonClick = "[2] spawn life_fnc_adminSpawnVehicle;";
					x = 0.195 * safezoneW;
					y = 0.037 * safezoneH;
					w = 0.11 * safezoneW;
					h = 0.022 * safezoneH;
				};			};
		};
	};
};
