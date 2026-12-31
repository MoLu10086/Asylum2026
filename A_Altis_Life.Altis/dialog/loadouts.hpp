class life_loadout_system {
	idd = 39400;
	name = "life_loadout_system";
	movingEnable = false;
	enableSimulation = true;
	location = "fadeOnly";

	class controls {
		class MissingBlankControl: Life_RscText {
			idc = -1;
			text = "";

			x = 0;
			y = 0;
			w = 0;
			h = 0;
		};

		class MainBackground: Life_RscText {
			idc = -1;
			text = "";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0;
			y = 0.144;
			w = 1;
			h = 0.756;

			colorBackground[] = {0,0,0,0.7};
		};

		class SelectedItemPreviewBackgroundOuter: Life_RscText {
			idc = -1;
			text = "";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0.485;
			y = 0.1515;
			w = 0.51;
			h = 0.25;

			colorBackground[] = {0,0,0,0.25};
		};

		class SelectedItemPreviewBackgroundInner: Life_RscText {
			idc = -1;
			text = "";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0.4896;
			y = 0.15875;
			w = 0.50045;
			h = 0.23645;

			colorBackground[] = {0.25,0.25,0.25,0.5};
		};

		class SideItemListTitleText: Life_RscTitle {
			idc = -1;
			style = 2;
			sizeEx = 0.038;
			text = "Available Loadouts";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0.485;
			y = 0.4065;
			w = 0.51;
			h = 0.038;

			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0, 0.3, 1, 0.7};
		};

		class TitleText: Life_RscTitle {
			idc = 39401;
			sizeEx = 0.038;
			text = "Asylum Loadout System";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0;
			y = 0.101;
			w = 1;
			h = 0.038;

			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0, 0.3, 1, 0.7};
		};

		class MainListTitle: Life_RscTitle {
			idc = -1;
			style = 2;
			sizeEx = 0.038;
			text = "Loadout Preview";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0.0050;
			y = 0.1515;
			w = 0.4750;
			h = 0.0400;

			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0, 0.3, 1, 0.7};
		};

		class SelectedItemPreview: Life_RscPictureKeepAspect {
			idc = 39403;
			text = "";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0.4896;
			y = 0.15875;
			w = 0.50045;
			h = 0.23645;
		};

		class ExitButton: LifeRscExitButton {
			x = 0.97;
			y = 0.101;
			w = 0.02999;
			h = 0.038;
		};

		class MainItemListGroup: Life_RscControlsGroupNoScrollbars {
			idc = 39404;
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0.005;
			y = 0.1978;
			w = 0.475;
			h = 0.6965 + 0.1;

			class controls {
				class MainItemListBackground: Life_RscText {
					idc = 1003;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					x = 0;
					y = 0.05;
					w = 0.475;
					h = 0.65;

					colorBackground[] = {0,0,0,0.5};
				};

				class MainItemList: Life_RscListNBox {
					idc = 1000;
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					sizeEx = 0.028;
					default = 1;
					colorSelectBackground[] = {0.95, 0.95, 0.95, 0.4};
					colorSelectBackground2[] = {0.95, 0.95, 0.95, 0.4};
					rowHeight = 0.05;
					period = 0;
					x = 0;
					y = 0.05;
					w = 0.475;
					h = 0.65;
				};
			};
		};

		class SideItemListGroup: Life_RscControlsGroupNoScrollbars {
			idc = 39405;
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			x = 0.485;
			y = 0.4495;
			w = 0.51;
			h = 0.445 + 0.1;

			class controls {
				class SideItemListBackground: Life_RscText {
					idc = 1003;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					x = 0;
					y = 0.05;
					w = 0.51;
					h = 0.349;

					colorBackground[] = {0,0,0,0.5};
				};

				class SideItemList: Life_RscListNBox {
					idc = 1000;
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					sizeEx = 0.028;
					colorSelectBackground[] = {0.95, 0.95, 0.95, 0.4};
					colorSelectBackground2[] = {0.95, 0.95, 0.95, 0.4};
					rowHeight = 0.05;
					period = 0;
					x = 0;
					y = 0.05;
					w = 0.51;
					h = 0.349;
				};

				class SideItemListButtonPaddingLeft: Life_RscButtonMenu {
					idc = 1004;
					text = "Save";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					x = 0;
					y = 0.4048;
					w = 0.1225;
					h = 0.04;

					animTextureNormal = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDisabled = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureOver = "#(argb,8,8,3)color(0,0.3,1,0.5)";
					animTextureFocused = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTexturePressed = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDefault = "#(argb,8,8,3)color(0,0.3,1,1)";

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};

				class SideItemListButton: Life_RscButtonMenu {
					idc = 1001;
					text = "Equip Loadout";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					x = 0.126;
					y = 0.4048;
					w = 0.2575;
					h = 0.04;

					animTextureNormal = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDisabled = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureOver = "#(argb,8,8,3)color(0,0.3,1,0.5)";
					animTextureFocused = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTexturePressed = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDefault = "#(argb,8,8,3)color(0,0.3,1,1)";

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};

                class SideItemListButtonLeft: Life_RscButtonMenu {
					idc = 1006;
					text = "Dollars";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					x = 0.126;
					y = 0.4048;
					w = 0.1265;
					h = 0.04;

					animTextureNormal = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDisabled = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureOver = "#(argb,8,8,3)color(0,0.3,1,0.5)";
					animTextureFocused = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTexturePressed = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDefault = "#(argb,8,8,3)color(0,0.3,1,1)";

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};

                class SideItemListButtonRight: Life_RscButtonMenu {
					idc = 1007;
					text = "BM";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					x = 0.257;
					y = 0.4048;
					w = 0.1275;
					h = 0.04;

					animTextureNormal = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDisabled = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureOver = "#(argb,8,8,3)color(0,0.3,1,0.5)";
					animTextureFocused = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTexturePressed = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDefault = "#(argb,8,8,3)color(0,0.3,1,1)";

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};

				class SideItemListButtonPaddingRight: Life_RscButtonMenu {
					idc = 1005;
					text = "Delete";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					x = 0.3875;
					y = 0.4048;
					w = 0.1225;
					h = 0.04;

					animTextureNormal = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDisabled = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureOver = "#(argb,8,8,3)color(0,0.3,1,0.5)";
					animTextureFocused = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTexturePressed = "#(argb,8,8,3)color(0,0.3,1,1)";
					animTextureDefault = "#(argb,8,8,3)color(0,0.3,1,1)";

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};
			};
		};
	};
};
