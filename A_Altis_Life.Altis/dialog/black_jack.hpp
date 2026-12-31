class life_blackjack {
	idd = 7700;
	name = "life_blackjack";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class blackjack_betback: RscText_ASYUI
		{
			idc = 7720;
			x = safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.165 * safezoneW;
			h = 0.242 * safezoneH;
			colorBackground[] = {0,0,0,0.70};
		};
		
		class blackjack_choiceback: RscText_ASYUI
		{
			idc = 7721;
			x = 0.355625 * safezoneW + safezoneX;
			y = 0.8388 * safezoneH + safezoneY;
			w = 0.293906 * safezoneW;
			h = 0.11 * safezoneH;
			colorBackground[] = {0,0,0,0.70};
		};

		class blackjack_onlytimerback: RscText_ASYUI
		{
			idc = 7722;
			x = 0.4175 * safezoneW + safezoneX;
			y = 0.8388 * safezoneH + safezoneY;
			w = 0.170156 * safezoneW;
			h = 0.066 * safezoneH;
			colorBackground[] = {0,0,0,0.70};
		};

		class blackjack_BottomBar: RscText_ASYUI //STICKY 
		{
			idc = -1;
			x = safezoneX;
			y = safezoneH + safezoneY - (0.044 * safezoneH);
			w = safezoneW;
			h = 0.044 * safezoneH;
			colorBackground[] = {0,0,0,0.85};
		};
	};

	class controls {
		class blackjack_hit: RscButton_ASYUI_BOTTOMBAR //STICKY 
		{
			idc = 7701;
			text = "HIT";
			onButtonClick = "['sendChoice', ['hit']] call life_fnc_blackJack;";
			x = 0.3375;
			y = safeZoneY + safeZoneH - 0.17;
			w = 0.1625;
			h = 0.06;
			colorBackground[] = {0.192,0.639,0.322,1};
			colorBackgroundActive[] =  {0.141,0.471,0.235,1};
			colorFocused[] =  {0.082,0.259,0.133,1};
			colorBackgroundDisabled[] = {0.082,0.259,0.133,1};
		};

		class blackjack_stand: RscButton_ASYUI_BOTTOMBAR //STICKY 
		{
			idc = 7702;
			text = "STAND";
			onButtonClick = "['sendChoice', ['stand']] call life_fnc_blackJack;";
			x = 0.5125;
			y = safeZoneY + safeZoneH - 0.17;
			w = 0.1625;
			h = 0.06;
			colorBackground[] = {0.549,0.067,0.067,1};
			colorBackgroundActive[] = {0.478,0,0,1};
			colorFocused[] = {0.259,0.035,0.035,1};
			colorBackgroundDisabled[] = {0.259,0.035,0.035,1};
		};

		class blackjack_double: RscButton_ASYUI_BOTTOMBAR //STICKY 
		{
			idc = 7703;
			text = "DOUBLE";
			onButtonClick = "['sendChoice', ['double']] call life_fnc_blackJack;";
			x = 0.1625;
			y = safeZoneY + safeZoneH - 0.17;
			w = 0.1625;
			h = 0.06;
			colorBackground[] = {0.192,0.639,0.322,1};
			colorBackgroundActive[] =  {0.141,0.471,0.235,1};
			colorFocused[] =  {0.082,0.259,0.133,1};
			colorBackgroundDisabled[] = {0.082,0.259,0.133,1};
		};

		class blackjack_split: RscButton_ASYUI_BOTTOMBAR //STICKY 
		{
			idc = 7704;
			text = "SPLIT";
			onButtonClick = "['sendChoice', ['split']] call life_fnc_blackJack;";
			x = 0.6875;
			y = safeZoneY + safeZoneH - 0.17;
			w = 0.1625;
			h = 0.06;
			colorBackground[] = {0.192,0.639,0.322,1};
			colorBackgroundActive[] =  {0.141,0.471,0.235,1};
			colorFocused[] =  {0.082,0.259,0.133,1};
			colorBackgroundDisabled[] = {0.082,0.259,0.133,1};
		};

		class blackjack_timer: RscStructuredText_ASYUI
		{
			idc = 7705;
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
		class blackjack_decText: RscStructuredText_ASYUI
		{
			idc = 7706;
			text = "Make your decision"; //--- ToDo: Localize;
			x = 0.3375;
			y = safeZoneY + safeZoneH - 0.23;
			w = 0.3375;
			h = 0.04;

			class Attributes
			{
				align = "center";
			};
		};

		class blackjack_bet_list: Life_RscListBox
		{
			idc = 7707;
			sizeEx = 0.04;
			x = safezoneX;
			y = 0.346 * safezoneH + safezoneY;
			w = 0.165 * safezoneW;
			h = 0.22 * safezoneH;
		};

		class blackjack_bet_button: RscButton_ASYUI_BOTTOMBAR //STICKY 
		{
			idc = 7708;
			onButtonClick = "['placeBet'] call life_fnc_blackJack;";
			colorBackgroundActive[] = {0.141,0.471,0.235,1};
			colorFocused[] = {0.082,0.259,0.133,1};
			colorBackgroundDisabled[] = {0.082,0.259,0.133,1};

			text = "BET"; //--- ToDo: Localize;
			x = safezoneX;
			y = 0.566 * safezoneH + safezoneY;
			w = 0.165 * safezoneW;
			h = 0.044 * safezoneH;
			colorBackground[] = {0.192,0.639,0.322,1};
		};

		class blackjack_ExitButton: RscButton_ASYUI_BOTTOMBAR //STICKY 
		{
			idc = 7709;
			text = "EXIT TABLE";
			onButtonClick = "['exitGame'] call life_fnc_blackJack;";
			x = safezoneW + safezoneX - (0.139219 * safezoneW);
			y = safezoneH + safezoneY - (0.044 * safezoneH);
			w = 0.139219 * safezoneW;
			h = 0.044 * safezoneH;
			colorBackground[] = {0.549,0.067,0.067,1};
			colorBackgroundActive[] = {0.478,0,0,1};
			colorFocused[] = {0.259,0.035,0.035,1};
			colorBackgroundDisabled[] = {0.259,0.035,0.035,1};
		};

		class blackjack_BottomBar_text: RscStructuredText_ASYUI
		{
			idc = 7710;
			text = "Asylum - Blackjack"; //--- ToDo: Localize;
			x = safezoneX;
			y = 0.967 * safezoneH + safezoneY;
			w = 0.345469 * safezoneW;
			h = 0.033 * safezoneH;
		};

		// players

		class blackjack_player1: RscStructuredText_ASYUI
		{
			idc = 7711;
			text = "---"; //--- ToDo: Localize;
			x = 0.9675;
			y = 0.804;
			w = 0.175;
			h = 0.08;
			class Attributes
			{
				align = "center";
			};
		};

		class blackjack_player2: RscStructuredText_ASYUI
		{
			idc = 7712;
			text = "---"; //--- ToDo: Localize;
			x = 0.6925;
			y = 0.868;
			w = 0.175;
			h = 0.08;

			class Attributes
			{
				align = "center";
			};
		};

		class blackjack_player3: RscStructuredText_ASYUI
		{
			idc = 7713;
			text = "---"; //--- ToDo: Localize;
			x = 0.4125;
			y = 0.9;
			w = 0.175;
			h = 0.08;

			class Attributes
			{
				align = "center";
			};
		};
	
		class blackjack_player4: RscStructuredText_ASYUI
		{
			idc = 7714;
			text = "---"; //--- ToDo: Localize;
			x = 0.1325;
			y = 0.868;
			w = 0.175;
			h = 0.08;
			class Attributes
			{
				align = "center";
			};
		};

		class blackjack_player5: RscStructuredText_ASYUI
		{
			idc = 7715;
			text = "---"; //--- ToDo: Localize;
			x = -0.1425;
			y = 0.804;
			w = 0.175;
			h = 0.08;

			class Attributes
			{
				align = "center";
			};
		};

		class blackjack_dealer: RscStructuredText_ASYUI
		{
			idc = 7716;

			text = ""; //--- ToDo: Localize;
			x = 0.463906 * safezoneW + safezoneX;
			y = 0.22;
			w = 0.0721875 * safezoneW;
			h = 0.044 * safezoneH;

			class Attributes
			{
				align = "center";
			};
		};
	};
};