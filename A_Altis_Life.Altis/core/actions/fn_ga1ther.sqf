// File: fn_gather.sqf
// Author: Tonic
// Description: Main functionality for gathering.

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
if (ASY_Server isEqualTo 2) exitWith {["This action is currently disabled on Server 2.", "basic"] spawn life_fnc_handleMessage;};

if !(isNull objectParent player) exitWith {};
if (isNil "life_action_gathering") then {life_action_gathering = false;};
if (life_action_gathering) exitWith {};
//if (life_gatheringDevice) exitWith {["You are already gathering with a machine", "basic"] spawn life_fnc_handleMessage;};

private _resourceZones = ["apple_1","apple_2","apple_4","apple_5","peaches_2","peaches_3","peaches_4","weed_1","illegal_marker_1_0","illegal_marker_2_0","illegal_marker_3_0","illegal_marker_8_0",
	"rock_1","rock_2","rock_3","oil_1","oil_2","oil_3", "mine_1", "mine_2", "mine_3", "mine_4", "mine_5", "mine_6","salt_1", "prison_metal_1","prison_metal_2","prison_metal_3",
	"oysters_1", "oysters_2", "oysters_3", "oysters_4", "oysters_5", "oysters_6", "drug_container_drop","tobacco_field"
];

private _nearbyZones = _resourceZones select {player distance2D (getMarkerPos _x) <= 150};
private _zone = _nearbyZones param [(_nearbyZones apply {player distance2D (getMarkerPos _x)}) findIf {_x isEqualTo (selectMin (_nearbyZones apply {player distance2D (getMarkerPos _x)}))}, ""];

if (_zone isEqualTo "") exitWith {};
// if (((life_is_arrested select 0) isEqualTo 0) && (_zone find "prison_metal" != -1)) exitWith {};

// IDX 0 - STRING - Item to receive from gathering
// IDX 1 - SCALAR - Max distance from area marker

(switch (true) do {
	case (_zone isEqualTo "illegal_marker_1_0"): { ["heroinu", 150]; };
	case (_zone isEqualTo "illegal_marker_2_0"): { ["cocaine", 150]; };
	case (_zone isEqualTo "illegal_marker_3_0"): { ["ephedra", 150]; };
	case (_zone isEqualTo "illegal_marker_8_0"): { ["henbane", 150]; };
	case (_zone isEqualTo "weed_1"): { ["cannabis", 150]; };
	case (_zone find "oysters_" != -1): { ["oysteru", 100]; };
	case (_zone find "mine" != -1): { [["diamondf", "diamond", "ironore", "copperore", "sand"], 70]; };
	case (_zone find "rock" != -1): { ["phos", 150]; };
	case (_zone find "oil" != -1 && life_inv_pickaxe >= 1 && !((player nearEntities ["Car", 15] select {typeOf _x in ["B_Truck_01_fuel_F","C_Truck_02_fuel_F","C_Van_01_fuel_F"]}) isEqualTo [])): { ["oilu", 150]; };
	case (_zone find "oil" != -1): { ["hydro", 150]; };
	case (_zone find "salt" != -1): { ["salt", 150]; };
	case (_zone find "apple" != -1): { ["apple", 50]; };
	case (_zone find "peaches" != -1): { ["peach", 50]; };
	case (_zone find "prison_metal" != -1): { ["plateMetal", 2.5]; };
	case (_zone isEqualTo "drug_container_drop"): { ["pixied", 20]; };
	case (_zone isEqualTo "tobacco_field"): { ["tobacco", 150]; };
	default {""};
}) params ["_item", "_distance"];

if (player distance2D (getMarkerPos _zone) > _distance) exitWith {};

if ("mine" in _zone) exitWith {
	[_zone, _distance] call life_fnc_m1ne;
};

// Which blueprint drop table this zone rolls against - see CfgBlueprints.hpp.
// A zone with no source here simply never drops blueprints.
private _blueprintSource = switch (true) do {
	case (_zone find "illegal_marker_" != -1): {"gather_drugs"};
	case (_zone isEqualTo "weed_1"): {"gather_drugs"};
	case (_zone isEqualTo "drug_container_drop"): {"gather_drugs"};
	case (_zone find "oysters_" != -1): {"gather_oyster"};
	case (_zone find "rock" != -1): {"gather_rock"};
	case (_zone find "oil" != -1): {"gather_oil"};
	case (_zone find "salt" != -1): {"gather_salt"};
	case (_zone find "apple" != -1): {"gather_orchard"};
	case (_zone find "peaches" != -1): {"gather_orchard"};
	case (_zone isEqualTo "tobacco_field"): {"gather_tobacco"};
	default {""};
};

titleText ["Gathering...","PLAIN DOWN"];

life_action_gathering = true;
life_action_in_use = true;

private _startPos = getPos player;
private _nBuilding = nearestBuilding player;

private _ownedTurfs = [] call life_fnc_getOwnedTurfs;
private _rodoDrugs = ["ephedra"];
//private _panagiaDrugs = [];
//private _zarosDrugs = ["henbane"];

private _gangDrugs = ["cocaine", "heroinu", "cannabis"];
private _giveExtraGangTalent8 = (_item in _gangDrugs && 8 in life_gang_talents);
private _giveExtraGangTalent9 = (_item in ["ephedra"] && 9 in life_gang_talents);

private _totalGathered = 0;
private _exit = false;

private _delay = switch (true) do {
	case (_item in ["peach", "apple"]): {2};
	default {2.25};
};

// Rodo buff for ephedra
if (("rodo" in _ownedTurfs) && (_item isEqualTo "ephedra")) then {
	_delay = _delay * 0.70;
};

// Panagia buff for legal gathering
private _illegalGatherItems = ["heroinu", "cocaine", "ephedra", "henbane", "cannabis", "pixied"];
if (("panagia" in _ownedTurfs) && !(_item in _illegalGatherItems)) then {
	_delay = _delay * 0.85;
};

for "_i" from 0 to 1 step 0 do {
	if (_exit || (player distance2D _startPos) > 2 || (player distance2D (getMarkerPos _zone) > _distance) || !(isNull objectParent player)) exitWith {};
	if (player distance2D _nBuilding <= 10 && !(_item in ["plateMetal","cocaine"])) exitWith {["You can't gather items so close to a building.", "basic"] spawn life_fnc_handleMessage;};
	if (life_isDowned || player getVariable ["ga_restrained", false]) exitWith {};
	if !(life_action_in_use) exitWith {};

	uiSleep _delay;

	private _count = switch (true) do {
		// case (_item in _rodoDrugs && "rodo" in _ownedTurfs): {selectRandom [1,2]};
		//case (_item in _panagiaDrugs && "panagia" in _ownedTurfs): {selectRandom [1,2]};
		//case (_item in _zarosDrugs && "zaros" in _ownedTurfs): {selectRandom [1,2]};
		default {1};
	};

	private _amount = if (random 5 < 1 && (_giveExtraGangTalent8 || _giveExtraGangTalent9)) then {_count + 1} else {_count};

	// Give random items based on input item
	switch (true) do {
		case ((_item isEqualTo "oysteru") && (random 2000 < 1) && ((life_maxWeight - life_carryWeight) > 3)): { [true, "treasuremap", 1] call life_fnc_handleInv; ["You have just found a rare treasure map in the oyster field!", "basic"] spawn life_fnc_handleMessage; };
		case ((_item isEqualTo "oysteru") && (random 15 < 1) && ((life_maxWeight - life_carryWeight) > 3)): { [true, "pearl", 1] call life_fnc_handleInv; ["You have just found a pearl in the oyster field!", "basic"] spawn life_fnc_handleMessage; };
	};

	if ([true, _item, _amount] call life_fnc_handleInv) then {
		titleText [format ["Gathered %1 %2. %3/%4", _amount, ["getName", _item] call life_fnc_virtItemCfg, life_carryWeight, life_maxWeight],"PLAIN DOWN"];
		life_side_exp = life_side_exp + 1;
		_totalGathered = _totalGathered + _amount;

		[_item, _amount] call life_fnc_statArrUpdate;
		[_blueprintSource] call life_fnc_blueprintRoll;
	} else {
		_exit = true;
	};
};

if (_exit) then {
	titleText [format ["Gathering done. You can't hold more %1.", ["getName", _item] call life_fnc_virtItemCfg], "PLAIN DOWN", 0.3];
	playSound "ziptie";
	playSound "ziptie";
	playSound "ziptie";
} else {
	titleText ["Gathering cancelled.","PLAIN DOWN"];
};

life_action_gathering = false;
life_action_in_use = false;

[["-GATHER-", player, profileName, format ["gathered %1 %2 at position %3.", _totalGathered, ["getName", _item] call life_fnc_virtItemCfg, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
