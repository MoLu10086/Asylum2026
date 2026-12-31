class CfgHouseUpgrades {
	class 250k_upgrades {
		physicalStorage[] = { 500,  1000,  2000,  2500,  3000 };
		physicalCost[]    = { 5000, 25000, 50000, 100000, 150000 };
		virtualStorage[]  = { 500,  1500,  3000,  4500 };
		virtualCost[]     = { 5000, 15000, 30000, 45000 };
	};

	class 150k_upgrades {
		physicalStorage[] = { 500,  750,   1500,  2000,  2500 };
		physicalCost[]    = { 5000, 20000, 50000, 75000, 100000 };
		virtualStorage[]  = { 500,  1500,  3000,  4500 };
		virtualCost[]     = { 5000, 15000, 30000, 45000 };
	};

	class 100k_upgrades {
		physicalStorage[] = { 500,  750,   1000,  1250 };
		physicalCost[]    = { 5000, 20000, 30000, 40000 };
		virtualStorage[]  = { 500,  1000,  2000,  3000 };
		virtualCost[]     = { 5000, 10000, 20000, 30000 };
	};

	class 50k_upgrades {
		physicalStorage[] = { 300,  500,   750,   1000 };
		physicalCost[]    = { 5000, 10000, 20000, 30000 };
		virtualStorage[]  = { 500,  750,   1000,  1250 };
		virtualCost[]     = { 5000, 7000,  10000, 13000 };
	};

	class garage_upgrades {
		physicalStorage[] = { 250,  350,   500 };
		physicalCost[]    = { 5000, 10000, 20000 };
		virtualStorage[]  = { 200,  375,   750 };
		virtualCost[]     = { 3500, 5000,  10000 };
	};
};

/*
    House fires:
	[object1, object2] apply {[cursorObject worldToModel (ASLToAGL getPosASL _x), 360 - (getDir cursorObject - getDir _x)]};
*/

// Buildings of the same variant should be grouped together
class CfgHouses: CfgHouseUpgrades {
    class Land_i_Shed_Ind_F: 250k_upgrades {
        buyPrice = 500000;
        sellPrice = 250000;
        taxUpkeep = 2000;
        physicalStorage[] = { 500,  1000,  2000,  2500,  3000 };
        physicalCost[]    = { 5000, 25000, 50000, 100000, 150000 };
        virtualStorage[]  = { 500,  1500,  3000,  4500 };
        virtualCost[]     = { 5000, 15000, 30000, 60000 };
        largeFirePositions[] = {
            {{-6.20313, 0.483398, -0.301424}, 263.535},
            {{-6.35352, 6.15137, 0.305881}, 263.535},
            {{1.125, 6.85254, -0.0806341}, 263.535},
            {{4.40039, 6.66406, -0.242893}, 263.535},
            {{12.6953, 6.83105, -0.0941706}, 263.535},
            {{13.5605, -0.0214844, -0.379563}, 263.535},
            {{13.5645, 3.22754, -0.258098}, 263.535},
            {{7.6543, -0.0878906, -0.401193}, 263.535},
            {{2.12109, 0.145508, -0.33875}, 263.535},
            {{-1.89258, 0.313477, -0.228648}, 263.535},
            {{8.16797, 6.7998, -0.179365}, 263.535},
            {{-1.70508, 6.57227, 0.126933}, 263.535},
            {{-4.43945, 6.50879, 0.0460606}, 263.535}
        };
        smallFirePositions[] = {
            {{-9.17773, 0.966797, 0.102606}, 265.88},
            {{-9.17188, -0.108398, 0.087389}, 270.351},
            {{-7.93945, -2.01563, 2.16612}, 542.979},
            {{-6.80469, -2.02344, 2.17413}, 535.722},
            {{16.3125, 5.38867, 1.92583}, 446.8},
            {{16.2246, 6.4707, 1.89245}, 451.272}
        };
    };

    class Land_i_House_Big_01_V1_F: 250k_upgrades {
        buyPrice = 250000;
        sellPrice = 125000;
        taxUpkeep = 850;
        largeFirePositions[] = {
            {{2.49609, -4.32422, -2.13953}, 264.683},
            {{0.402344, -1.0791, 1.30382}, 264.683},
            {{-1.60352, 4.27539, -1.95341}, 264.683},
            {{-0.0839844, -3.72656, 2.55473}, 264.683},
            {{0.166016, -4.68164, -2.38729}, 264.683},
            {{1.81836, 3.34375, -2.08451}, 264.683},
            {{-1.43555, 3.68359, 2.32112}, 264.683},
            {{2.36133, 2.79492, 2.28167}, 264.683}
        };
        smallFirePositions[] = {
            {{-1.89258, -0.624023, -1.15327}, 259.594},
            {{-2.02539, -3.34961, -1.13328}, 270.979},
            {{-4.49414, 5.48145, 2.49725}, 271.722},
            {{-4.56641, -3.39648, 2.52412}, 261.644},
            {{-4.48633, 0.545898, 2.45882}, 277.092},
            {{-4.55273, 5.4502, -1.19301}, 270.449},
            {{2.78125, -7.46387, -1.12769}, 535.184},
            {{4.84375, -5.2832, -1.18869}, 449.027},
            {{4.82227, -5.29883, 2.51994}, 452.271}
        };
    };
    class Land_i_House_Big_01_V2_F: Land_i_House_Big_01_V1_F {};
    class Land_i_House_Big_01_V3_F: Land_i_House_Big_01_V1_F {};
    class Land_i_House_Big_01_b_blue_F: Land_i_House_Big_01_V1_F {};
    class Land_i_House_Big_01_b_pink_F: Land_i_House_Big_01_V1_F {};
    class Land_i_House_Big_01_b_whiteblue_F: Land_i_House_Big_01_V1_F {};
    class Land_i_House_Big_01_b_white_F: Land_i_House_Big_01_V1_F {};
    class Land_i_House_Big_01_b_brown_F: Land_i_House_Big_01_V1_F {};
    class Land_i_House_Big_01_b_yellow_F: Land_i_House_Big_01_V1_F {};

    class Land_i_House_Big_02_V1_F: Land_i_House_Big_01_V1_F {
        largeFirePositions[] = {
            {{2.3916, 2.19531, -0.292312}, 352.636},
            {{2.85547, -2.16406, -0.444882}, 352.636},
            {{-2.11328, 0.195313, -1.44937}, 352.636},
            {{-1.52539, -2.08203, 1.26}, 352.636},
            {{-0.198242, 2.79102, -0.991762}, 352.636},
            {{-1.61328, -1.91211, -1.50787}, 352.636}
        };
        smallFirePositions[] = {
            {{3.17188, 5.32227, -1.17612}, 357.994},
            {{0.196289, -4.43164, -1.1021}, 537.132},
            {{0.158203, -4.43945, 2.33368}, 544.798},
            {{3.2168, 5.34375, 2.25759}, 363.847},
            {{0.09375, 5.4707, 2.31057}, 358.359},
            {{-2.91895, 5.44141, -1.12367}, 361.438}
        };
    };
    class Land_i_House_Big_02_V2_F: Land_i_House_Big_02_V1_F {};
    class Land_i_House_Big_02_V3_F: Land_i_House_Big_02_V1_F {};
    class Land_i_House_Big_02_b_blue_F: Land_i_House_Big_02_V1_F {};
    class Land_i_House_Big_02_b_pink_F: Land_i_House_Big_02_V1_F {};
    class Land_i_House_Big_02_b_whiteblue_F: Land_i_House_Big_02_V1_F {};
    class Land_i_House_Big_02_b_white_F: Land_i_House_Big_02_V1_F {};
    class Land_i_House_Big_02_b_brown_F: Land_i_House_Big_02_V1_F {};
    class Land_i_House_Big_02_b_yellow_F: Land_i_House_Big_02_V1_F {};

    class Land_i_Stone_HouseSmall_V1_F: 150k_upgrades {
        buyPrice = 150000;
        sellPrice = 105000;
        taxUpkeep = 650;
        largeFirePositions[] = {
            {{-6.33203, 1.67773, -0.377765}, 204.983},
            {{-3.76563, 1.72852, -0.396061}, 204.983},
            {{0.751953, 1.75098, -0.382081}, 204.983},
            {{4.15625, 2.06055, -0.335374}, 204.983},
            {{6.69727, 2.21387, -0.310034}, 204.983}
        };
        smallFirePositions[] = {
            {{2.95703, -1.16895, 0.824637}, 178.89},
            {{-3.47461, -1.30664, 0.930496}, 178.89},
            {{-9.9043, 3.25879, 0.821031}, 273.182},
            {{-3.5625, 5.46582, 0.828011}, 355.867},
            {{5.86719, 5.57129, 0.862219}, 355.865}
        };
    };
    class Land_i_Stone_HouseSmall_V2_F: Land_i_Stone_HouseSmall_V1_F {};
    class Land_i_Stone_HouseSmall_V3_F: Land_i_Stone_HouseSmall_V1_F {};

    class Land_i_House_Small_01_V1_F: 100k_upgrades {
        buyPrice = 100000;
        sellPrice = 70000;
        taxUpkeep = 500;
        largeFirePositions[] = {
            {{-2.13672, -1.24805, -1.04323}, 175.505},
            {{1.98242, -0.662109, -1.04222}, 175.505},
            {{-1.00977, 2.67773, -0.895278}, 175.505}
        };
        smallFirePositions[] = {
            {{0.40625, -4.54102, 0.431727}, 176.917},
            {{-2.66699, -4.38867, 0.369202}, 180.659}
        };
    };
    class Land_i_House_Small_01_V2_F: Land_i_House_Small_01_V1_F {};
    class Land_i_House_Small_01_V3_F: Land_i_House_Small_01_V1_F {};
    class Land_i_House_Small_01_b_yellow_F: Land_i_House_Small_01_V1_F {};
    class Land_i_House_Small_01_b_brown_F: Land_i_House_Small_01_V1_F {};
    class Land_i_House_Small_01_b_white_F: Land_i_House_Small_01_V1_F {};
    class Land_i_House_Small_01_b_whiteblue_F: Land_i_House_Small_01_V1_F {};
    class Land_i_House_Small_01_b_pink_F: Land_i_House_Small_01_V1_F {};
    class Land_i_House_Small_01_b_blue_F: Land_i_House_Small_01_V1_F {};

    class Land_i_House_Small_02_V1_F: Land_i_House_Small_01_V1_F {
        largeFirePositions[] = {
            {{-1.03711, -0.445313, -0.46025}, 272.525},
            {{4.33789, -0.704102, -0.0892072}, 272.525},
            {{1.8457, -0.674805, -0.359782}, 272.525}
        };
        smallFirePositions[] = {
            {{-3.88672, 1.20508, 0.876215}, 265.667},
            {{4.64258, -3.63184, 0.884134}, 541.855},
            {{4.71289, 3.25684, 0.836361}, 360.354},
            {{-1.21094, 3.13574, 0.867598}, 359.151}
        };
    };
    class Land_i_House_Small_02_V2_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_V3_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_c_yellow_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_c_brown_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_c_white_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_c_whiteblue_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_c_pink_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_c_blue_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_b_yellow_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_b_brown_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_b_white_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_b_whiteblue_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_b_pink_F: Land_i_House_Small_02_V1_F {};
    class Land_i_House_Small_02_b_blue_F: Land_i_House_Small_02_V1_F {};

    class Land_i_House_Small_03_V1_F: Land_i_House_Small_01_V1_F {
        largeFirePositions[] = {
            {{1.28857, -0.0136719, 1.13677}, 167.287},
            {{-3.50977, 0.695313, 1.13678}, 167.287},
            {{-3.07178, 3.18945, 1.13678}, 167.287},
            {{0.736816, 2.78711, 1.13678}, 167.287},
            {{2.63818, 1.98242, 1.13678}, 167.287},
            {{3.21191, -3.61328, 1.13678}, 167.287}
        };
        smallFirePositions[] = {
            {{3.84717, -6.73828, 1.50268}, 179.455},
            {{-3.74463, -2.58594, 1.52182}, 179.258},
            {{6.06543, -0.28125, 1.62205}, 445.489},
            {{-2.58008, 5.17578, 1.43182}, 358.02},
            {{5.85254, 3.03906, 1.48784}, 445.489},
            {{0.563965, 5.22656, 1.48923}, 361.465}
        };
    };

    class Land_i_Shop_01_V1_F: 100k_upgrades {
        buyPrice = 100000;
        sellPrice = 70000;
        taxUpkeep = 500;
        largeFirePositions[] = {
            {{-6.20313, 0.483398, -0.301424}, 263.535},
            {{-6.35352, 6.15137, 0.305881}, 263.535},
            {{1.125, 6.85254, -0.0806341}, 263.535},
            {{4.40039, 6.66406, -0.242893}, 263.535},
            {{12.6953, 6.83105, -0.0941706}, 263.535},
            {{13.5605, -0.0214844, -0.379563}, 263.535},
            {{13.5645, 3.22754, -0.258098}, 263.535},
            {{7.6543, -0.0878906, -0.401193}, 263.535},
            {{2.12109, 0.145508, -0.33875}, 263.535},
            {{-1.89258, 0.313477, -0.228648}, 263.535},
            {{8.16797, 6.7998, -0.179365}, 263.535},
            {{-1.70508, 6.57227, 0.126933}, 263.535},
            {{-4.43945, 6.50879, 0.0460606}, 263.535}
        };
        smallFirePositions[] = {
            {{-9.17773, 0.966797, 0.102606}, 265.88},
            {{-9.17188, -0.108398, 0.087389}, 270.351},
            {{-7.93945, -2.01563, 2.16612}, 542.979},
            {{-6.80469, -2.02344, 2.17413}, 535.722},
            {{16.3125, 5.38867, 1.92583}, 446.8},
            {{16.2246, 6.4707, 1.89245}, 451.272}
        };
    };
    class Land_i_Shop_01_V2_F: Land_i_Shop_01_V1_F {};
    class Land_i_Shop_01_V3_F: Land_i_Shop_01_V1_F {};

    class Land_i_Stone_Shed_V1_F: 50k_upgrades {
        buyPrice = 50000;
        sellPrice = 35000;
        taxUpkeep = 350;
        largeFirePositions[] = {
            {{0.726563, 1.61621, 0.293011}, 84.9938},
            {{-0.992188, 1.9502, 0.322067}, 84.9938}
        };
        smallFirePositions[] = {
            {{-1.85156, -0.793945, 1.30304}, 177.049},
            {{-1.91211, 4.60352, 1.34941}, 363.044},
            {{3.51172, 1.87402, 1.37851}, 88.5958}
        };
    };
    class Land_i_Stone_Shed_V2_F: Land_i_Stone_Shed_V1_F {};
    class Land_i_Stone_Shed_V3_F: Land_i_Stone_Shed_V1_F {};
    class Land_i_Stone_Shed_01_b_clay_F: Land_i_Stone_Shed_V1_F {};
    class Land_i_Stone_Shed_01_b_raw_F: Land_i_Stone_Shed_V1_F {};
    class Land_i_Stone_Shed_01_b_white_F: Land_i_Stone_Shed_V1_F {};
    class Land_i_Stone_Shed_01_c_clay_F: Land_i_Stone_Shed_V1_F {};
    class Land_i_Stone_Shed_01_c_raw_F: Land_i_Stone_Shed_V1_F {};
    class Land_i_Stone_Shed_01_c_white_F: Land_i_Stone_Shed_V1_F {};
  
    class Land_i_Addon_02_V1_F : 50k_upgrades {
    buyPrice = 50000;
    sellPrice = 35000;
    taxUpkeep = 350;
    largeFirePositions[] = {
        {{-0.625, 2.0293, 0.110794}, 85.8091},
        {{1.91602, 2.35938, 0.110886}, 85.8091}
        };
    smallFirePositions[] = {
        {{-1.39258, -0.564453, 1.46747}, 178.592}
        };
    };

    class Land_i_Garage_V1_F: garage_upgrades {
        buyPrice = 60000;
        sellPrice = 42000;
        taxUpkeep = 400;
    };
    class Land_i_Garage_V2_F: Land_i_Garage_V1_F {};

    class Land_i_Garage_V1_dam_F: Land_i_Garage_V1_F {
        buyPrice = 50000;
        sellPrice = 35000;
    };
    class Land_i_Garage_V2_dam_F: Land_i_Garage_V1_dam_F {};
};
