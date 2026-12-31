class atmV2Menu {
    idd = 2700;
    name= "atmV2Menu";
    movingEnable = false;
    enableSimulation = true;

    class controlsBackground {
        class Life_RscTitleBackground: Life_RscText {
            colorBackground[] = {0.4, 0.05, 0.05, 0.7};
            idc = -1;
            x = 0.35;
            y = 0.2;
            w = 0.3;
            h = (1 / 25);
        };

        class MainBackground: Life_RscText {
            colorBackground[] = {0, 0, 0, 0.7};
            idc = -1;
            x = 0.35;
            y = 0.2 + (11 / 250);
            w = 0.3;
            // Grown by two button rows to seat the Money Sink buttons, footer moved down to match
            h = 0.704 - (22 / 250);
        };
    };

    class controls {
        class CashTitle: Life_RscStructuredText {
            idc = 2701;
            text = "";
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            x = 0.39;
            y = 0.26;
            w = 0.3;
            h = 0.14;
        };

        class Title: Life_RscTitle {
            colorBackground[] = {0, 0, 0, 0};
            idc = -1;
            text = "Asylum Personal Bank";
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            style = 2;
            x = 0.35;
            y = 0.2;
            w = 0.3;
            h = (1 / 25);
        };

        class WithdrawButton: life_RscButtonMenu {
            idc = 2706;
            text = "Withdraw";
            colorBackground[] = {0.5, 0, 0, 0.5};
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0; (_this select 0) ctrlEnable false";
            onButtonClick = "[] call life_fnc_bankWithdraw;";
            x = 0.4;
            y = 0.46;
            w = 0.2;
            h = (1 / 25);
        };

        class DepositButton: life_RscButtonMenu    {
            idc = 2707;
            text = "Deposit";
            colorBackground[] = {0.5, 0, 0, 0.5};
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0; (_this select 0) ctrlEnable false";
            onButtonClick = "[false] call life_fnc_bankDeposit;";
            x = 0.4;
            y = 0.512;
            w = 0.2;
            h = (1 / 25);
        };

        class DepositAllButton: life_RscButtonMenu {
            idc = 2708;
            text = "Deposit All";
            colorBackground[] = {0.5, 0, 0, 0.5};
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0; (_this select 0) ctrlEnable false";
            onButtonClick = "[true] call life_fnc_bankDeposit;";
            x = 0.4;
            y = 0.563;
            w = 0.2;
            h = (1 / 25);
        };

        class moneyEdit: Life_RscEdit {
            idc = 2702;
            text = "0";
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            sizeEx = 0.030;
            x = 0.4;
            y = 0.41;
            w = 0.2;
            h = 0.03;
        };

        class PlayerList: Life_RscCombo {
            idc = 2703;
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            x = 0.4;
            y = 0.61;
            w = 0.2;
            h = 0.03;
        };

        class TransferButton: life_RscButtonMenu {
            idc = 2705;
            text = "Transfer";
            colorBackground[] = {0.5, 0, 0, 0.5};
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            onButtonClick = "[] spawn life_fnc_bankTransfer; ctrlEnable [2705,false];";
            x = 0.4;
            y = 0.65;
            w = 0.2;
            h = (1 / 25);
        };

        class CardButton: life_RscButtonMenu {
            idc = 2710;
            text = "Debit Card (free)";
            colorBackground[] = {0.5, 0, 0, 0.5};
            onButtonClick = "[] call life_fnc_bankDebit;";
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            x = 0.4;
            y = 0.702;
            w = 0.2;
            h = (1 / 25);

            class Attributes {
                size = "0.9";
            };
        };

        // Money Sink buttons PARKED until the idea is fleshed out - see fn_moneySinkCfg.
//        class MoneySinkButton: life_RscButtonMenu {
//            idc = 2712;
//            text = "Money Sink (0)";
//            colorBackground[] = {0.5, 0, 0, 0.5};
//            onButtonClick = "[] spawn life_fnc_moneySinkBuy;";
//            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
//            x = 0.4;
//            y = 0.754;
//            w = 0.2;
//            h = (1 / 25);

//            class Attributes {
//                size = "0.9";
//            };
//        };

//        class MoneySinkTiersButton: life_RscButtonMenu {
//            idc = 2713;
//            text = "View All Tiers";
//            colorBackground[] = {0.5, 0, 0, 0.5};
//            onButtonClick = "[] spawn life_fnc_moneySinkTiers;";
//            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
//            x = 0.4;
//            y = 0.806;
//            w = 0.2;
//            h = (1 / 25);

//            class Attributes {
//                size = "0.9";
//            };
//        };

        class CloseButtonKey: Life_RscButtonMenu {
            idc = -1;
            text = "Close";
            onLoad = "(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
            onButtonClick = "closeDialog 0;";
            x = 0.35;
            y = 0.904 - (1 / 25);
            w = 0.145;
            h = (1 / 25);
        };

        class screenSwapGang: Life_RscButtonMenu {
            idc = 2711;
            text = "Gang Bank";
            onLoad = "(_this select 0) ctrlShow (playerSide isEqualTo civilian); (_this select 0) ctrlCommit 0;";
            onButtonClick = "ctrlEnable [2711,false]; closeDialog 0; [] spawn {uiSleep 0.01; [] call life_fnc_gangAtmMenu;};";
            x = 0.5;
            y = 0.904 - (1 / 25);
            w = 0.15;
            h = (1 / 25);
        };
    };
};
