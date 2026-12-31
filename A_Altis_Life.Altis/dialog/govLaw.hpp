class govLaw {
	idd = 250000;
	name= "govLaw";
	movingEnable = false;
	enableSimulation = true;


	class Life_PhoneButton: Life_RscButtonMenu {
		animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureOver = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
		animTexturePressed = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
		onLoad = "(_this select 0) ctrlShow false";
	};

	class Life_PhoneSlider: life_RscXSliderH {
		color[] = {1,1,1,0.75};
		colorActive[] = {1,1,1,0.75};
		colorDisabled[] = {1,1,1,0.75};
	};

	class Life_PhoneCheckbox: Life_RscCheckbox {
		strings[] = {OFF};
		checked_strings[] = {ON};
		colorSelectedBg[] = {0,0,0,0};
		colorText[] = {1,0,0,1};
		colorTextSelect[] = {0,1,0,1};
		colorBackground[] = {0,0,0,0};
	};

	class controlsBackground {

		class PhoneWallpaper: Life_RscPictureKeepAspect
		{
			idc = 90300;
			onLoad = "(_this select 0 ) ctrlSetText ('images\wallpapers\' + ((life_wallpapers select (life_wallpapers findIf {(_x select 0) isEqualTo life_wallpaper})) select 1))";

			x = -28.96 * UI_GRID_W + UI_GRID_X;
			y = -16.44 * UI_GRID_H + UI_GRID_Y;
			w = 57.6002 * UI_GRID_W;
			h = 32.1625 * UI_GRID_H;
			colorBackground[] = {0,0,0,0};
		};
		class PhoneFrame: Life_RscPictureKeepAspect
		{
			idc = -1;

			text = "images\phone.paa"; //--- ToDo: Localize;
			x = -28.96 * UI_GRID_W + UI_GRID_X;
			y = -16.2 * UI_GRID_H + UI_GRID_Y;
			w = 57.6002 * UI_GRID_W;
			h = 31.8655 * UI_GRID_H;
			colorBackground[] = {0,0,0,0};
		};
		class StatusTextLeft: Life_RscStructuredText
		{
			idc = 90301;
			onLoad = "(_this select 0) ctrlShow false";

			x = -6.51 * UI_GRID_W + UI_GRID_X;
			y = -15.36 * UI_GRID_H + UI_GRID_Y;
			w = 13.248 * UI_GRID_W;
			h = 0.675001 * UI_GRID_H;
		};
		class StatusTextCenter: Life_RscStructuredText
		{
			idc = 90302;
			onLoad = "(_this select 0) ctrlShow false";

			x = -7.01 * UI_GRID_W + UI_GRID_X;
			y = -15.36 * UI_GRID_H + UI_GRID_Y;
			w = 13.248 * UI_GRID_W;
			h = 0.675001 * UI_GRID_H;
		};
		class StatusTextRight: Life_RscStructuredText
		{
			idc = 90303;
			onLoad = "(_this select 0) ctrlShow false";

			x = -7.51 * UI_GRID_W + UI_GRID_X;
			y = -15.36 * UI_GRID_H + UI_GRID_Y;
			w = 13.248 * UI_GRID_W;
			h = 0.675001 * UI_GRID_H;
		};
	};
	class controls {


		class HomeButton: Life_PhoneButton
		{
			onButtonClick = "closeDialog 0";
			onLoad = "(_this select 0) ctrlShow true";
			idc = 1005;

			x = -3.08 * UI_GRID_W + UI_GRID_X;
			y = 14.50 * UI_GRID_H + UI_GRID_Y;
			w = 5.66402 * UI_GRID_W;
			h = 1 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
			tooltip = "Go back to home screen"; //--- ToDo: Localize;
		};
		class AllSettingsBackground: Life_RscText
		{
			idc = -1;

            x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = -13.5 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 26.0495 * UI_GRID_H;
			colorBackground[] = {0,0,0,0.5};
		};
		class AllSettings: Life_RscControlsGroupNoScrollbars
		{
			idc = 250001;
			scrollSpeed = 0.1;

            x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = -13.5 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 26.0495 * UI_GRID_H;

			class controls {

				#define padding 0.0050

				/* Break [0.0250] */


				class taxHeader: Life_RscText
				{
					idc = -1;
					text = "Tax Rate";
					sizeEx = 0.032;
					style = 2;

					x = 0;
					y = 0;
					w = 0.3220;
					h = 0.0500;

					colorBackground[] = {0, 0, 0, 0.50};
				};

				class taxStart: Life_RscText
				{
					idc = -1;

					x = 0;
					y = (0.0500 + (padding * 1));
					w = 0.3220;
					h = 0.0250;

					colorBackground[] = {0, 0, 0, 0.50};
				};

				class taxValue: Life_RscText
				{
					idc = 1001;
					text = "[100%]";
					sizeEx = 0.032;
					style = 1;

					x = 0;
					y = (0.0750 + (padding * 2.25));
					w = 0.3220;
					h = 0.0500;

					colorBackground[] = {0, 0, 0, 0.50};
				};

				class taxSlider : Life_PhoneSlider
				{
					idc = 1002;
					tooltip = "Tax Percent";

					x = 0.050;
					y = (0.0750 + (padding * 2.25));
					w = 0.1900;
					h = 0.0500;
				};

				class taxEnd: Life_RscText
				{
					idc = -1;

					x = 0;
					y = (0.4000 + (padding * 9.75));
					w = 0.3220;
					h = 0.0250;

					colorBackground[] = {0, 0, 0, 0.50};
				};

			/* Break [0.0250] */

				class ToggleLawsHeader: Life_RscText
				{
					idc = -1;
					text = "Toggle Laws";
					sizeEx = 0.032;
					style = 2;

					x = 0;
					y = (0.4500 + (padding * 11.75));
					w = 0.3220;
					h = 0.0500;

					colorBackground[] = {0, 0, 0, 0.50};
				};

				class ToggleLawsStart: Life_RscText
				{
					idc = -1;

					x = 0;
					y = (0.5000 + (padding * 12.75));
					w = 0.3220;
					h = 0.0250;

					colorBackground[] = {0, 0, 0, 0.50};
				};

				class WeedLabel: Life_RscText
				{
					idc = -1;
					text = "Weed Legal:";
					sizeEx = 0.032;

					x = 0;
					y = (0.5250 + (padding * 13.75));
					w = 0.3220;
					h = 0.0500;

					colorBackground[] = {0, 0, 0, 0.50};
				};

				class WeedCheckBox: Life_PhoneCheckbox
				{
					idc = 1003;
					sizeEx = 0.032;
					style = 2;

					x = 0.190;
					y = (0.5250 + (padding * 13.75));
					w = 0.1320;
					h = 0.0500;
				};

				class DeathPenLabel: Life_RscText
				{
					idc = -1;
					text = "Death Penalty:";
					sizeEx = 0.032;

					x = 0;
					y = (0.5750 + (padding * 15));
					w = 0.3220;
					h = 0.0500;

					colorBackground[] = {0, 0, 0, 0.50};
				};

				class DeathPenCheckBox: Life_PhoneCheckbox
				{
					idc = 1004;
					sizeEx = 0.032;
					style = 2;

					x = 0.190;
					y = (0.5750 + (padding * 15));
					w = 0.1320;
					h = 0.0500;
				};
			};
		};
	};
};
