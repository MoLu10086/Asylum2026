class life_virtual_shop {

	idd = 39500;
	name = "life_virtual_shop";
	movingEnable = false;
	enableSimulation = true;
	location = "fadeOnly";

	class controls {
		class MissingBlankControl: Life_RscText {

			idc = -1;
			text = "";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0;
			y = 0;
			w = 0;
			h = 0;
		};

		class MainBackground: Life_RscText {

			idc = -1;
			text = "";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0.27475;
			y = 0.136;
			w = 0.492763;
			h = 0.77;

			colorBackground[] = {0,0,0,0.7};
		};

		class TitleText: Life_RscTitle {

			idc = 39501;
			sizeEx = 0.038;
			text = "General Market";
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0.27475;
			y = 0.0932;
			w = 0.492763;
			h = 0.0379908;

			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.4,0,0,0.7};
		};

		class ExitButton: LifeRscExitButton {
			x = 0.735;
			y = 0.0932;
			w = 0.0299982;
			h = 0.0379908;
		};

		class MainItemListTitleText: Life_RscTitle {

			idc = 39502;
			style = 2;
			sizeEx = 0.038;
			text = "Shop Inventory"; //--- ToDo: Localize;
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0.27975;
			y = 0.1464;
			w = 0.482627;
			h = 0.0379908;

			colorText[] = {0.95,0.95,0.95,1};
			colorBackground[] = {0.4,0,0,0.7};
		};

		class MainItemListGroup: Life_RscControlsGroupNoScrollbars {

			idc = 39503;
			onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

			x = 0.285;
			y = 0.198;
			w = 0.467627;
			h = 0.6965 + 0.1;

			class controls {

				class MainItemListBackground: Life_RscText {

					idc = 1003;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0;
					y = 0.05;
					w = 0.467627;
					h = 0.601;

					colorBackground[] = {0,0,0,0.5};
				};

				class MainItemList: Life_RscListNBox {

					idc = 1000;
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
					default = 1;

					sizeEx = 0.028;
					colorSelectBackground[] = {0.95, 0.95, 0.95, 0.4};
					colorSelectBackground2[] = {0.95, 0.95, 0.95, 0.4};
					rowHeight = 0.05;
					period = 0;

					x = 0;
					y = 0.05;
					w = 0.467627;
					h = 0.601;
				};

				class MainItemListButtonPaddingLeft: Life_RscButtonMenu {

					idc = 1005;
					text = "BUY";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0;
					y = 0.656;
					w = 0.11375;
					h = 0.04;

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorBackground[] = {0,0,0,0.5};
				};

				class MainItemListButton: Life_RscEdit {

					idc = 1004;
					text = "";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0.118;
					y = 0.656;
					w = 0.2395;
					h = 0.04;

					colorText[] = {1,1,1,1};
					colorBackground[] = {0,0,0,0.8};
				};

				class MainItemListButtonPaddingRight: Life_RscButtonMenu {

					idc = 1006;
					text = "SELL";
					onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";

					x = 0.36125;
					y = 0.656;
					w = 0.11375;
					h = 0.04;

					class Attributes {
						font = "PuristaLight";
						color = "#E5E5E5";
						align = "center";
						shadow = "false";
					};

					colorBackground[] = {0,0,0,0.5};
				};
			};
		};
	};
};
