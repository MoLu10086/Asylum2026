class life_smartphone {
	idd = 90000;
	name= "life_smartphone";
	movingEnable = false;
	enableSimulation = true;
	location = "fadeOnly";


	class Life_PhoneButton: Life_RscButtonMenu {
		animTextureNormal = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureDisabled = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureOver = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureFocused = "#(argb,8,8,3)color(0,0,0,0)";
		animTexturePressed = "#(argb,8,8,3)color(0,0,0,0)";
		animTextureDefault = "#(argb,8,8,3)color(0,0,0,0)";
		onLoad = "(_this select 0) ctrlShow false";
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
			tooltip = "Close your phone"; //--- ToDo: Localize;
		};
		class ButtonOne: Life_PhoneButton
		{
			idc = 90200;

			x = -6.52 * UI_GRID_W + UI_GRID_X;
			y = -13.18 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTwo: Life_PhoneButton
		{
			idc = 90201;

			x = -3.36 * UI_GRID_W + UI_GRID_X;
			y = -13.18 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonThree: Life_PhoneButton
		{
			idc = 90202;

			x = -0.19 * UI_GRID_W + UI_GRID_X;
			y = -13.18 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonFour: Life_PhoneButton
		{
			idc = 90203;

			x = 2.98 * UI_GRID_W + UI_GRID_X;
			y = -13.18 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonFive: Life_PhoneButton
		{
			idc = 90204;

			x = -6.52 * UI_GRID_W + UI_GRID_X;
			y = -9.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonSix: Life_PhoneButton
		{
			idc = 90205;

			x = -3.36 * UI_GRID_W + UI_GRID_X;
			y = -9.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonSeven: Life_PhoneButton
		{
			idc = 90206;

			x = -0.19 * UI_GRID_W + UI_GRID_X;
			y = -9.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonEight: Life_PhoneButton
		{
			idc = 90207;

			x = 2.98 * UI_GRID_W + UI_GRID_X;
			y = -9.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonNine: Life_PhoneButton
		{
			idc = 90208;

			x = -6.52 * UI_GRID_W + UI_GRID_X;
			y = -6.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTen: Life_PhoneButton
		{
			idc = 90209;

			x = -3.36 * UI_GRID_W + UI_GRID_X;
			y = -6.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonEleven: Life_PhoneButton
		{
			idc = 90210;

			x = -0.19 * UI_GRID_W + UI_GRID_X;
			y = -6.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTwelve: Life_PhoneButton
		{
			idc = 90211;

			x = 2.98 * UI_GRID_W + UI_GRID_X;
			y = -6.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonThirteen: Life_PhoneButton
		{
			idc = 90212;

			x = -6.52 * UI_GRID_W + UI_GRID_X;
			y = -2.50 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonFourteen: Life_PhoneButton
		{
			idc = 90213;

			x = -3.36 * UI_GRID_W + UI_GRID_X;
			y = -2.50 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonFifteen: Life_PhoneButton
		{
			idc = 90214;

			x = -0.19 * UI_GRID_W + UI_GRID_X;
			y = -2.50 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonSixteen: Life_PhoneButton
		{
			idc = 90215;

			x = 2.98 * UI_GRID_W + UI_GRID_X;
			y = -2.50 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonSeventeen: Life_PhoneButton
		{
			idc = 90216;

			x = -6.52 * UI_GRID_W + UI_GRID_X;
			y = 1.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonEightteen: Life_PhoneButton
		{
			idc = 90217;

			x = -3.36 * UI_GRID_W + UI_GRID_X;
			y = 1.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonNineteen: Life_PhoneButton
		{
			idc = 90218;

			x = -0.19 * UI_GRID_W + UI_GRID_X;
			y = 1.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTwenty: Life_PhoneButton
		{
			idc = 90219;

			x = 2.98 * UI_GRID_W + UI_GRID_X;
			y = 1.06 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTwentyOne: Life_PhoneButton
		{
			idc = 90220;

			x = -6.52 * UI_GRID_W + UI_GRID_X;
			y = 4.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTwentyTwo: Life_PhoneButton
		{
			idc = 90221;

			x = -3.36 * UI_GRID_W + UI_GRID_X;
			y = 4.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTwentyThree: Life_PhoneButton
		{
			idc = 90222;

			x = -0.19 * UI_GRID_W + UI_GRID_X;
			y = 4.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class ButtonTwentyFour: Life_PhoneButton
		{
			idc = 90223;

			x = 2.98 * UI_GRID_W + UI_GRID_X;
			y = 4.62 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3.267 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class GlobalButtonOne: Life_PhoneButton
		{
			idc = 90100;

			x = -6.52 * UI_GRID_W + UI_GRID_X;
			y = 11.25 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class GlobalButtonTwo: Life_PhoneButton
		{
			idc = 90101;

			x = -3.36 * UI_GRID_W + UI_GRID_X;
			y = 11.25 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class GlobalButtonThree: Life_PhoneButton
		{
			idc = 90102;

			x = -0.19 * UI_GRID_W + UI_GRID_X;
			y = 11.25 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
		class GlobalButtonFour: Life_PhoneButton
		{
			idc = 90103;

			x = 2.98 * UI_GRID_W + UI_GRID_X;
			y = 11.25 * UI_GRID_H + UI_GRID_Y;
			w = 3.168 * UI_GRID_W;
			h = 3 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0,0,0,0.8};
		};
	};
};
