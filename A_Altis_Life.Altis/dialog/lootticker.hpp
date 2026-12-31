class lootticker_menu {
	idd = 12200;
	name = "lootticker_menu";
	movingEnable = false;
	enableSimulation = true;

	class controlsBackground {
		class MainBackground:Life_RscText {
			colorBackground[] = {0, 0, 0, 0.7};
			idc = -1;
			x = 0.278281 * safezoneW + safezoneX;
			y = 0.434 * safezoneH + safezoneY;
			w = 0.443438 * safezoneW;
			h = 0.154 * safezoneH;
		};
	};

	class controls {
		class LootItem1: Life_RscPicture
		{
			idc = 12201;
			text = "";
			x = 0.288594 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};
		
		class LootItem2: Life_RscPicture
		{
			idc = 12202;
			text = "";
			x = 0.350469 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};

		class LootItem3: Life_RscPicture
		{
			idc = 12203;
			text = "";
			x = 0.412344 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};

		class LootItem4: Life_RscPicture
		{
			idc = 12204;
			text = "";
			x = 0.474219 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};

		class LootItem5: Life_RscPicture
		{
			idc = 12205;
			text = "";
			x = 0.536094 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};

		class LootItem6: Life_RscPicture
		{
			idc = 12206;
			text = "";
			x = 0.597969 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};


		class LootItem7: Life_RscPicture
		{
			idc = 12207;
			text = "";
			x = 0.659844 * safezoneW + safezoneX;
			y = 0.456 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.088 * safezoneH;
		};

		class LootItemText1: Life_RscStructuredText
		{
			idc = 12208;

			x = 0.288594 * safezoneW + safezoneX;
			y = 0.5506 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.044 * safezoneH;
		};

		class LootItemText2: Life_RscStructuredText
		{
			idc = 12209;

			x = 0.350469 * safezoneW + safezoneX;
			y = 0.5506 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.044 * safezoneH;
		};

		class LootItemText3: Life_RscStructuredText
		{
			idc = 12210;

			x = 0.412344 * safezoneW + safezoneX;
			y = 0.5506 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.044 * safezoneH;
		};

		class LootItemText4: Life_RscStructuredText
		{
			idc = 12211;

			x = 0.474219 * safezoneW + safezoneX;
			y = 0.5506 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.044 * safezoneH;
		};

		class LootItemText5: Life_RscStructuredText
		{
			idc = 12212;

			x = 0.536094 * safezoneW + safezoneX;
			y = 0.5506 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.044 * safezoneH;
		};

		class LootItemText6: Life_RscStructuredText
		{
			idc = 12213;

			x = 0.597969 * safezoneW + safezoneX;
			y = 0.5506 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.044 * safezoneH;
		};

		class LootItemText7: Life_RscStructuredText
		{
			idc = 12214;

			x = 0.659844 * safezoneW + safezoneX;
			y = 0.5506 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.044 * safezoneH;
		};
		/*
		class LootLine: Life_RscPicture
		{
			idc = 12215;
			text = "";
			x = 0.474219 * safezoneW + safezoneX;
			y = 0.445 * safezoneH + safezoneY;
			w = 0.0515625 * safezoneW;
			h = 0.11 * safezoneH;
		};
		*/
		
		class LootLine: Life_RscPicture
		{
			idc = 12215;
			text = "";
			x = 0.463906 * safezoneW + safezoneX;
			y = 0.445 * safezoneH + safezoneY;
			w = 0.0773437 * safezoneW;
			h = 0.132 * safezoneH;
		};
	};
};

