// File: fn_weaponShopCfg.sqf
// Author: Tonic & Paratus
params [["_shop", "", [""]]];
if (_shop isEqualTo "") exitWith {closeDialog 0};

private _shopName = switch (_shop) do {
	case "police_equipment": {"Police General Equipment"};
	case "med_basic": {"EMT Shop"};
	case "police_weapons": {
		switch (call life_copLevel) do {
			case 1: {"Cadet Armory"};
			case 2: {"Constable Armory"};
			case 3: {"Corporal Armory"};
			case 4: {"Sergeant Armory"};
			case 5: {"Lieutenant Armory"};
			case 6: {"Captain Armory"};
			case 7: {"Chief of Police Armory"};
		};
	};
	case "srt_weapons": {"SRT Armory"};
	case "bounty": {"Bounty Hunter Shop"};
	case "skiptracer": {"Bounty Hunter Shop"};
	case "rebelwep": {"Your Jihadi Shop"};
	case "turf": {"Gang Gats"};
	case "gun": {"Billy Joe's Firearms"};
	case "huntingwep": {"Hunting Ground Supplies"};
	case "union": {"Vinnies Supply Shop"};
	case "pawnwep": {"Pawn Shop Back Room"};
	case "gunstorewep": {"Jesse's Gun Emporium"};
	case "genstore": {format ["%1 General Store", worldName]};
	case "gas": {format ["%1 Gas Station", worldName]};
	case "delivery": {format ["%1 DP Supplies", worldName]};
	default {"No Shop Name"};
};

private _isSwat = false;
private _isSRT = false;
private _isStrifeDomination = false;
if (_shop isEqualTo "police_weapons" && life_isSwat && life_activeSWAT) then {_shopName = "SWAT Armory"; _isSwat = true;};
if (playerSide isEqualTo west && (call life_fnc_isDominationActive)) then {_shopName = "SRT Armory"; _isSRT = true;};
if (playerSide isEqualTo civilian && (call life_fnc_isDominationActive)) then {_shopName = "Domination Armory";};
if (playerSide isEqualTo civilian && (player inPolygon life_polygonDomination) && (SRV_dominationEvent select 0) && (SRV_dominationEvent select 5)) then {_shopName = "Domination Armory"; _isStrifeDomination = true;};

// Shops built into a robbable building shut while that robbery runs and for 15 minutes after a breach; state arrays are [robbedAt, breakerShorted, gateOpen, copsRequired].
// Returns the reason to refuse, or "" to allow.
private _fnc_robberyShut = {
	params [["_stateVar", "", [""]], ["_what", "shop", [""]]];

	private _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];
	private _reopensIn = ((_state param [0, -1800]) + 900) - serverTime;

	switch (true) do {
		case ((_state param [1, false]) || {_state param [2, false]}): {format ["The %1 is being robbed and is shut.", _what]};
		case (_reopensIn > 0): {format ["The %1 is shut after the robbery. Try again in %2 minute(s).", _what, ceil (_reopensIn / 60)]};
		default {""};
	};
};

private _exit = false;
switch (_shop) do {
	case "police_equipment": {_exit = if !(playerSide isEqualTo west) then {true} else {false};};
	case "med_basic": {_exit = if !(playerSide isEqualTo independent) then {true} else {false};};
	case "police_weapons": {_exit = if !(playerSide isEqualTo west) then {true} else {false};};
	case "bounty": {if !(license_civ_bounty) then {_exit = true; ["You don't have a bounty hunter license!", "basic"] spawn life_fnc_handleMessage;};};
	case "skiptracer": {
		if !(license_civ_bounty) then {_exit = true; ["You don't have a bounty hunter license!", "basic"] spawn life_fnc_handleMessage;};
	};
	case "union": {
		if !(license_civ_union) then {_exit = true; ["You don't have a union card!", "basic"] spawn life_fnc_handleMessage;};
	};
	case "rebelwep": {
		_exit = if !(playerSide isEqualTo civilian) then {true} else {false};
		if !(license_civ_rebel) then {_exit = true; ["You don't have a Rebel Training!", "basic"] spawn life_fnc_handleMessage;};
	};
	case "turf": {};
	case "gun": {
		_exit = if !(playerSide isEqualTo civilian) then {true} else {false};
		if !(license_civ_gun) then {_exit = true; ["You don't have a Firearms License!", "basic"] spawn life_fnc_handleMessage;};
	};
	// Keeps the licence check the NPC action used to carry on its own.
	case "gunstorewep": {
		private _shut = ["SRV_gunstoreRobbery", "Jesse's Gun Emporium"] call _fnc_robberyShut;

		switch (true) do {
			case !(playerSide isEqualTo civilian): {_exit = true;};
			case !(_shut isEqualTo ""): {_exit = true; [_shut, "basic"] spawn life_fnc_handleMessage;};
			default {};
		};
	};
	case "pawnwep": {
		private _shut = ["SRV_pawnRobbery", "Pawn Shop Back Room"] call _fnc_robberyShut;

		switch (true) do {
			case !(playerSide isEqualTo civilian): {_exit = true;};
			case !(_shut isEqualTo ""): {_exit = true; [_shut, "basic"] spawn life_fnc_handleMessage;};
			default {};
		};
	};
	case "genstore": {};
	case "gas": {};
	case "delivery": {};
	default {};
};

// Refused: wrong side, no licence, or shut for a robbery. Return the shape callers expect --
// an empty name is how they tell a refusal from a real shop -- so nobody selects into nil.
if (_exit) exitWith {["", []]};

private _donorLevel = call life_donorLevel;
private _subscriber = call life_subscribed;
private _copLevel = call life_copLevel;
private _medLevel = call life_medicLevel;
if (playerSide isEqualTo west && life_isSwat && life_activeSWAT) then {_copLevel = 5;};
private _smokeNades = if (!(call life_fnc_isDominationActive) && {(playerSide isEqualTo west && _shop == "police_weapons" && _copLevel >= 2) || playerSide isEqualTo civilian}) then {true} else {false};
private _medSmokes = if ((call life_fnc_isDominationActive) || {playerSide isEqualTo independent && _medLevel <= 2}) then {false} else {true};
private _srtKills = A_stats_dominationStatsSRT param [0, 0];

// [<classname>, <customName>, price, <shops>, <{evaluations}>]
private _weaponList = [
	// --- Basics & Various Items
	["ToolKit", nil, 50, ["police_equipment", "med_basic", "bounty", "skiptracer", "turf", "gunstorewep", "genstore", "gas", "delivery", "rebelwep", "huntingwep", "srt_weapons","union"], true],
	["FirstAidKit", nil, 75, ["police_equipment", "med_basic", "bounty", "skiptracer", "turf", "gunstorewep", "genstore", "gas", "delivery", "rebelwep", "huntingwep", "srt_weapons","union"], true],
	["ItemGPS", nil, 10, ["police_equipment", "med_basic", "bounty", "skiptracer", "turf", "gunstorewep", "genstore", "gas", "delivery", "rebelwep", "huntingwep", "srt_weapons","union"], true],
	["ItemMap", nil, 10, ["police_equipment", "med_basic", "bounty", "skiptracer", "turf", "gunstorewep", "genstore", "gas", "delivery", "rebelwep", "huntingwep", "srt_weapons","union"], true],
	["ItemCompass", nil, 10, ["police_equipment", "med_basic", "bounty", "skiptracer", "turf", "gunstorewep", "genstore", "gas", "delivery", "rebelwep", "huntingwep", "srt_weapons","union"], true],
	["ItemWatch", nil, 10, ["police_equipment", "med_basic", "bounty", "skiptracer", "turf", "gunstorewep", "genstore", "gas", "delivery", "rebelwep", "huntingwep", "srt_weapons","union"], true],
	["Binocular", nil, 100, ["police_equipment", "med_basic", "bounty", "skiptracer", "turf", "gunstorewep", "genstore", "gas", "delivery", "rebelwep", "huntingwep", "srt_weapons","union"], true],
	["Rangefinder", nil, 1000, ["police_equipment", "med_basic", "skiptracer", "rebelwep", "srt_weapons","union"], true],
	["B_UavTerminal", nil, 1000, ["police_equipment"], _copLevel >= 4],

	//--- NVG's
	["NVGoggles_OPFOR", nil, 300, ["police_equipment", "srt_weapons"], _copLevel >= 1],
	["Integrated_NVG_F", "NV Goggles (Fullscreen)", 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], true],
	["NVGoggles", nil, 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], true],
	["NVGoggles_INDEP", nil, 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], _donorLevel >= 6],
	["O_NVGoggles_grn_F", nil, 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], _donorLevel >= 10],
	["O_NVGoggles_urb_F", nil, 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], 15 in life_lootRewards],
	["O_NVGoggles_ghex_F", nil, 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], 15 in life_lootRewards],
	["O_NVGoggles_hex_F", nil, 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], 15 in life_lootRewards],
	["NVGoggles_tna_F", nil, 300, ["police_equipment", "rebelwep", "turf", "gunstorewep", "genstore", "med_basic", "bounty", "skiptracer", "huntingwep", "srt_weapons","union"], _donorLevel >= 3],

	// --- Throwables
	["Chemlight_green", nil, 50, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], true],
	["Chemlight_red", nil, 50, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], true],
	["Chemlight_yellow", nil, 50, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], true],
	["Chemlight_blue", nil, 50, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], true],
	["SmokeShell", nil, 100, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], _medSmokes],
	["SmokeShellRed", nil, 100, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], _medSmokes],
	["SmokeShellGreen", nil, 100, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], _medSmokes],
	["SmokeShellYellow", nil, 100, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], _medSmokes],
	["SmokeShellPurple", nil,100, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], _medSmokes],
	["SmokeShellBlue", nil, 100, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], _medSmokes],
	["SmokeShellOrange", nil, 100, ["police_weapons", "med_basic", "skiptracer", "turf", "gunstorewep", "rebelwep", "srt_weapons"], _medSmokes],
	["1Rnd_Smoke_Grenade_shell", nil, 250, ["police_weapons", "turf", "gunstorewep", "rebelwep"], _smokeNades],
	["1Rnd_SmokeRed_Grenade_shell", nil, 250, ["police_weapons", "turf", "gunstorewep", "rebelwep", "skiptracer"], _smokeNades],
	["1Rnd_SmokeGreen_Grenade_shell", nil,250, ["police_weapons", "turf", "gunstorewep", "rebelwep", "skiptracer"], _smokeNades],
	["1Rnd_SmokeYellow_Grenade_shell", nil, 250, ["police_weapons", "turf", "gunstorewep", "rebelwep", "skiptracer"], _smokeNades],
	["1Rnd_SmokePurple_Grenade_shell", nil, 250, ["police_weapons", "turf", "gunstorewep", "rebelwep", "skiptracer"], _smokeNades],
	["1Rnd_SmokeBlue_Grenade_shell", nil, 250, ["police_weapons", "turf", "gunstorewep", "rebelwep", "skiptracer"], _smokeNades],
	["1Rnd_SmokeOrange_Grenade_shell", nil, 250, ["police_weapons", "turf", "gunstorewep", "rebelwep", "skiptracer"], _smokeNades],
	["3Rnd_Smoke_Grenade_shell", nil, 500, ["police_weapons","rebelwep", "skiptracer"], _smokeNades],
	["3Rnd_SmokeRed_Grenade_shell", nil, 500, ["police_weapons","rebelwep", "skiptracer"], _smokeNades],
	["3Rnd_SmokeGreen_Grenade_shell", nil, 500, ["police_weapons","rebelwep", "skiptracer"], _smokeNades],
	["3Rnd_SmokeYellow_Grenade_shell", nil, 500, ["police_weapons"], _smokeNades],
	["3Rnd_SmokePurple_Grenade_shell", nil, 500, ["police_weapons"], _smokeNades],
	["3Rnd_SmokeBlue_Grenade_shell", nil, 500, ["police_weapons"], _smokeNades],
	["3Rnd_SmokeOrange_Grenade_shell", nil, 500, ["police_weapons"], _smokeNades],
	["MiniGrenade", "Flashbang", 1000, ["police_weapons"], _copLevel >= 2],
	["HandGrenade", nil, 5000, ["rebelwep","gunstorewep"], true],

	// --- Handguns
	["hgun_Pistol_Signal_F", "Flare Gun", 500, ["gun", "rebelwep", "skiptracer", "turf", "gunstorewep", "bounty", "huntingwep"], true],
	["hgun_Pistol_01_F", nil, 1250, ["gun", "rebelwep", "turf", "gunstorewep", "huntingwep","union"], true],
	["hgun_Rook40_F", nil, 1500, ["gun", "rebelwep", "turf", "gunstorewep", "huntingwep","union"], true],
	["hgun_ACPC2_F", nil, 2500, ["gun", "rebelwep", "turf", "gunstorewep", "huntingwep","union"], true],
	["hgun_Pistol_heavy_02_F", nil, 2500, ["gun", "rebelwep", "turf", "gunstorewep", "huntingwep"], true],
	["hgun_P07_F", nil, 1000, ["skiptracer", "bounty"], true],
	["hgun_P07_khk_F", nil, 1000, ["skiptracer", "bounty", "police_weapons"], _donorLevel >= 10],
	["hgun_P07_blk_F", nil, 1000, ["skiptracer", "bounty", "police_weapons"], _donorLevel >= 3],

	//Medic Handgun
	["hgun_Pistol_Signal_F", "Flare Gun", 1000, ["med_basic"], _medLevel >= 4],

	// --- SMGs / Shottys
	["SMG_05_F", nil, 3500, ["rebelwep", "turf", "gunstorewep","union"], true],
	["hgun_PDW2000_F", nil, 3500, ["gun", "rebelwep", "turf", "gunstorewep","union"], true],
	["SMG_02_F", nil, 4000, ["skiptracer", "bounty","union"], true],
	["SMG_01_F", nil, 4000, ["skiptracer", "bounty", "rebelwep", "turf", "gunstorewep","union"], true],
	["sgun_HunterShotgun_01_sawedoff_F", "12Ga Sawed Off (Illegal)", 5000, ["rebelwep", "turf", "gunstorewep"], true],
	["sgun_HunterShotgun_01_F", "12Ga Shotgun (Illegal)", 6000, ["rebelwep", "turf", "gunstorewep", "huntingwep"], true],
	["SMG_03C_TR_khaki", "P90 SMG Khaki", 6000, ["rebelwep", "turf", "gunstorewep"], true],
	["SMG_03C_TR_camo", "P90 SMG Camo", 6000, ["rebelwep", "turf", "gunstorewep"], _donorLevel >= 3],
	["SMG_03C_TR_hex", "P90 SMG Hex", 6000, ["rebelwep", "turf", "gunstorewep"], _donorLevel >= 4],
	["SMG_03C_TR_black", "P90 SMG Black", 6000, ["rebelwep", "turf", "gunstorewep"], _donorLevel >= 5],
	["SMG_03_TR_khaki", "P90 SMG Khaki", 7000, ["rebelwep", "turf", "gunstorewep"], true],
	["SMG_03_TR_camo", "P90 SMG Camo", 7000, ["rebelwep", "turf", "gunstorewep"], _donorLevel >= 3],
	["SMG_03_TR_hex", "P90 SMG Hex", 7000, ["rebelwep", "turf", "gunstorewep"], _donorLevel >= 4],
	["SMG_03_TR_black", "P90 SMG Black", 7000, ["rebelwep", "turf", "gunstorewep"], _donorLevel >= 5],

	// --- Cop Regular
	["hgun_P07_F", nil, 500, ["police_weapons"], _copLevel >= 1],
	["SMG_05_F", nil, 1250, ["police_weapons"], _copLevel >= 1],
	["SMG_02_F", nil, 2000, ["police_weapons"], _copLevel >= 1],
	["hgun_Pistol_heavy_02_F", nil, 1500, ["police_weapons"], _copLevel >= 4],
	["arifle_sdar_F", nil, 1500, ["police_weapons"], _copLevel >= 2 ],
	["arifle_Mk20_F", nil, 1250, ["police_weapons"]],
	["arifle_SPAR_01_blk_F", nil, 2000, ["police_weapons"], _copLevel >= 1 ],
	["arifle_MXC_Black_F", nil, 2000, ["police_weapons"], _copLevel >= 2 ],
	["arifle_MX_Black_F", nil, 2500, ["police_weapons"], _copLevel >= 2 ],
	["arifle_MSBS65_black_F", nil, 2500, ["police_weapons"], _copLevel >= 2],
	["SMG_02_F", nil, 2000, ["police_weapons"], _copLevel >= 2 ],
	["arifle_CTAR_blk_F", nil, 2500, ["police_weapons"], _copLevel >= 2 ],
	["arifle_SPAR_01_GL_blk_F", nil, 2500, ["police_weapons"], _copLevel >= 2 ],
	["arifle_ARX_blk_F", nil, 3000, ["police_weapons"], _copLevel >= 3],
	["arifle_MXM_Black_F", nil, 3000, ["police_weapons"], _copLevel >= 3 ],
	["SMG_03C_TR_black", nil, 3000, ["police_weapons"], _copLevel >= 3 ],
	["SMG_03_TR_black", nil, 3000, ["police_weapons"], _copLevel >= 3 ],
	["arifle_MSBS65_Mark_black_F", nil, 3000, ["police_weapons"], _copLevel >= 3],
	["arifle_SPAR_02_blk_F", nil, 5000, ["police_weapons"], _copLevel >= 4 ],
	["arifle_MX_GL_Black_F", "MX Smoke Launcher", 3000, ["police_weapons"], _copLevel >= 4 ],
	["arifle_MSBS65_GL_black_F", "Promet Smoke Launcher", 3000, ["police_weapons"], _copLevel >= 4 ],
	["hgun_Pistol_heavy_01_green_F", nil, 750, ["police_weapons"], _copLevel >= 5],
	["hgun_Pistol_heavy_01_F", nil, 750, ["police_weapons"], _copLevel >= 5],
	["arifle_SPAR_03_blk_F", nil, 4500, ["police_weapons"], _copLevel >= 5 ],
	["srifle_DMR_03_F", nil, 5000, ["police_weapons"], _copLevel >= 5 ],
	["arifle_RPK12_F", nil, 3750, ["police_weapons"], _copLevel >= 6 ],
	["arifle_RPK12_lush_F", nil, 3750, ["police_weapons"], _copLevel >= 6 ],
	["arifle_RPK12_arid_F", nil, 3750, ["police_weapons"], _copLevel >= 6 ],
	["arifle_MX_SW_Black_F", nil, 5000, ["police_weapons"], _copLevel >= 6 ],

	// --- CPL+ Undercover
	["hgun_Pistol_Signal_F", "Flare Gun", 250, ["police_weapons"], life_isDetective],
	["hgun_Rook40_F", nil, 750, ["police_weapons"], life_isDetective],
	["hgun_Pistol_01_F", nil, 500, ["police_weapons"], life_isDetective],
	["SMG_01_F", nil, 2000, ["police_weapons"], life_isDetective],
	["hgun_PDW2000_F", nil, 2000, ["police_weapons"],  life_isDetective],
	["arifle_Mk20_plain_F", nil, 1750, ["police_weapons"],  life_isDetective],
	["arifle_Mk20C_plain_F", nil, 1750, ["police_weapons"],  life_isDetective],
	["arifle_TRG20_F", nil, 1750, ["police_weapons"],  life_isDetective],
	["arifle_TRG21_F", nil, 1750, ["police_weapons"], life_isDetective],
	["arifle_AKS_F", nil, 2250, ["police_weapons"],  life_isDetective],
	["arifle_SPAR_01_khk_F", nil, 2500, ["police_weapons"], life_isDetective],
	["arifle_SPAR_01_snd_F", nil, 2500, ["police_weapons"],  life_isDetective],
	["arifle_MXC_F", nil, 2500, ["police_weapons"],  life_isDetective],
	["arifle_MX_F", nil, 3000, ["police_weapons"], life_isDetective],
	["arifle_MX_khk_F", nil, 3000, ["police_weapons"],  life_isDetective],
	["arifle_MX_GL_khk_F", nil, 3000, ["police_weapons"],  life_isDetective],
	["arifle_MX_GL_F", nil, 3000, ["police_weapons"],  life_isDetective],
	["arifle_MSBS65_F", nil, 3000, ["police_weapons"],  life_isDetective],
	["arifle_ARX_hex_F", nil, 3000, ["police_weapons"],  life_isDetective],
	["arifle_MXM_khk_F", nil, 3500, ["police_weapons"],  life_isDetective],
	["arifle_MXM_F", nil, 3500, ["police_weapons"], life_isDetective],
	["arifle_ARX_ghex_F", nil, 3000, ["police_weapons"],  life_isDetective],
	["srifle_DMR_07_hex_F", nil, 4200, ["police_weapons"], life_isDetective],
	["srifle_DMR_07_ghex_F", nil, 4200, ["police_weapons"], life_isDetective],
	["srifle_DMR_07_blk_F", nil, 4200, ["police_weapons"], life_isDetective],

	// --- SGT+ Undercover
	["arifle_Katiba_F", nil, 3250, ["police_weapons"], _copLevel >= 4 && { life_isDetective}],
	["arifle_Katiba_C_F", nil, 3250, ["police_weapons"], _copLevel >= 4 && { life_isDetective}],

	// --- LT+ Undercover
	["arifle_MSBS65_Mark_F", nil, 3500, ["police_weapons"], _copLevel >= 5  && life_isDetective],
	["arifle_AK12_F", nil, 4500, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_CTAR_blk_F", nil, 3000, ["police_weapons"], _copLevel >= 5 && {life_isDetective}],
	["srifle_DMR_03_khaki_F", nil, 5750, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["srifle_DMR_03_multicam_F", nil, 5750, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["srifle_DMR_03_tan_F", nil, 5750, ["police_weapons"], _copLevel >= 5 && {life_isDetective}],
	["srifle_DMR_03_woodland_F", nil, 5750, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_SPAR_03_khk_F", nil, 4500, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_SPAR_03_snd_F", nil, 4500, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["srifle_DMR_01_F", nil, 3250, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["srifle_EBR_F", nil, 5200, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["srifle_DMR_06_olive_F", nil, 4250, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["srifle_DMR_06_camo_F", nil, 4250, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["srifle_DMR_06_hunter_F", nil, 4000, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_AK12_lush_f", nil, 4500, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_AK12U_lush_f", nil, 4250, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_AKM_F", nil, 4000, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["sgun_HunterShotgun_01_F", nil, 6000, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_RPK12_lush_F", nil, 6000, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],
	["arifle_RPK12_arid_F", nil, 6000, ["police_weapons"], _copLevel >= 5 && { life_isDetective}],

	// SRT only
	["arifle_Mk20_plain_F", nil, 0, ["srt_weapons"], _srtKills >= 0  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["arifle_SPAR_01_blk_F", nil, 0, ["srt_weapons"], _srtKills >= 5  && (call life_fnc_isDominationActive)],
	["arifle_MX_F", nil, 0, ["srt_weapons"], _srtKills >= 10  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["arifle_MXM_F", nil, 0, ["srt_weapons"], _srtKills >= 25  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["arifle_ARX_blk_F", nil, 0, ["srt_weapons"], _srtKills >= 50  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["srifle_DMR_06_camo_F", nil, 0, ["srt_weapons"], _srtKills >= 75  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["srifle_EBR_F", nil, 0, ["srt_weapons"], _srtKills >= 100  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["srifle_DMR_03_F", nil, 0, ["srt_weapons"], _srtKills >= 200  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["arifle_MX_SW_Black_Pointer_F", nil, 0, ["srt_weapons"], _srtKills >= 500  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["srifle_DMR_07_hex_F", nil, 0, ["srt_weapons"], _srtKills >= 750  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["arifle_SPAR_02_khk_F", nil, 0, ["srt_weapons"], _srtKills >= 900  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["LMG_Mk200_black_F", nil, 0, ["srt_weapons"], _srtKills >= 1100  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["LMG_03_F", nil, 0, ["srt_weapons"], _srtKills >= 1250  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["arifle_RPK12_F", nil, 0, ["srt_weapons"], _srtKills >= 1400  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],
	["LMG_Zafir_F", nil, 0, ["srt_weapons"], _srtKills >= 2500  && ((SRV_SRTActive select 0) || (SRV_dominationEvent select 0))],

	// --- Bounty Hunter Rifles
	["arifle_SPAR_01_khk_F", "Spar 16", 5000, ["skiptracer"], { count life_honor_talents > 0}],
	["arifle_SPAR_01_snd_F", "Spar 16", 5000, ["skiptracer"],  { count life_honor_talents > 0}],
	["arifle_MXC_F", "MXC (Illegal)", 6000, ["skiptracer"], { count life_honor_talents > 0}],
	["arifle_MX_F", "MX (Illegal)", 6500, ["skiptracer"],  { count life_honor_talents > 0}],
	["arifle_MX_khk_F", "MX (Illegal)", 6500, ["skiptracer"],  { count life_honor_talents > 0}],
	["arifle_MXM_F", "MXM (Illegal)", 6500, ["skiptracer"],  { count life_honor_talents > 0}],
	["arifle_MX_Black_F", "MX (Illegal)", 6500, ["skiptracer"], _subscriber && { count life_honor_talents > 0}],
	["arifle_MX_GL_F", "MX Smoke Launcher (Illegal)", 6500, ["skiptracer"],  { count life_honor_talents > 0}],
	["arifle_MX_GL_khk_F", "MX Smoke Launcher (Illegal)", 6500, ["skiptracer"],  { count life_honor_talents > 0}],
	["arifle_MX_GL_Black_F", "MX Smoke Launcher (Illegal)", 6500, ["skiptracer"], _subscriber && { count life_honor_talents > 0}],
	["arifle_TRG20_F", nil, 4000, ["skiptracer", "bounty"], true],

	// --- Rebel Rifles
	["arifle_sdar_F", "SDAR (Illegal)", 4000, ["rebelwep", "gun", "turf", "gunstorewep"], true],
	["arifle_Mk20_plain_F", nil, 4000, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_Mk20C_plain_F", nil, 4000, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_ARX_hex_F", nil, 6000, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_ARX_ghex_F", nil, 6000, ["rebelwep", "turf", "gunstorewep","union"], true],
	["srifle_DMR_03_F", nil, 9500, ["rebelwep"], _subscriber],
	["arifle_MSBS65_F", nil, 6000, ["rebelwep"], true],
	["arifle_MSBS65_Mark_F", nil, 7000, ["rebelwep"], true],
	["arifle_AK12_F", nil, 6000, ["rebelwep"], !(call life_fnc_isDominationActive)],
	["arifle_AK12_lush_F", nil, 6000, ["rebelwep"], !(call life_fnc_isDominationActive)],
	["arifle_AK12_arid_F", nil, 6000, ["rebelwep"], !(call life_fnc_isDominationActive)],
	["arifle_AKS_F", nil, 4000, ["rebelwep", "turf", "gunstorewep"], true],
	["arifle_CTAR_blk_F", nil, 4500, ["rebelwep", "turf", "gunstorewep"], true],
	["arifle_CTAR_hex_F", nil, 4500, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_CTAR_ghex_F", nil, 4500, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_CTAR_GL_blk_F", nil, 5500, ["rebelwep", "turf", "gunstorewep"], true],
	["arifle_CTAR_GL_hex_F", nil, 5500, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_CTAR_GL_ghex_F", nil, 5500, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_Katiba_F", nil, 5000, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_Katiba_C_F", nil, 5000, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_Katiba_GL_F", "Katiba Smoke Launcher", 6000, ["rebelwep", "turf", "gunstorewep"], true],
	["srifle_DMR_03_khaki_F", nil, 9500, ["rebelwep"], true],
	["srifle_DMR_03_multicam_F", nil, 9500, ["rebelwep"], true],
	["srifle_DMR_03_tan_F", nil, 9500, ["rebelwep"], true],
	["srifle_DMR_03_woodland_F", nil, 9500, ["rebelwep"], true],
	["arifle_SPAR_03_khk_F", nil, 7000, ["rebelwep"], true],
	["arifle_SPAR_03_snd_F", nil, 7000, ["rebelwep"], true],
	["srifle_DMR_01_F", nil, 5000, ["rebelwep"], true],
	["srifle_EBR_F", nil, 8500, ["rebelwep"], true],
	["srifle_DMR_06_olive_F", nil, 6500, ["rebelwep"], true],
	["srifle_DMR_06_camo_F", nil, 6500, ["rebelwep"], true],
	["srifle_DMR_06_hunter_F", "7.62 Hunting Rifle (Illegal)", 5000, ["rebelwep", "huntingwep"], true],
	["arifle_AK12U_F", nil, 6500, ["rebelwep"],!(call life_fnc_isDominationActive)],
	["arifle_AK12U_lush_f", nil, 6500, ["rebelwep"],!(call life_fnc_isDominationActive)],
	["arifle_AK12U_arid_F", nil, 6500, ["rebelwep"],!(call life_fnc_isDominationActive)],
	["arifle_AKM_F", nil, 6000, ["rebelwep"], true],
	["arifle_TRG21_F", nil, 4000, ["rebelwep", "turf", "gunstorewep","union"], true],
	["arifle_SPAR_01_khk_F", nil, 5000, ["rebelwep", "turf", "gunstorewep"], true],
	["arifle_SPAR_01_snd_F", nil, 5000, ["rebelwep", "turf", "gunstorewep"], true],
	["srifle_DMR_07_hex_F", nil, 7000, ["rebelwep"], true],
	["srifle_DMR_07_ghex_F", nil, 7000, ["rebelwep"], true],
	["srifle_DMR_07_blk_F", nil, 7000, ["rebelwep"], true],

	// --- Heavy Machine Guns
	["LMG_Mk200_F", nil, 25000, ["rebelwep"], true],
	["LMG_Mk200_black_F", nil, 25000, ["rebelwep"], _donorLevel >= 5],
	["LMG_03_F", nil, 30000, ["rebelwep"], true],
	["arifle_RPK12_lush_F", nil, 25000, ["rebelwep"], !life_bloodMoneyShop && !(call life_fnc_isDominationActive)],
	["arifle_RPK12_arid_F", nil, 25000, ["rebelwep"], !life_bloodMoneyShop && !(call life_fnc_isDominationActive)],
	["arifle_RPK12_F", nil, 25000, ["rebelwep"], !life_bloodMoneyShop && !(call life_fnc_isDominationActive) && _subscriber],
	["arifle_RPK12_lush_F", nil, 20000, ["rebelwep"], life_bloodMoneyShop && !(call life_fnc_isDominationActive)],
	["arifle_RPK12_arid_F", nil, 20000, ["rebelwep"], life_bloodMoneyShop && !(call life_fnc_isDominationActive)],
	["arifle_RPK12_F", nil, 20000, ["rebelwep"], life_bloodMoneyShop && !(call life_fnc_isDominationActive) && _subscriber],
	["launch_RPG7_F", nil, 25000, ["rebelwep"], !life_bloodMoneyShop],
	["launch_RPG7_F", nil, 25000, ["rebelwep"], life_bloodMoneyShop],

	// Domination only
	["arifle_RPK12_lush_F", nil, 25000, ["rebelwep"], !life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["arifle_RPK12_arid_F", nil, 25000, ["rebelwep"], !life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["arifle_RPK12_F", nil, 25000, ["rebelwep"], !life_bloodMoneyShop && (call life_fnc_isDominationActive) && _subscriber],
	["arifle_RPK12_lush_F", nil, 20000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["arifle_RPK12_arid_F", nil, 20000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["arifle_RPK12_F", nil, 20000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive) && _subscriber],
	["LMG_Zafir_F", nil, 200000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["arifle_MX_SW_F", nil, 70000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["arifle_MX_SW_Black_F", nil, 70000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["NVGogglesB_blk_F", nil, 200000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["NVGogglesB_grn_F", nil, 200000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],
	["NVGogglesB_gry_F", nil, 200000, ["rebelwep"], life_bloodMoneyShop && (call life_fnc_isDominationActive)],

	// Domination guns

	//
	// Launchers
	//
	// 9M135 Vorona
	["launch_O_Vorona_brown_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["launch_O_Vorona_green_F", nil, 100000, ["rebelwep"], _isStrifeDomination],

	// MAAWS Mk4 Mod 1
	["launch_MRAWS_green_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["launch_MRAWS_olive_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["launch_MRAWS_sand_F", nil, 100000, ["rebelwep"], _isStrifeDomination],

	// PCML
	["launch_NLAW_F", nil, 100000, ["rebelwep"], _isStrifeDomination],

	// Titan MPRL Compact
	["launch_Titan_short_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["launch_O_Titan_short_ghex_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["launch_I_Titan_short_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["launch_B_Titan_short_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["launch_B_Titan_short_tna_F", nil, 100000, ["rebelwep"], _isStrifeDomination],

	// ASP-1 Kir 12.7 mm
	["srifle_DMR_04_F", nil, 50000, ["rebelwep"], _isStrifeDomination],
	["srifle_DMR_04_Tan_F", nil, 50000, ["rebelwep"], _isStrifeDomination],

	// MAR-10 .338
	["srifle_DMR_02_F", nil, 50000, ["rebelwep"], _isStrifeDomination],
	["srifle_DMR_02_camo_F", nil, 50000, ["rebelwep"], _isStrifeDomination],
	["srifle_DMR_02_sniper_F", nil, 50000, ["rebelwep"], _isStrifeDomination],

	// Cyrus 9.3 mm
	["srifle_DMR_05_blk_F", nil, 50000, ["rebelwep"], _isStrifeDomination],
	["srifle_DMR_05_hex_F", nil, 50000, ["rebelwep"], _isStrifeDomination],

	// GM6 Lynx 12.7 mm
	["srifle_GM6_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["srifle_GM6_camo_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["srifle_GM6_ghex_F", nil, 100000, ["rebelwep"], _isStrifeDomination],

	// M320 LRR .408
	["srifle_LRR_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["srifle_LRR_camo_F", nil, 100000, ["rebelwep"], _isStrifeDomination],
	["srifle_LRR_tna_F", nil, 100000, ["rebelwep"], _isStrifeDomination],

	// Navid 9.3
	["MMG_01_hex_F", nil, 75000, ["rebelwep"], _isStrifeDomination],
	["MMG_01_tan_F", nil, 75000, ["rebelwep"], _isStrifeDomination],

	// SPMG .338
	["MMG_02_black_F", nil, 75000, ["rebelwep"], _isStrifeDomination],
	["MMG_02_camo_F", nil, 75000, ["rebelwep"], _isStrifeDomination],
	["MMG_02_sand_F", nil, 75000, ["rebelwep"], _isStrifeDomination],


	// Domination Mod
	//V1
	["srifle_DMR_03_greencamo_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_orangecamo_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_bluecamo_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_redcamo_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_pinkcamo_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],

	//V2
	["srifle_DMR_03_greenelec_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_orangeelec_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_blueelec_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_redelec_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["srifle_DMR_03_whiteelec_F", nil, 9000, ["rebelwep"], (call life_fnc_isDominationActive)],

	["LMG_Mk200_greenelec_F", nil, 25000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["LMG_Mk200_orangeelec_F", nil, 25000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["LMG_Mk200_blueelec_F", nil, 25000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["LMG_Mk200_redelec_F", nil, 25000, ["rebelwep"], (call life_fnc_isDominationActive)],
	["LMG_Mk200_whiteelec_F", nil, 25000, ["rebelwep"], (call life_fnc_isDominationActive)],

	// Behind the glass at Jesse's Gun Emporium: listed so magazines/optics show under attachments, priced -1 so the gun itself can't be bought (ammo lives in fn_weaponAddons under gunstorewep).
	["srifle_DMR_02_F", nil, -1, ["gunstorewep"], true],
	["launch_RPG7_F", nil, -1, ["gunstorewep"], true],
	["LMG_Zafir_F", nil, -1, ["gunstorewep"], true]

];

// Shops whose stock is assembled from other shops, so new items at the source counter appear
// here on their own instead of needing this shop id added to a few hundred rows.
private _shopMatches = switch (_shop) do {
	// Gun store and general store merged. Without the licence the firearms half drops out, so
	// the back room cannot be used to sidestep it.
	case "pawnwep": {if (license_civ_gun) then {["gun", "genstore"]} else {["genstore"]}};

	// Was seeded by matching "turf"; every one of those rows now carries "gunstorewep" of its
	// own, so this shop matches on its own id and stock can be added or dropped one row at a time.

	default {[_shop]};
};

// List Builder
private _list = [];
{
	private _inShop = (((_x select 3) arrayIntersect _shopMatches) isNotEqualTo []);

	if (_isSwat) then {
		// ignore talent requirements
		if (_inShop) then {_list pushBack [_x select 0, _x select 1, _x select 2];};
	} else {
		if (_inShop && (_x select 4)) then {_list pushBack [_x select 0, _x select 1, _x select 2];};
	}
} forEach _weaponList;

[_shopName, _list]
