class Life_cell_phone {
	idd = 3000;
	name = "life_cell_phone";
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
		class Background: Life_RscText
		{
			idc = -1;

			x = -6.95 * UI_GRID_W + UI_GRID_X;
			y = -13.50 * UI_GRID_H + UI_GRID_Y;
			w = 13.638 * UI_GRID_W;
			h = 26.0495 * UI_GRID_H;
			colorBackground[] = {0,0,0,0.5};
		};
		class MessageTitle: Life_RscStructuredText
		{
			idc = -1;

			text = "<t size='0.90' align='center'>Message to send</t>"; //--- ToDo: Localize;
			x = -6.95 * UI_GRID_W + UI_GRID_X;
			y = -13.50 * UI_GRID_H + UI_GRID_Y;
			w = 13.638 * UI_GRID_W;
			h = 1.35 * UI_GRID_H;
			colorBackground[] = {0,0,0,0.2};
		};
        class MessageInput: Life_RscEdit
        {
            idc = 3001;

            text = "";
            x = -6.44 * UI_GRID_W + UI_GRID_X;
            y = -10.91 * UI_GRID_H + UI_GRID_Y;
            w = 12.436 * UI_GRID_W;
            h = 1.188 * UI_GRID_H;
        };
        class AllPlayers: Life_RscCombo
        {
            idc = 3002;

            x = -6.44 * UI_GRID_W + UI_GRID_X;
            y = -9.45 * UI_GRID_H + UI_GRID_Y;
            w = 8.452 * UI_GRID_W;
            h = 1.161 * UI_GRID_H;
        };
        class SendBasicText: Life_RscButtonMenu
        {
            idc = 3003;
            period = 0;
            periodOver = 2;
            periodFocus = 0;

            text = "Send"; //--- ToDo: Localize;
            x = 2.4 * UI_GRID_W + UI_GRID_X;
            y = -9.45 * UI_GRID_H + UI_GRID_Y;
            w = 3.648 * UI_GRID_W;
            h = 1.161 * UI_GRID_H;
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.5,0,0,0.5};
        };
        x = -6.44 * UI_GRID_W + UI_GRID_X;
        w = 12.436 * UI_GRID_W;
		class SendPoliceText: Life_RscButtonMenu
		{
            idc = 3004;
            period = 0;
            periodOver = 2;
            periodFocus = 0;

            text = "Send To Police"; //--- ToDo: Localize;
            x = -6.44 * UI_GRID_W + UI_GRID_X;
            y = -8.05 * UI_GRID_H + UI_GRID_Y;
            w = 12.436 * UI_GRID_W;
            h = 1.188 * UI_GRID_H;
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.5,0,0,0.5};
		};
		class SendMedicText: Life_RscButtonMenu
		{
			idc = 3005;
			period = 0;
			periodOver = 2;
			periodFocus = 0;

			text = "Send To Medics"; //--- ToDo: Localize;
			x = -6.44 * UI_GRID_W + UI_GRID_X;
			y = -6.64 * UI_GRID_H + UI_GRID_Y;
			w = 12.436 * UI_GRID_W;
			h = 1.188 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.5,0,0,0.5};
		};
		class SendToAdminText: Life_RscButtonMenu
		{
			idc = 3006;
			period = 0;
			periodOver = 2;
			periodFocus = 0;

			text = "Send To Online Admins"; //--- ToDo: Localize;
			x = -6.44 * UI_GRID_W + UI_GRID_X;
			y = -5.27 * UI_GRID_H + UI_GRID_Y;
			w = 12.436 * UI_GRID_W;
			h = 1.188 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.5,0,0,0.5};
		};
		class SentTaxiRequest: Life_RscButtonMenu
		{
			idc = 3007;
			period = 0;
			periodOver = 2;
			periodFocus = 0;

			text = "Call Taxi (Gives POS)"; //--- ToDo: Localize;
			x = -6.44 * UI_GRID_W + UI_GRID_X;
			y = -3.84 * UI_GRID_H + UI_GRID_Y;
			w = 12.436 * UI_GRID_W;
			h = 1.188 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.5,0,0,0.5};
		};
		class SendAllText: Life_RscButtonMenu
		{
			idc = 3008;
			period = 0;
			periodOver = 2;
			periodFocus = 0;

			text = "Admin Message to All"; //--- ToDo: Localize;
			x = -6.44 * UI_GRID_W + UI_GRID_X;
			y = -2.46 * UI_GRID_H + UI_GRID_Y;
			w = 12.436 * UI_GRID_W;
			h = 1.188 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.5,0,0,0.5};
		};
		class AdminSendText: Life_RscButtonMenu
		{
			idc = 3009;
			period = 0;
			periodOver = 2;
			periodFocus = 0;

			text = "Admin Message Send"; //--- ToDo: Localize;
			x = -6.44 * UI_GRID_W + UI_GRID_X;
			y = -1.06 * UI_GRID_H + UI_GRID_Y;
			w = 12.436 * UI_GRID_W;
			h = 1.188 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.5,0,0,0.5};
		};
		class MessageHistory: Life_RscButtonMenu
		{
			idc = 3010;
			period = 0;
			periodOver = 2;
			periodFocus = 0;

			text = "Message History"; //--- ToDo: Localize;
            x = -6.95 * UI_GRID_W + UI_GRID_X;
        	y = 12.65 * UI_GRID_H + UI_GRID_Y;
        	w = 13.638 * UI_GRID_W;
        	h = 1.188 * UI_GRID_H;
			colorText[] = {1,1,1,1};
			colorBackground[] = {0.5,0,0,0.5};
		};
	};
};
