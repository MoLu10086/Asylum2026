class ga_playerHUD {
  idd = 23000;
  movingEnable = 0;
  fadein = 0;
  duration = 99999999999999999999999999999999999999999999;
  fadeout = 0;
  name = "ga_playerHUD";
  onLoad = "uiNamespace setVariable ['ga_playerHUD',_this select 0]";
  objects[] = {};

  class controlsBackground {};

  class controls {
    class hudnorevive: Life_RscStructuredText {
      idc = 23524;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudhead: Life_RscStructuredText {
      idc = 23525;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudwater: Life_RscStructuredText {
      idc = 23526;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudfood: Life_RscStructuredText {
      idc = 23527;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudenergy: Life_RscStructuredText {
      idc = 23528;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudwanted: Life_RscStructuredText {
      idc = 23529;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudbountylist: Life_RscStructuredText {
      idc = 23530;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class huddowned: Life_RscStructuredText {
      idc = 23531;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudrestrained: Life_RscStructuredText {
      idc = 23532;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudgroup: Life_RscStructuredText {
      idc = 23533;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudgrouprowtwo: Life_RscStructuredText {
      idc = 23534;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudcarryweight: Life_RscStructuredText {
      idc = 23535;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
    class hudparole: Life_RscStructuredText {
      idc = 23536;
      x = 0;
      y = 1;
      w = 1;
      h = 0.04;
      colorBackground[] = {0,0,0,0};
      colorText[] = {1,1,1,0.8};
      text = "";
      sizeEx = 0.03;
      class Attributes {
        font = "PuristaSemibold";
        color = "#FFFFFF";
        shadow = true;
        shadowColor = "#000000";
        size = "1";
      };
    };
  };
};
