class life_weapon_shop {

	idd = 39400;
	name = "life_weapon_shop";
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
			text = "Ammunition and Scopes";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0.485;
			y = 0.4065;
			w = 0.51;
			h = 0.038;

			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.4,0,0,0.7};
		};

		class TitleText: Life_RscTitle {

			idc = 39401;
			sizeEx = 0.038;
			text = "Rebel Weapon Shop";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0;
			y = 0.101;
			w = 1;
			h = 0.038;

			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.4,0,0,0.7};
		};

		class FilterList: Life_RscXListBox {

			idc = 39402;
			sizeEx = 0.032;
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
			default = 1;

			x = 0.0050;
			y = 0.1515;
			w = 0.4750;
			h = 0.0400;

			soundSelect[] = {"",0,0};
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
					h = 0.601;

					colorBackground[] = {0,0,0,0.5};
				};

				class MainItemList: Life_RscListNBox {

					idc = 1000;
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					sizeEx = 0.028;
					colorSelectBackground[] = {0.95, 0.95, 0.95, 0.4};
					colorSelectBackground2[] = {0.95, 0.95, 0.95, 0.4};
					rowHeight = 0.05;
					period = 0;

					x = 0;
					y = 0.05;
					w = 0.475;
					h = 0.601;
				};

				class MainItemListButtonPaddingLeft: Life_RscText {

					idc = -1;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0;
					y = 0.656;
					w = 0.11375;
					h = 0.04;

					colorBackground[] = {0,0,0,0.5};
				};

				class MainItemListButton: Life_RscButtonMenu {

					idc = 1001;
					text = "Purchase";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0.118;
					y = 0.656;
					w = 0.2395;
					h = 0.04;

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};

				class MainItemListButtonPaddingRight: Life_RscText {

					idc = -1;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0.36125;
					y = 0.656;
					w = 0.11375;
					h = 0.04;

					colorBackground[] = {0,0,0,0.5};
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

				class SideItemListButtonPaddingLeft: Life_RscText {

					idc = -1;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0;
					y = 0.4048;
					w = 0.1225;
					h = 0.04;

					colorBackground[] = {0,0,0,0.5};
				};

				class SideItemListButton: Life_RscButtonMenu {

					idc = 1001;
					text = "Purchase Addon";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0.126;
					y = 0.4048;
					w = 0.2575;
					h = 0.04;

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};

				class SideItemListButtonPaddingRight: Life_RscText {

					idc = -1;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0.3875;
					y = 0.4048;
					w = 0.1225;
					h = 0.04;

					colorBackground[] = {0,0,0,0.5};
				};
			};
		};
	};
};


class Life_RscListNBoxHeaderButton : Life_RscButtonMenu {

	period = 0;
	periodFocus = 0;
	periodOver = 0;
	animTextureNormal = "#(argb,8,8,3)color(0,0,0,1)";
	animTextureDisabled = "#(argb,8,8,3)color(0,0,0,1)";
	animTextureOver = "#(argb,8,8,3)color(0,0,0,1)";
	animTextureFocused = "#(argb,8,8,3)color(0,0,0,1)";
	animTexturePressed = "#(argb,8,8,3)color(0,0,0,1)";
	animTextureDefault = "#(argb,8,8,3)color(0,0,0,1)";
	colorDisabled[] = {1, 1, 1, 0.5};

	class TextPos {
		left = 0.012;
		top = 0.008;
		right = 0.005;
		bottom = 0;
	};

	soundEnter[] = {"",0,0};
	soundPush[] = {"",0,0};
	soundClick[] = {"",0,0};
	soundEscape[] = {"",0,0};
};
