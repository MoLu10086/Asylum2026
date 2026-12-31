class life_roulette {
	idd = 7800;
	name = "life_roulette";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class Roulette_Background: Life_RscText
		{
			idc = -1;
			x = 0.267969 * safezoneW + safezoneX;
			y = 0.324 * safezoneH + safezoneY;
			w = 0.464062 * safezoneW;
			h = 0.198 * safezoneH;
			colorBackground[] = {0,0,0,0.85};
		};

		class Roulette_BottomBar: RscText_ASYUI //STICKY 
		{
			idc = -1;
			x = safezoneX;
			y = safezoneH + safezoneY - (0.044 * safezoneH);
			w = safezoneW;
			h = 0.044 * safezoneH;
			colorBackground[] = {0,0,0,0.85};
		};

		class Roulette_onlytimerback: RscText_ASYUI
		{
			idc = 7817;
			x = 0.4175 * safezoneW + safezoneX;
			y = 0.8388 * safezoneH + safezoneY;
			w = 0.170156 * safezoneW;
			h = 0.066 * safezoneH;
			colorBackground[] = {0,0,0,0.70};
		};

		class Roulette_betback: RscText_ASYUI
		{
			idc = 7820;
			x = safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.165 * safezoneW;
			h = 0.143 * safezoneH;		
			colorBackground[] = {0,0,0,0.70};
		};
	};

	class controls {
		class Roulette_ExitButton: RscButton_ASYUI_BOTTOMBAR //STICKY 
		{
			idc = 7823;
			text = "EXIT TABLE";
			onButtonClick = "['exitGame'] call life_fnc_roulette;";
			x = safezoneW + safezoneX - (0.139219 * safezoneW);
			y = safezoneH + safezoneY - (0.044 * safezoneH);
			w = 0.139219 * safezoneW;
			h = 0.044 * safezoneH;
			colorBackground[] = {0.549,0.067,0.067,1};
			colorBackgroundActive[] = {0.478,0,0,1};
			colorFocused[] = {0.259,0.035,0.035,1};
			colorBackgroundDisabled[] = {0.259,0.035,0.035,1};
		};

		class Roulette_Item1: life_RscPicture
		{
			idc = 7801;
			text = "";
			x = 0.273125 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};

		class Roulette_Item2: life_RscPicture
		{
			idc = 7802;
			text = "";
			x = 0.324687 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		class Roulette_Item3: life_RscPicture
		{
			idc = 7803;
			text = "";
			x = 0.37625 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		class Roulette_Item4: life_RscPicture
		{
			idc = 7804;
			text = "";
			x = 0.427812 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		class Roulette_Item5: life_RscPicture
		{
			idc = 7805;
			text = "";
			x = 0.479375 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		class Roulette_Item6: life_RscPicture
		{
			idc = 7806;
			text = "";
			x = 0.530937 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		class Roulette_Item7: life_RscPicture
		{
			idc = 7807;
			text = "";
			x = 0.5825 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		class Roulette_Item8: life_RscPicture
		{
			idc = 7808;
			text = "";
			x = 0.634062 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		class Roulette_Item9: life_RscPicture
		{
			idc = 7809;
			text = "";
			x = 0.685625 * safezoneW + safezoneX;
			y = 0.335 * safezoneH + safezoneY;
			w = 0.04125 * safezoneW;
			h = 0.066 * safezoneH;
		};
		// class Roulette_BetInput: Life_RscEdit
		// {
		// 	idc = 7810;
		// 	text = "";
		// 	x = 0.329844 * safezoneW + safezoneX;
		// 	y = 0.4406 * safezoneH + safezoneY;
		// 	w = 0.086625 * safezoneW;
		// 	h = 0.022 * safezoneH;
		// };

		// class Roulette_BetAmountText: Life_RscText
		// {
		// 	idc = -1;
		// 	text = "Bet amount: $"; //--- ToDo: Localize;
		// 	x = 0.273125 * safezoneW + safezoneX;
		// 	y = 0.434 * safezoneH + safezoneY;
		// 	w = 0.45375 * safezoneW;
		// 	h = 0.033 * safezoneH;
		// };

		class Roulette_Button_RED: RscButton_ASYUI_BOTTOMBAR
		{
			idc = 7811;
			text = "Place Bet"; //--- ToDo: Localize;
			onButtonClick = "['placeBet', [0]] call life_fnc_roulette;";
			x = 0.273125 * safezoneW + safezoneX;
			y = 0.4736 * safezoneH + safezoneY;
			w = 0.134062 * safezoneW;
			h = 0.033 * safezoneH;
			colorBackground[] = {0.62,0,0,1};
			colorBackgroundActive[] = {0.478,0,0,1};
			colorFocused[] = {0.259,0.035,0.035,1};
			colorBackgroundDisabled[] = {0.259,0.035,0.035,1};
		};
		class Roulette_Button_GREEN: RscButton_ASYUI_BOTTOMBAR
		{
			idc = 7812;
			text = "Place Bet"; //--- ToDo: Localize;
			onButtonClick = "['placeBet', [1]] call life_fnc_roulette;";
			x = 0.432969 * safezoneW + safezoneX;
			y = 0.4736 * safezoneH + safezoneY;
			w = 0.134062 * safezoneW;
			h = 0.033 * safezoneH;
			colorBackground[] = {0.192,0.639,0.322,1};
			colorBackgroundActive[] =  {0.141,0.471,0.235,1};
			colorFocused[] =  {0.082,0.259,0.133,1};
			colorBackgroundDisabled[] = {0.082,0.259,0.133,1};
		};
		class Roulette_Button_BLACK: RscButton_ASYUI_BOTTOMBAR
		{
			idc = 7813;
			text = "Place Bet"; //--- ToDo: Localize;
			onButtonClick = "['placeBet', [2]] call life_fnc_roulette;";
			x = 0.592812 * safezoneW + safezoneX;
			y = 0.4736 * safezoneH + safezoneY;
			w = 0.134062 * safezoneW;
			h = 0.033 * safezoneH;
			colorBackground[] = {0,0,0,1};
			colorBackgroundActive[] =  {0.18,0.18,0.18,1};
			colorFocused[] =  {0.129,0.129,0.129,1};
			colorBackgroundDisabled[] = {0.129,0.129,0.129,1};
		};
		class Roulette_Red: RscStructuredText_ASYUI
		{
			idc = 7814;
			text = "RED"; //--- ToDo: Localize;
			x = 0.273125 * safezoneW + safezoneX;
			y = 0.4494 * safezoneH + safezoneY;
			w = 0.134062 * safezoneW;
			h = 0.022 * safezoneH;
			colorBackground[] = {0.62,0,0,1};
		};

		class Roulette_Green: RscStructuredText_ASYUI
		{
			idc = 7815;
			text = "GREEN"; //--- ToDo: Localize;
			x = 0.432969 * safezoneW + safezoneX;
			y = 0.4494 * safezoneH + safezoneY;
			w = 0.134062 * safezoneW;
			h = 0.022 * safezoneH;
			colorBackground[] = {0.192,0.639,0.322,1};
		};

		class Roulette_Black: RscStructuredText_ASYUI
		{
			idc = 7816;
			text = "BLACK"; //--- ToDo: Localize;
			x = 0.592812 * safezoneW + safezoneX;
			y = 0.4494 * safezoneH + safezoneY;
			w = 0.134062 * safezoneW;
			h = 0.022 * safezoneH;
			colorBackground[] = {0,0,0,1};
		};

		class Roulette_timer: RscStructuredText_ASYUI
		{
			idc = 7818;
			text = "10"; //--- ToDo: Localize;
			x = 0.3375;
			y = safeZoneY + safeZoneH - 0.27;
			w = 0.3375;
			h = 0.04;

			sizeEx = 0.09;

			class Attributes
			{
				align = "center";
			};
		};

		class Roulette_decText: RscStructuredText_ASYUI
		{
			idc = 7819;
			text = ""; //--- ToDo: Localize;
			x = 0.3375;
			y = safeZoneY + safeZoneH - 0.23;
			w = 0.3375;
			h = 0.04;

			class Attributes
			{
				align = "center";
			};
		};

		class Roulette_bet_list: Life_RscListBox
		{
			idc = 7821;
			sizeEx = 0.04;
			x = safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.165 * safezoneW;
			h = 0.143 * safezoneH;
		};

		class Roulette_BottomBar_text: RscStructuredText_ASYUI
		{
			idc = 7822;
			text = "Asylum - Roulette"; //--- ToDo: Localize;
			x = safezoneX;
			y = 0.967 * safezoneH + safezoneY;
			w = 0.345469 * safezoneW;
			h = 0.033 * safezoneH;
		};

		class Roulette_Line: life_RscPicture
		{
			idc = 7824;
			text = "";
			x = 0.474219 * safezoneW + safezoneX;
			y = 0.324 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};
	};
};
