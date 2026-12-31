/*
    casino_blackjack.hpp  (LooneyBin -- ALTIS BLACKJACK, phone app)  ASPECT-LOCKED 2:1 phone (pixelW/pixelH), safezone height.
    idd 930000. Controller core/casinoPhone/fn_blackJackPhone.sqf (idc scheme identical to the original).
    2026-07-06: phone locked to 2:1 pixels on any monitor (was safezoneW -> stretched wide on ultrawide).
    Rotated normal-phone bezel (phone_bj.paa) + full-rect felt (images\casino\felt.paa) + ALTIS BLACKJACK brand.
    Generated from scratchpad/gen_bj.py (hpp + HTML preview share one source).
*/
class Life_blackjack_menu {
    idd = 930000;
    name = "life_blackjack_menu";
    movingEnable = false;
    enableSimulation = true;
    onUnload = "if (missionNamespace getVariable ['ga_bjInGame', false]) then { [['quit',[]],'TON_fnc_blackJackPhoneSRV',2] spawn life_fnc_MP; }; ga_bjInGame = false;";

    class controlsBackground {
        class Dim: Life_RscText {
            idc = -1;
            x = safezoneX;
            y = safezoneY;
            w = safezoneW;
            h = safezoneH;
            colorBackground[] = {0,0,0,0.55};
        };
        class BJFelt: Life_RscPicture {
            idc = 930001;
            x = "safezoneX + 0.5*safezoneW + (-0.48818)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.46228)*37.6*pixelGrid*pixelH";
            w = "(0.97547)*77.4*pixelGrid*pixelW";
            h = "(0.92457)*37.6*pixelGrid*pixelH";
            colorText[] = {1,1,1,1};
            text = "images\casino\casino_felt.paa";
        };
        class PhoneFrame: Life_RscPicture {
            idc = -1;
            x = "safezoneX + 0.5*safezoneW + (-0.50000)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.50000)*37.6*pixelGrid*pixelH";
            w = "(1.00000)*77.4*pixelGrid*pixelW";
            h = "(1.00000)*37.6*pixelGrid*pixelH";
            colorText[] = {1,1,1,1};
            text = "images\phone_bj.paa";
        };
    };

    class controls {
        class Brand: Life_RscStructuredText {
            idc = -1;
            x = "safezoneX + 0.5*safezoneW + (-0.17877)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.44313)*37.6*pixelGrid*pixelH";
            w = "(0.35664)*77.4*pixelGrid*pixelW";
            h = "(0.07477)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            text = "<t size='1.15' shadow='1' font='PuristaBold' color='#e7c757'>BLACKJACK</t><br/><t size='0.62' color='#8fae97'>DEALER STANDS ON 17  ·  PAYS 3:2</t>";
        };
        class LobbyBtn: Life_CasinoBtn {
            idc = 930240;
            x = "safezoneX + 0.5*safezoneW + (-0.440)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.45339)*37.6*pixelGrid*pixelH";
            w = "(0.150)*77.4*pixelGrid*pixelW";
            h = "(0.06839)*37.6*pixelGrid*pixelH";
            sizeEx = "1.6*pixelGrid*pixelH";
            text = "Back";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.20,0.20,0.24,1};
            colorBackgroundActive[] = {0.30,0.30,0.36,1};
            colorFocused[] = {0.30,0.30,0.36,1};
        };
        class BankReadout: Life_RscStructuredText {
            idc = 930010;
            x = "safezoneX + 0.5*safezoneW + (-0.455)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.378)*37.6*pixelGrid*pixelH";
            w = "(0.28)*77.4*pixelGrid*pixelW";
            h = "(0.052)*37.6*pixelGrid*pixelH";
            class Attributes { align = "left"; };
            size = "1.8*pixelGrid*pixelH";
            text = "";
        };
        class BetReadout: Life_RscStructuredText {
            idc = 930011;
            x = "safezoneX + 0.5*safezoneW + (0.175)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.378)*37.6*pixelGrid*pixelH";
            w = "(0.28)*77.4*pixelGrid*pixelW";
            h = "(0.052)*37.6*pixelGrid*pixelH";
            class Attributes { align = "right"; };
            size = "1.8*pixelGrid*pixelH";
            text = "";
        };
        class DealerValue: Life_RscStructuredText {
            idc = 930020;
            x = "safezoneX + 0.5*safezoneW + (-0.05828)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.36016)*37.6*pixelGrid*pixelH";
            w = "(0.11567)*77.4*pixelGrid*pixelW";
            h = "(0.04103)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            size = "1.55*pixelGrid*pixelH";
            text = "";
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DealerCard1: Life_RscPictureKeepAspect {
            idc = 930021;
            x = "safezoneX + 0.5*safezoneW + (-0.07274)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.31457)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DealerCard2: Life_RscPictureKeepAspect {
            idc = 930022;
            x = "safezoneX + 0.5*safezoneW + (-0.00720)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.31457)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DealerCard3: Life_RscPictureKeepAspect {
            idc = 930023;
            x = "safezoneX + 0.5*safezoneW + (0.05835)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.31457)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DealerCard4: Life_RscPictureKeepAspect {
            idc = 930024;
            x = "safezoneX + 0.5*safezoneW + (0.12389)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.31457)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DealerCard5: Life_RscPictureKeepAspect {
            idc = 930025;
            x = "safezoneX + 0.5*safezoneW + (0.18944)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.31457)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DealerCard6: Life_RscPictureKeepAspect {
            idc = 930026;
            x = "safezoneX + 0.5*safezoneW + (0.25498)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.31457)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DealerCard7: Life_RscPictureKeepAspect {
            idc = 930027;
            x = "safezoneX + 0.5*safezoneW + (0.32053)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.31457)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class ResultBanner: Life_RscStructuredText {
            idc = 930012;
            x = "safezoneX + 0.5*safezoneW + (-0.19323)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.25200)*37.6*pixelGrid*pixelH";
            w = "(0.38556)*77.4*pixelGrid*pixelW";
            h = "(0.09000)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            size = "1.55*pixelGrid*pixelH";
            text = "";
            colorBackground[] = {0,0,0,0.6};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand0Panel: Life_RscText {
            idc = 930100;
            x = "safezoneX + 0.5*safezoneW + (-0.07033)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.07294)*37.6*pixelGrid*pixelH";
            w = "(0.14940)*77.4*pixelGrid*pixelW";
            h = "(0.34648)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand0Card1: Life_RscPictureKeepAspect {
            idc = 930101;
            x = "safezoneX + 0.5*safezoneW + (-0.07419)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand0Card2: Life_RscPictureKeepAspect {
            idc = 930102;
            x = "safezoneX + 0.5*safezoneW + (-0.00864)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand0Card3: Life_RscPictureKeepAspect {
            idc = 930103;
            x = "safezoneX + 0.5*safezoneW + (0.05690)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand0Card4: Life_RscPictureKeepAspect {
            idc = 930104;
            x = "safezoneX + 0.5*safezoneW + (0.12245)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand0Card5: Life_RscPictureKeepAspect {
            idc = 930105;
            x = "safezoneX + 0.5*safezoneW + (0.18799)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand0Value: Life_RscStructuredText {
            idc = 930110;
            x = "safezoneX + 0.5*safezoneW + (-0.07033)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.19600)*37.6*pixelGrid*pixelH";
            w = "(0.13495)*77.4*pixelGrid*pixelW";
            h = "(0.05000)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            size = "2.3*pixelGrid*pixelH";
            text = "";
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand1Panel: Life_RscText {
            idc = 930120;
            x = "safezoneX + 0.5*safezoneW + (0.06750)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.07294)*37.6*pixelGrid*pixelH";
            w = "(0.14940)*77.4*pixelGrid*pixelW";
            h = "(0.34648)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand1Card1: Life_RscPictureKeepAspect {
            idc = 930121;
            x = "safezoneX + 0.5*safezoneW + (0.06365)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand1Card2: Life_RscPictureKeepAspect {
            idc = 930122;
            x = "safezoneX + 0.5*safezoneW + (0.12919)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand1Card3: Life_RscPictureKeepAspect {
            idc = 930123;
            x = "safezoneX + 0.5*safezoneW + (0.19474)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand1Card4: Life_RscPictureKeepAspect {
            idc = 930124;
            x = "safezoneX + 0.5*safezoneW + (0.26028)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand1Card5: Life_RscPictureKeepAspect {
            idc = 930125;
            x = "safezoneX + 0.5*safezoneW + (0.32583)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand1Value: Life_RscStructuredText {
            idc = 930130;
            x = "safezoneX + 0.5*safezoneW + (0.06750)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.19600)*37.6*pixelGrid*pixelH";
            w = "(0.13495)*77.4*pixelGrid*pixelW";
            h = "(0.05000)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            size = "2.3*pixelGrid*pixelH";
            text = "";
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand2Panel: Life_RscText {
            idc = 930140;
            x = "safezoneX + 0.5*safezoneW + (0.20534)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.07294)*37.6*pixelGrid*pixelH";
            w = "(0.14940)*77.4*pixelGrid*pixelW";
            h = "(0.34648)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand2Card1: Life_RscPictureKeepAspect {
            idc = 930141;
            x = "safezoneX + 0.5*safezoneW + (0.20149)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand2Card2: Life_RscPictureKeepAspect {
            idc = 930142;
            x = "safezoneX + 0.5*safezoneW + (0.26703)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand2Card3: Life_RscPictureKeepAspect {
            idc = 930143;
            x = "safezoneX + 0.5*safezoneW + (0.33258)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand2Card4: Life_RscPictureKeepAspect {
            idc = 930144;
            x = "safezoneX + 0.5*safezoneW + (0.39812)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand2Card5: Life_RscPictureKeepAspect {
            idc = 930145;
            x = "safezoneX + 0.5*safezoneW + (0.46367)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand2Value: Life_RscStructuredText {
            idc = 930150;
            x = "safezoneX + 0.5*safezoneW + (0.20534)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.19600)*37.6*pixelGrid*pixelH";
            w = "(0.13495)*77.4*pixelGrid*pixelW";
            h = "(0.05000)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            size = "2.3*pixelGrid*pixelH";
            text = "";
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand3Panel: Life_RscText {
            idc = 930160;
            x = "safezoneX + 0.5*safezoneW + (0.34318)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.07294)*37.6*pixelGrid*pixelH";
            w = "(0.14940)*77.4*pixelGrid*pixelW";
            h = "(0.34648)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand3Card1: Life_RscPictureKeepAspect {
            idc = 930161;
            x = "safezoneX + 0.5*safezoneW + (0.33932)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand3Card2: Life_RscPictureKeepAspect {
            idc = 930162;
            x = "safezoneX + 0.5*safezoneW + (0.40487)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand3Card3: Life_RscPictureKeepAspect {
            idc = 930163;
            x = "safezoneX + 0.5*safezoneW + (0.47042)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand3Card4: Life_RscPictureKeepAspect {
            idc = 930164;
            x = "safezoneX + 0.5*safezoneW + (0.53596)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand3Card5: Life_RscPictureKeepAspect {
            idc = 930165;
            x = "safezoneX + 0.5*safezoneW + (0.60151)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.05471)*37.6*pixelGrid*pixelH";
            w = "(0.07711)*77.4*pixelGrid*pixelW";
            h = "(0.24619)*37.6*pixelGrid*pixelH";
            colorBackground[] = {0,0,0,0};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class Hand3Value: Life_RscStructuredText {
            idc = 930170;
            x = "safezoneX + 0.5*safezoneW + (0.34318)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.19600)*37.6*pixelGrid*pixelH";
            w = "(0.13495)*77.4*pixelGrid*pixelW";
            h = "(0.05000)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            size = "2.3*pixelGrid*pixelH";
            text = "";
            onLoad = "(_this select 0) ctrlShow false";
        };
        class BetSelected: Life_RscStructuredText {
            idc = 930206;
            x = "safezoneX + 0.5*safezoneW + (-0.28962)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (-0.09118)*37.6*pixelGrid*pixelH";
            w = "(0.57834)*77.4*pixelGrid*pixelW";
            h = "(0.12765)*37.6*pixelGrid*pixelH";
            class Attributes { align = "center"; };
            text = "";
            size = "2.6*pixelGrid*pixelH";
            shadow = 2;
        };
        class Chip0: Life_CasinoBtn {
            idc = 930200;
            x = "safezoneX + 0.5*safezoneW + (-0.46312)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.26898)*37.6*pixelGrid*pixelH";
            w = "(0.13890)*77.4*pixelGrid*pixelW";
            h = "(0.06839)*37.6*pixelGrid*pixelH";
            sizeEx = "1.3*pixelGrid*pixelH";
            text = "$5K";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.15,0.22,0.35,1};
            colorBackgroundActive[] = {0.24,0.34,0.52,1};
            colorFocused[] = {0.24,0.34,0.52,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
        };
        class Chip1: Life_CasinoBtn {
            idc = 930201;
            x = "safezoneX + 0.5*safezoneW + (-0.30622)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.26898)*37.6*pixelGrid*pixelH";
            w = "(0.13890)*77.4*pixelGrid*pixelW";
            h = "(0.06839)*37.6*pixelGrid*pixelH";
            sizeEx = "1.3*pixelGrid*pixelH";
            text = "$10K";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.15,0.22,0.35,1};
            colorBackgroundActive[] = {0.24,0.34,0.52,1};
            colorFocused[] = {0.24,0.34,0.52,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
        };
        class Chip2: Life_CasinoBtn {
            idc = 930202;
            x = "safezoneX + 0.5*safezoneW + (-0.14932)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.26898)*37.6*pixelGrid*pixelH";
            w = "(0.13890)*77.4*pixelGrid*pixelW";
            h = "(0.06839)*37.6*pixelGrid*pixelH";
            sizeEx = "1.3*pixelGrid*pixelH";
            text = "$25K";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.15,0.22,0.35,1};
            colorBackgroundActive[] = {0.24,0.34,0.52,1};
            colorFocused[] = {0.24,0.34,0.52,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
        };
        class Chip3: Life_CasinoBtn {
            idc = 930203;
            x = "safezoneX + 0.5*safezoneW + (0.00758)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.26898)*37.6*pixelGrid*pixelH";
            w = "(0.13890)*77.4*pixelGrid*pixelW";
            h = "(0.06839)*37.6*pixelGrid*pixelH";
            sizeEx = "1.3*pixelGrid*pixelH";
            text = "$50K";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.15,0.22,0.35,1};
            colorBackgroundActive[] = {0.24,0.34,0.52,1};
            colorFocused[] = {0.24,0.34,0.52,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
        };
        class Chip4: Life_CasinoBtn {
            idc = 930204;
            x = "safezoneX + 0.5*safezoneW + (0.16448)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.26898)*37.6*pixelGrid*pixelH";
            w = "(0.13890)*77.4*pixelGrid*pixelW";
            h = "(0.06839)*37.6*pixelGrid*pixelH";
            sizeEx = "1.3*pixelGrid*pixelH";
            text = "$100K";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.15,0.22,0.35,1};
            colorBackgroundActive[] = {0.24,0.34,0.52,1};
            colorFocused[] = {0.24,0.34,0.52,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
        };
        class Chip5: Life_CasinoBtn {
            idc = 930205;
            x = "safezoneX + 0.5*safezoneW + (0.32138)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.26898)*37.6*pixelGrid*pixelH";
            w = "(0.13890)*77.4*pixelGrid*pixelW";
            h = "(0.06839)*37.6*pixelGrid*pixelH";
            sizeEx = "1.3*pixelGrid*pixelH";
            text = "$250K";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.15,0.22,0.35,1};
            colorBackgroundActive[] = {0.24,0.34,0.52,1};
            colorFocused[] = {0.24,0.34,0.52,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
        };
        class DealButton: Life_CasinoBtn {
            idc = 930210;
            x = "safezoneX + 0.5*safezoneW + (-0.46312)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.35104)*37.6*pixelGrid*pixelH";
            w = "(0.92534)*77.4*pixelGrid*pixelW";
            h = "(0.06565)*37.6*pixelGrid*pixelH";
            sizeEx = "1.7*pixelGrid*pixelH";
            text = "DEAL";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.192,0.639,0.322,1};
            colorBackgroundActive[] = {0.24,0.76,0.40,1};
            colorFocused[] = {0.24,0.76,0.40,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
        };
        class HitButton: Life_CasinoBtn {
            idc = 930220;
            x = "safezoneX + 0.5*safezoneW + (-0.46312)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.35104)*37.6*pixelGrid*pixelH";
            w = "(0.22266)*77.4*pixelGrid*pixelW";
            h = "(0.06565)*37.6*pixelGrid*pixelH";
            sizeEx = "1.7*pixelGrid*pixelH";
            text = "HIT";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.192,0.639,0.322,1};
            colorBackgroundActive[] = {0.272,0.739,0.42200000000000004,1};
            colorFocused[] = {0.272,0.739,0.42200000000000004,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class StandButton: Life_CasinoBtn {
            idc = 930221;
            x = "safezoneX + 0.5*safezoneW + (-0.22889)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.35104)*37.6*pixelGrid*pixelH";
            w = "(0.22266)*77.4*pixelGrid*pixelW";
            h = "(0.06565)*37.6*pixelGrid*pixelH";
            sizeEx = "1.7*pixelGrid*pixelH";
            text = "STAND";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.549,0.067,0.067,1};
            colorBackgroundActive[] = {0.629,0.167,0.167,1};
            colorFocused[] = {0.629,0.167,0.167,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class DoubleButton: Life_CasinoBtn {
            idc = 930222;
            x = "safezoneX + 0.5*safezoneW + (0.00533)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.35104)*37.6*pixelGrid*pixelH";
            w = "(0.22266)*77.4*pixelGrid*pixelW";
            h = "(0.06565)*37.6*pixelGrid*pixelH";
            sizeEx = "1.7*pixelGrid*pixelH";
            text = "DOUBLE";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.192,0.47,0.639,1};
            colorBackgroundActive[] = {0.272,0.57,0.739,1};
            colorFocused[] = {0.272,0.57,0.739,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class SplitButton: Life_CasinoBtn {
            idc = 930223;
            x = "safezoneX + 0.5*safezoneW + (0.23956)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.35104)*37.6*pixelGrid*pixelH";
            w = "(0.22266)*77.4*pixelGrid*pixelW";
            h = "(0.06565)*37.6*pixelGrid*pixelH";
            sizeEx = "1.7*pixelGrid*pixelH";
            text = "SPLIT";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.72,0.55,0.15,1};
            colorBackgroundActive[] = {0.7999999999999999,0.65,0.25,1};
            colorFocused[] = {0.7999999999999999,0.65,0.25,1};
            colorBackgroundDisabled[] = {0.10,0.10,0.10,0.7};
            onLoad = "(_this select 0) ctrlShow false";
        };
        class PlayAgainButton: Life_CasinoBtn {
            idc = 930230;
            x = "safezoneX + 0.5*safezoneW + (-0.28962)*77.4*pixelGrid*pixelW";
            y = "safezoneY + 0.5*safezoneH + (0.35104)*37.6*pixelGrid*pixelH";
            w = "(0.57834)*77.4*pixelGrid*pixelW";
            h = "(0.06565)*37.6*pixelGrid*pixelH";
            sizeEx = "1.7*pixelGrid*pixelH";
            text = "DEAL AGAIN";
            colorText[] = {1,1,1,1};
            colorBackground[] = {0.192,0.639,0.322,1};
            colorBackgroundActive[] = {0.24,0.76,0.40,1};
            colorFocused[] = {0.24,0.76,0.40,1};
            onLoad = "(_this select 0) ctrlShow false";
        };
    };
};
