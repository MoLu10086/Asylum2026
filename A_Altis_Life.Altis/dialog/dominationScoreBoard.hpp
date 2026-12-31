class dominationScoreBoard {
    idd = 386000;
    name = "dominationScoreBoard";
    movingEnable = false;
    enableSimulation = true;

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
            x = -0.08975;
        	y = 0.042;
        	w = 1.1775;
        	h = 0.95818;
            colorBackground[]={0,0,0,0.7};
        };

        class TitleText: Life_RscTitle {
          idc = -1;
          sizeEx = 0.038;
          onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
          text = "Asylum Domination Overview"; //--- ToDo: Localize;
          x = -0.08975;
          y = -0.0012;
          w = 1.1775;
          h = 0.0387205;
          colorText[]={0.95,0.95,0.95,1};
          colorBackground[]={0.4,0,0,0.7};
        };

        class MainItemListGroup: Life_RscControlsGroupNoScrollbars {
            idc = 386001;
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            x = -0.0825;
        	y = 0.0504;
        	w = 1.15949;
        	h = 0.940296;
            class controls {

                class MainItemListBackground: Life_RscText {
                    idc = 1003;
                    text = "";
                    onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
                    x = 0;
                    y = 0.05;
                    w = 1.15949;
                	h = 0.940296;

                    colorBackground[]={0,0,0,0.5};
                };

                class MainItemList: Life_RscListNBox {
                    idc = 1000;
                    onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
                    sizeEx = 0.028;
                    colorSelectBackground[]={0.95,0.95,0.95,0.4};
                    colorSelectBackground2[]={0.95,0.95,0.95,0.4};
                    rowHeight = 0.06;
                    x = 0;
                    y = 0.05;
                    w = 1.15949;
                	h = 0.940296;

                };
            };
        };
    };
};
