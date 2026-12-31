class facetimeUI {
  idd = 531200;
  movingEnable = 0;
  fadein = 0;
  duration = 99999999999999999999999999999999999999999999;
  fadeout = 0;
  name = "ga_facetimeUI";
  onLoad = "uiNamespace setVariable ['ga_facetimeUI',_this select 0]";
  objects[] = {};

  class controlsBackground {

    class PhoneWallpaper: Life_RscPictureKeepAspect
		{
			idc = 90300;
			onLoad = "(_this select 0 ) ctrlSetText ('images\wallpapers\' + ((life_wallpapers select (life_wallpapers findIf {(_x select 0) isEqualTo life_wallpaper})) select 1))";

		  x = ((safeZoneW - (0.32 * safeZoneW)) / 1.1 + safeZoneX);
      y = ((safeZoneH - (0.6 * safeZoneH)) / 0.6 + safeZoneY);
      w = 0.32 * safeZoneW;
      h = 0.6 * safeZoneH;
			colorBackground[] = {0,0,0,0};
		};

		class PhoneFrame: Life_RscPictureKeepAspect
		{
			idc = -1;

			text = "images\phone.paa"; //--- ToDo: Localize;
		  x = ((safeZoneW - (0.32 * safeZoneW)) / 1.1 + safeZoneX);
      y = ((safeZoneH - (0.6 * safeZoneH)) / 0.6 + safeZoneY);
      w = 0.32 * safeZoneW;
      h = 0.6 * safeZoneH;
			colorBackground[] = {0,0,0,0};
		};

    class MessageTitle: Life_RscStructuredText
		{
			idc = 9504;

			text = "<t size='0.90' align='center'>FaceTime</t>"; //--- ToDo: Localize;
		  x = ((safeZoneW - (0.142 * safeZoneW)) / 1.213 + safeZoneX);
      y = ((safeZoneH - (0.5 * safeZoneH)) / 0.725 + safeZoneY);
      w = 0.14165 * safeZoneW;
      h = 0.1 * safeZoneH;
			colorBackground[] = {0,0,0,0.2};
		};
  };

  class controls {

    class pipFeed: Life_RscPictureKeepAspect{
      idc = 53121;
		  x = ((safeZoneW - (0.142 * safeZoneW)) / 1.213 + safeZoneX);
      y = ((safeZoneH - (0.5 * safeZoneH)) / 0.95 + safeZoneY);
      w = 0.14165 * safeZoneW;
      h = 0.7 * safeZoneH;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,1};
      text = "#(argb,256,256,1)r2t(facetimecamera,1.0)";
      sizeEx = 0.03;
    };

    class pipFeedReplay: Life_RscPictureKeepAspect{
      idc = 53122;
		  x = ((safeZoneW - (0.05 * safeZoneW)) / 1.2 + safeZoneX);
      y = ((safeZoneH - (0.13 * safeZoneH)) / 1.15 + safeZoneY);
      w = 0.05 * safeZoneW;
      h = 0.13 * safeZoneH;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,1};
      text = "#(argb,256,256,1)r2t(facetimecamerareplay,1.0)";
      sizeEx = 0.03;
    };
  };
};
