#include "..\..\macro.h"
// File: fn_vehicleConfig.sqf

params [
	["_mode", "", ["",0]],
	["_shop", "", [""]],
	["_className", "", [""]],
	["_vehicle", objNull, [objNull]]
];

if (_mode isEqualTo "") exitWith {};
if (_mode isEqualTo "getSellPrice" && {isNull _vehicle}) exitWith {};

private _copLevel = (call life_copLevel);
private _medicLevel = (call life_medicLevel);
private _donorLevel = (call life_donorLevel);
private _isDomination = call life_fnc_isDominationActive;

// VEHICLE ARRAY FORMATTING:
// IDX 0 - STRING - Classname
// IDX 1 - STRING - Custom Display Name (Leave empty string for configFile name to be used)
// IDX 2 - ARRAY - Faction side(s) vehicle is available to
// IDX 3 - ARRAY - Shop to display vehicle in (called from NPC inits)
// IDX 4 - SCALAR - CopLevel to check against
// IDX 5 - SCALAR - MedicLevel to check against
// IDX 6 - SCALAR - DonorLevel to check against
			// ----  Below arrays [civ, cop, med]
// IDX 7  - ARRAY OR SCALAR - Buy price (single value, or 3 values [civ, cop, med])
// IDX 8  - ARRAY OR SCALAR - Sell price, same shape. Keep at max 70% of buy or you enable money glitches
//   ^ attached to the VEHICLE, not the faction you are on at the time
// IDX 9  - ARRAY OR SCALAR - Garage fee, same shape (cost to pull from garage)
// IDX 10 - ARRAY OR SCALAR - Trunk storage capacity (min), same shape

private _vehicleArray = [


	// Karts
	["C_Kart_01_Blu_F", "", [civilian], ["civ_kart"], 0, 0, 0, 250, 150, 0, 10],
	["C_Kart_01_Fuel_F", "", [civilian], ["civ_kart"], 0, 0, 0, 250, 150, 0, 10],
	["C_Kart_01_Red_F", "", [civilian], ["civ_kart"], 0, 0, 0, 250, 150, 0, 10],
	["C_Kart_01_Vrana_F", "", [civilian], ["civ_kart"], 0, 0, 0, 250, 150, 0, 10],

	//DMV
	["B_Quadbike_01_F", "", [civilian], ["civ_car", "reb_car"], 0, 0, 0, 200, 120, 0, 50],
	["I_Quadbike_01_F", "", [west], ["cop_car"], 1, 0, 0, 150, 90, 0, 0],
	["C_Quadbike_01_black_F", "", [independent], ["med_car"], 0, 1, 0, 150, 90, 0, 0],
	["C_Hatchback_01_F", "", [civilian, west], ["civ_car", "cop_car", "reb_car"], 0, 0, 0, 750, 450, 150, 100],
	["C_Hatchback_01_sport_F", "", [civilian, west, independent], ["civ_car", "med_car", "bh_car", "cop_car", "reb_car"], 2, 2, 0, [7500, 5000, 5000], [4500, 3000, 3000], [250, 250, 250], [100, 100, 100]],
	["C_SUV_01_F", "", [civilian, west, independent], ["civ_car", "med_car", "bh_car", "cop_car"], 2, 2, 0, [3500, 3500, 3500], [2100, 2100, 2100], [200, 200, 200], [125, 125, 125]],
	["C_Offroad_02_unarmed_F", "", [civilian, west], ["civ_car", "bh_car", "cop_car"], 2, 0, 0, [3500, 3500, 3500], [2100, 2100, 2100], [250, 250, 250], [150, 150, 150]],
	["C_Offroad_01_F", "", [civilian, west, independent], ["civ_car", "cop_car", "med_car"], 2, 1, 0, [2500, 500, 500], [1500, 250, 250], [250, 250, 250], [150, 150, 0]],
	["C_Offroad_01_comms_F", "", [west, independent], ["cop_car", "med_car"], 3, 3, 0, [4000, 3000, 3000], [2400, 1500, 1500], [250, 250, 250], [300, 300, 300]],
	["C_Offroad_01_covered_F", "", [civilian], [ "civ_car"], 3, 3, 0, 4000, 2400, 250, 300],
	["B_G_Offroad_01_F", "", [civilian, west], ["reb_car", "bh_car", "cop_car"], 0, 0, 0, [3000, 3000, 3000], [1500, 1500, 1500], [350, 350, 350], [150, 150, 150]],
	["C_Van_01_transport_F", "", [civilian, west], ["civ_car", "bh_car", "cop_car", "civ_truck"], 0, 0, 0, 5000, 3000, 500, 250],
	["C_Van_02_medevac_F", "", [independent], ["med_car"], 0, 2, 0, 5000, 3000, 350, 0],

	//Chop Shop
	["Land_CargoBox_V1_F", "", [civilian], ["chop_shop"], 0, 0, 0, 1400, 700, 500, 200],
	["Land_Cargo20_red_F", "", [civilian], ["chop_shop"], 0, 0, 0, 1700, 850, 550, 200],
	["O_Truck_03_covered_F", "", [civilian], ["chop_shop"], 0, 0, 0, 70000, 35000, 2000, 900],
	["B_T_Truck_01_ammo_F", "", [civilian], ["chop_shop"], 0, 0, 0, 180000, 35000, 2000, 900],
	["B_T_Truck_01_box_F", "", [civilian], ["chop_shop"], 0, 0, 0, 360000, 35000, 2000, 900],
	["O_T_Truck_03_repair_ghex_F", "", [civilian], ["chop_shop"], 0, 0, 0, 540000, 35000, 2000, 900],

	//Fire Truck
	["O_Truck_03_fuel_F", "", [independent], ["med_car","firefighter_car"], 0, 3, 0, [100000, 100000, 15000], [50000, 0, 5000], [5000, 0, 750], [1250, 0, 1250]],

	//Rebel Ground
	["B_MRAP_01_F", "", [civilian, west], ["bh_car", "cop_car", "swat_car"], 3, 3, 0, [50000, 30000, 25000], [30000, 15000, 15000], [2000, 1000, 1000], [120, 120, 120]],
	["I_MRAP_03_F", "", [civilian, west], ["cop_car", "swat_car", "blood_car"], 4, 4, 0, [60000, 35000, 30000], [36000, 21000, 18000], [1500, 1500, 1500], [160, 160, 160]],
	["O_MRAP_02_F", "", [civilian, west], ["reb_car", "blood_car", "cop_car"], 5, 0, 0, [90000, 45000, 0], [50000, 27000, 0], [2500, 1500, 0], [120, 120, 0]],
	["I_C_Offroad_02_LMG_F", "", [civilian], ["reb_car"], 0, 0, 0, 40000, 24000, 1000, 0],
	["B_G_Offroad_01_armed_F", "", [civilian], ["reb_car", "blood_car"], 0, 0, 0, 75000, 45000, 3000, 0],

	// Undercover
	["C_Tractor_01_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, 2500, 1500, 100, 300],
	["C_Van_01_fuel_F", "", [civilian], ["civ_truck", "civ_special"], 0, 0, 0, [5000, 5000, 0], [3000, 3000, 0], [750, 1000, 0], [350, 350, 0]],
	["C_Van_01_box_F", "", [civilian, west], ["civ_truck", "cop_car", "civ_special"], 0, 0, 0, [6500, 6500, 0], [3500, 3500, 0], [750, 1000, 0], [350, 350, 0],27],
	["C_Van_02_vehicle_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, [8500, 8500, 0], [5000, 5000, 0], [850, 850, 0], [400, 400, 0],26],
	["C_Van_02_transport_F", "", [civilian, west], ["civ_truck", "cop_car", "swat_car"], 2, 0, 0, [8500, 8500, 0], [5000, 5000, 0], [850, 850, 0], [400, 400, 0],26],
	["I_Truck_02_transport_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, [10000, 10000, 0], [6000, 6000, 0], [1000, 1000, 0], [600, 600, 0],27],
	["C_Truck_02_fuel_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, [12500, 12500, 0], [7500, 7500, 0], [1250, 1250, 0], [700, 700, 0],27],
	["I_Truck_02_covered_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, [15000, 15000, 0], [9000, 9000, 0], [1250, 1250, 0], [700, 700, 0],27],
	["B_Truck_01_transport_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, [20000, 20000, 0], [12000, 12000, 0], [1500, 1500, 0], [850, 850, 0],27],
	["B_Truck_01_box_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, [30000, 30000, 0], [18000, 18000, 0], [1750, 1750, 0], [1000, 1000, 0],27],
	["B_Truck_01_fuel_F", "", [civilian, west], ["civ_truck", "cop_car"], 0, 0, 0, [25000, 25000, 0], [18000, 18000, 0], [1750, 1750, 0], [1000, 1000, 0],27],

	["O_Truck_03_device_F", "", [civilian], ["civ_truck"], 0, 0, 0, 75000, 37500, 1350, 1250],
	["O_Truck_03_medical_F", "", [independent], ["med_car"], 0, 2, 0, 15000, 7500, 2000, 250],
	["C_Offroad_01_repair_F", "", [independent], ["med_car"], 0, 2, 0, 5000, 2500, 100, 250],

	//Gathering Trucks
	["O_Truck_03_transport_F", "Jackhammer Truck", [civilian], ["civ_truck"], 0, 0, 0, 75000, 35000, 500, 1250],
	["O_Truck_03_ammo_F", "Lumber Truck", [civilian], ["civ_truck"], 0, 0, 0, 75000, 35000, 500, 1250],
	["O_Truck_03_fuel_F", "Goldpan Truck", [civilian], ["civ_truck"], 0, 0, 0, 75000, 35000, 500, 1250],

	["O_T_LSV_02_unarmed_F", "", [civilian, west], ["reb_car", "bh_car", "cop_car"], 3, 3, 0, [20000, 20000, 20000], [15000, 10000, 10000], [750, 750, 750], [175, 175, 175]],
	["B_T_LSV_01_unarmed_F", "", [civilian, west], ["reb_car", "bh_car", "cop_car", "swat_car"], 3, 0, 0, [20000, 17500, 0], [12000, 10000, 0], [700, 700, 0], [175, 175, 175]],
	["O_LSV_02_armed_F", "", [civilian], ["reb_car", "blood_car"], 0, 0, 0, 90000, 54000, 3000, [175, 175, 175]],
	["O_T_LSV_02_armed_black_F", "", [civilian], ["chop_shop"], 0, 0, 0, 65000, 40000, 3000, 175],
	["I_G_Offroad_01_repair_F", "", [civilian], ["reb_car", "bh_car"], 2, 0, 10, [3500, 3500, 3500], [2000, 2000, 2000], [250, 250, 250], [150, 150, 150]],

	// Air
	["C_Plane_Civil_01_F", "", [civilian], ["civ_air"], 0, 0, 0, 30000, 15000, 1500, 150],
	["C_Plane_Civil_01_racing_F", "", [civilian], ["civ_air"], 0, 0, 0, 40000, 20000, 1500, 150],
	["I_Plane_Fighter_03_CAS_F", "", [civilian], ["civ_air"], 0, 0, 0, 50000, 25000, 750, 100],
	["I_Plane_Fighter_04_F", "", [civilian], ["civ_air"], 0, 0, 0, 100000, 50000, 750, 100],

	["C_Heli_Light_01_civil_F", "", [civilian, independent, west], ["civ_air","med_air", "cop_air"], 0, 2, 0, [25000, 15000, 10000], [15000, 9000, 6000], [750, 750, 750], [100, 100, 100],28],
	["B_Heli_Light_01_F", "", [civilian, west, independent], ["civ_air", "cop_air", "bh_car", "med_air", "reb_car"], 2, 2, 0, [35000, 25000, 15000], [21000, 15000, 7500], [750, 750, 750], [120, 120, 120],28],
	["I_Heli_light_03_unarmed_F", "Hellcat", [civilian, west, independent], ["reb_car", "bh_car", "cop_air", "med_air"], 3, 5, 0, [45000, 40000, 20000], [27000, 24000, 12000], [850, 850, 850], [150, 150, 150],29],
	["I_Heli_light_03_F", "Hellcat (Benches)", [civilian, west, independent], ["reb_car", "bh_car", "cop_air"], 3, 5, 0, [50000, 45000, 25000], [30000, 27000, 1200], [850, 850, 850], [150, 150, 150],29],
	["O_Heli_Light_02_unarmed_F", "", [civilian, west, independent], ["civ_air", "cop_air", "reb_car", "bh_car", "med_air"], 4, 4, 0, [60000, 50000, 25000], [36000, 25000, 12000], [750, 750, 750], [150, 150, 150],29],
	["I_Heli_Transport_02_F", "", [civilian, west], ["civ_air", "cop_air"], 0, 0, 0, [70000, 60000, 0], [42000, 36000, 0], [1000, 1000, 0], [300, 300, 0],30],
	["B_Heli_Transport_03_unarmed_F", "", [west], ["cop_air", "civ_air"], 5, 0, 0, [100000, 50000, 0], [40000, 30000, 0], [1000, 1000, 0], [200, 200, 0]],

	// Blueprint gated, so no shop sells them -- an empty shop array keeps them out of every vehicle shop.
	["B_Heli_Transport_03_black_F", "Huron (Armed)", [civilian], [], 0, 0, 0, 150000, 90000, 3000, 200],
	["B_Heli_Transport_03_unarmed_green_F", "Huron (Green) (Armed)", [civilian], [], 0, 0, 0, 110000, 66000, 2500, 300],

	["O_Heli_Transport_04_F", "", [civilian], ["reb_car"], 0, 0, 0, 75000, 45000, 2000, 175],
	["O_Heli_Transport_04_bench_F", "", [civilian], ["civ_air"], 2, 0, 0, [65000, 45000, 0], [37500, 20000, 0], [1500, 750, 0], [100, 100, 100]],

	//["O_Heli_Transport_04_medevac_F", "", [independent], ["med_air"], 0, 3, 0, 30000, 15000, 1500, 100],
	//["O_Heli_Transport_04_bench_F", "", [independent], ["med_air"], 0, 4, 0, 35000, 21000, 1500, 100],
	["O_Heli_Transport_04_F", "", [independent], ["med_air"], 0, 4, 0, 70000, 42000, 1500, 100],
	["B_Heli_Transport_01_F", "", [west], ["cop_air"], 6, 0, 0, 60000, 36000, 2500, 80],


	// Sea
	["C_Rubberboat", "", [civilian], ["civ_ship"], 0, 0, 0, 350, 175, 50, 60],
	["C_Scooter_Transport_01_F", "", [civilian, west], ["civ_ship", "cop_ship"], 2, 0, 0, [1500, 1500, 0], [750, 750, 0], [100, 100, 0], [75, 75, 75]],
	["O_SDV_01_F", "", [civilian, west], ["civ_ship", "cop_ship"], 2, 0, 0, [3000, 1500, 0], [1500, 750, 0], [200, 200, 200], [300, 300, 300]],
	["C_Boat_Civil_01_F", "", [civilian], ["civ_ship"], 0, 0, 0, 3000, 1500, 200, 200],
	["C_Boat_Civil_01_rescue_F", "", [civilian, independent], ["civ_ship", "med_ship"], 0, 3, 0, [3000, 3000, 3000], [1500, 1500, 1500], [200, 200, 200], [200, 200, 200]],
	["C_Boat_Transport_02_F", "", [civilian, west, independent], ["civ_ship", "cop_ship", "med_ship"], 3, 3, 0, [7500, 7500, 5000], [3500, 3500, 3000], [300, 300, 300], [200, 100, 100]],
	["B_Boat_Transport_01_F", "", [west], ["cop_ship"], 2, 0, 0, 300, 150, 50, 200],
	["C_Boat_Civil_01_police_F", "", [west], ["cop_ship"], 2, 0, 0, 2000, 1000, 200, 200],
	["B_Boat_Armed_01_minigun_F", "", [west], ["cop_ship"], 5, 0, 0, 85000, 37500, 2500, 200, [], [9,9,9]],

	// SRT Domination
	// ["O_MRAP_02_F", "", [west], ["srt_car"], 0, 0, 0, 20000, 12000, 2000, 900],
	// ["B_MRAP_01_F", "", [west], ["srt_car"], 0, 0, 0, 15000, 12000, 2000, 900],
	// ["I_MRAP_03_F", "", [west], ["srt_car"], 0, 0, 0, 15000, 12000, 2000, 900],
	// ["B_T_LSV_01_unarmed_F", "", [west], ["srt_car"], 0, 0, 0, 5000, 3000, 2000, 900],
	// ["O_T_LSV_02_unarmed_F", "", [west], ["srt_car"], 0, 0, 0, 5000, 3000, 2000, 900],
	// ["O_Heli_Light_02_unarmed_F", "", [west], ["srt_car"], 0, 0, 0, 20000, 15000, 2000, 900],

	//
	// TANKS
	//

	// T-140K Angara
	["O_MBT_04_command_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1000000, 500000, 10000, 1],
	// ["O_T_MBT_04_command_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// T-140 Angara
	["O_MBT_04_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1000000, 500000, 10000, 1],
	// ["O_T_MBT_04_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// // T-100X Futura
	// ["O_MBT_02_railgun_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1500000, 750000, 10000, 1],
	// // ["O_T_MBT_02_railgun_ghex_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// T-100 Varsuk
	["O_MBT_02_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1000000, 500000, 10000, 1],
	// ["O_T_MBT_02_cannon_ghex_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// Rhino MGS UP
	["B_AFV_Wheeled_01_up_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1000000, 500000, 10000, 1],
	// ["B_T_AFV_Wheeled_01_up_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// Rhino MGS
	["B_AFV_Wheeled_01_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1000000, 500000, 10000, 1],
	// ["B_T_AFV_Wheeled_01_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// M2A4 Slammer UP
	["B_MBT_01_TUSK_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1000000, 500000, 10000, 1],
	// ["B_T_MBT_01_TUSK_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// M2A1 Slammer
	["B_MBT_01_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 1000000, 500000, 10000, 1],
	// ["B_T_MBT_01_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// MBT-52 Kuma
	["I_MBT_03_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 750000, 375000, 10000, 1],

	//
	// AT
	//

	// Qilin (AT)
	["O_LSV_02_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],
	// ["O_T_LSV_02_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// Offroad (AT)
	["O_G_Offroad_01_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],
	// ["B_G_Offroad_01_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],
	// ["I_G_Offroad_01_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// Prowler (AT)
	["B_LSV_01_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],
	// ["B_T_LSV_01_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// MB 4WD (AT)
	["I_C_Offroad_02_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],

	//
	// APC Wheeled
	//

	// MSE-3 Marid
	["O_APC_Wheeled_02_rcws_v2_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],
	// ["O_T_APC_Wheeled_02_rcws_v2_ghex_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// AMV-7 Marshall
	["B_APC_Wheeled_01_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],
	// ["B_T_APC_Wheeled_01_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// FV-720 Odyniec
	["I_E_APC_tracked_03_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],

	// FV-720 Mora
	["I_APC_tracked_03_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],

	// AFV-4 Gorgon
	["I_APC_Wheeled_03_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],


	//
	// Armed armor
	//

	// Ifrit HMG
	["O_MRAP_02_hmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 150000, 75000, 10000, 1],
	// ["O_T_MRAP_02_hmg_ghex_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],


	// Hunter HMG
	["B_MRAP_01_hmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 150000, 75000, 10000, 1],
	// ["B_T_MRAP_01_hmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// Strider HMG
	["I_MRAP_03_hmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 150000, 75000, 10000, 1],

	// Hunter GMG
	["B_MRAP_01_gmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 300000, 150000, 10000, 1],
	// ["B_T_MRAP_01_gmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// CRV-6e Bobcat
	["B_APC_Tracked_01_CRV_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 300000, 150000, 10000, 1],
	// ["B_T_APC_Tracked_01_CRV_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// Ifrit GMG
	["O_MRAP_02_gmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 300000, 150000, 10000, 1],
	// ["O_T_MRAP_02_gmg_ghex_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// IFV-6c Panther
	["B_APC_Tracked_01_rcws_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 300000, 150000, 10000, 1],
	// ["B_T_APC_Tracked_01_rcws_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// Strider GMG
	["I_MRAP_03_gmg_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 300000, 150000, 10000, 1],

	//
	// AA
	//

	// BTR-K Kamysh
	["O_APC_Tracked_02_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],
	// ["O_T_APC_Tracked_02_cannon_ghex_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// ZSU-39 Tigris
	["O_APC_Tracked_02_AA_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],
	// ["O_T_APC_Tracked_02_AA_ghex_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],

	// IFV-6a Cheetah
	["B_APC_Tracked_01_AA_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 400000, 200000, 10000, 1],
	// ["B_T_APC_Tracked_01_AA_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 20000, 12000, 2000, 1],



	// AWC 304 Nyx (Autocannon)
	["I_LT_01_cannon_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],

	// AWC 303 Nyx (Recon)
	["I_LT_01_scout_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],

	// AWC 302 Nyx (AA)
	["I_LT_01_AA_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],

	// AWC 301 Nyx (AT)
	["I_LT_01_AT_F", "", [civilian], ["strifedom_car"], 0, 0, 0, 100000, 50000, 10000, 1],



	// Gorgon
	["I_APC_Wheeled_03_cannon_F", "", [west], ["cop_car"], 6, 0, 0, 75000, 35000, 0, 0]
];

private _vehicleArray = if !(_isDomination) then {_vehicleArray select {!("srt_car" in (_x param [3, []]))}} else {_vehicleArray};

private "_return";
switch (_mode) do {
	case "getVehicleRow": {
		_return = [];
		{
			if (playerSide isEqualTo west && (call life_fnc_isDominationActive)) then {
				if ((_className == (_x select 0)) && ("srt_car" in (_x param [3, []]))) exitWith {_return = _x;};
			} else {
				if ((_className == (_x select 0)) && !("srt_car" in (_x param [3, []]))) exitWith {_return = _x;};
			};
		} forEach _vehicleArray;
	};

	// Garage insurance is half the sell price, defined once so the title and fn_vehicleGarageInsure agree
	case "getInsurancePrice": {
		private _row = ["getVehicleRowParsed", _shop, _className] call life_fnc_vehicleConfig;
		_return = if (_row isEqualTo []) then {0} else {round ((_row select 8) / 2)};
	};

	case "getVehicleRowParsed": {
		_return = [];
		{
			if (playerSide isEqualTo west && (call life_fnc_isDominationActive)) then {
				if ((_className == (_x select 0)) && ("srt_car" in (_x param [3, []]))) exitWith {_return = _x;};
			} else {
				if ((_className == (_x select 0)) && !("srt_car" in (_x param [3, []]))) exitWith {_return = _x;};
			};
		} forEach _vehicleArray;

		switch (playerSide) do {
			case civilian: {
				if ((_return select 7) isEqualType []) then {_return set [7,((_return select 7) select 0)];};
				if ((_return select 8) isEqualType []) then {_return set [8,((_return select 8) select 0)];};
				if ((_return select 9) isEqualType []) then {_return set [9,((_return select 9) select 0)];};
				if ((_return select 10) isEqualType []) then {_return set [10,((_return select 10) select 0)];};
			};
			case west: {
				if ((_return select 7) isEqualType []) then {_return set [7,((_return select 7) select 1)];};
				if ((_return select 8) isEqualType []) then {_return set [8,((_return select 8) select 1)];};
				if ((_return select 9) isEqualType []) then {_return set [9,((_return select 9) select 1)];};
				if ((_return select 10) isEqualType []) then {_return set [10,((_return select 10) select 1)];};
			};
			case independent: {
				if ((_return select 7) isEqualType []) then {_return set [7,((_return select 7) select 2)];};
				if ((_return select 8) isEqualType []) then {_return set [8,((_return select 8) select 2)];};
				if ((_return select 9) isEqualType []) then {_return set [9,((_return select 9) select 2)];};
				if ((_return select 10) isEqualType []) then {_return set [10,((_return select 10) select 2)];};
			};
		};
	};

	case "shopVehicles": {
		_return = [];
		{
			if ((_shop in (_x select 3)) && (playerSide in (_x select 2))) then {
				switch (playerSide) do {
					case civilian: {
						if (_donorLevel >= (_x select 6)) then {_return pushBackUnique _x;};
					};

					case west: {
						// SWAT
						if (life_activeSWAT && _shop isEqualTo "swat_car") exitWith {
							_return pushBackUnique _x;
						};

						// SWAT
						if (_shop isEqualTo "srt_car") exitWith {
							_return pushBackUnique _x;
						};

						// Normal cop shit
						if (_copLevel >= (_x select 4) && !(_x select 4 isEqualTo 0)) then {
							_return pushBackUnique _x;
						};

						// Undercover
						if ((_x param [11, -1] in life_cop_talents) && (life_isDetective)) then {
							_return pushBackUnique _x;
						};
					};

					case independent: {

						// Firefighter
						if (life_isActiveFirefighter && _shop isEqualTo "firefighter_car") exitWith {_return pushBackUnique _x;};

						if (_medicLevel >= (_x select 5)) then {_return pushBackUnique _x;};
					};
				};
			};
		} forEach _vehicleArray;
	};

	case "talentCheck": {
		//if (playerSide isEqualTo west && {life_activeSWAT || call life_fnc_isDominationActive}) exitWith {_return = "";};
		//_return = "";
		//private _allSideTalents = ["getFactionTalentsIDs"] call life_fnc_talentCfg;
		//private "_requiredVehTalents";
		//{
		//	if (_className == (_x select 0)) exitWith {_requiredVehTalents = (_x select 11);};
		//} forEach _vehicleArray;

		//if ((count _requiredVehTalents) isEqualTo 0) exitWith {_return = "";};

		//private _talentsNeeded = _requiredVehTalents arrayIntersect _allSideTalents;

		//{
		//	if !(_x in life_side_talents) exitWith {
		//		_return = ["getTalentName",_x] call life_fnc_talentCfg;
		//	};
		//} forEach _talentsNeeded;
		_return = "";
	};

	case "getVirtCap": {
		_return = 0;
		{
			if (_className isEqualTo (_x param [0, ""])) exitWith {
				if ((_x select 10) isEqualType []) then {
					_return = (_x select 10) select 0;
				} else {
					_return = _x select 10;
				};
			};
		} forEach _vehicleArray;
	};

	// case "getPhysCap": {
	// 	_return = 0;
	// 	{
	// 		if (_className isEqualTo (_x param [0, ""])) exitWith {
	// 			if ((_x select 12) isEqualType []) then {
	// 				_return = (_x select 12) select 0;
	// 			} else {
	// 				_return = _x select 12;
	// 			};
	// 		};
	// 	} forEach _vehicleArray;
	// };
};
_return;
