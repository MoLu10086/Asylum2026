// File: fn_pickupBushes.sqf
// Author: Fitz
// Description: Handles the harvesting of the bonus drug bushes
params [
	["_object", "", [""]],
	["_count", 0, [0]]
];

if (life_isMetalDetecting) exitWith {["You cannot pick this up while using a metal detector"] spawn life_fnc_handleMessage};
if (_object isEqualTo "") exitWith {["What are you trying to pick up?", "basic"] spawn life_fnc_handleMessage;};
if !(isNull objectParent player) exitWith {["You cannot gather from within your vehicle.", "basic"] spawn life_fnc_handleMessage;};

private _excavationBarrelItemChances = ["doubloon", 0.10, "silverpiece", 0.1, "goldnugget", 0.000005, "goldbar", 0.000005];
private _excavationCrateItemChances = ["goldbar", 0.000005, "rock", 0.10, "ruby", 0.10 ,"pearl", 0.15, "saltwater", 0.075, "oilp", 0.06];
private _excavationCaseItemChances = ["doubloon", 0.10 ,"silverpiece", 0.1, "goldnugget", 0.000005, "goldbar", 0.000005, "rock", 0.10, "ruby", 0.10 ,"pearl", 0.15, "saltwater", 0.075, "oilp", 0.06];
private _bombRangeChances = ["bombFrag", 1.0];


(switch (_object) do {
	case "cannabis" : {["cannabis", "UserTexture_1x2_F"]};
	case "heroinu" : {["heroinu", "UserTexture_1x2_F"]};
	case "cottonR" : {["cottonR", "UserTexture_1x2_F"]};
	case "tobacco" : {["tobacco", "UserTexture_1x2_F"]};
	case "cliff_stone_small_f.p3d" : {["copperore", "Land_Cliff_stone_small_F"]};
	case "lavastone_small_f.p3d" : {["ironore", "Land_LavaStone_small_F"]};
	case "limestone_01_03_f.p3d" : {["diamond", "Land_Limestone_01_03_F"]};
	case "rm_boulder2.p3d": {["uraniumu","Land_RM_boulder2"]};
	case "garbagebarrel_02_f.p3d" : {[selectRandomWeighted _excavationBarrelItemChances, "Land_GarbageBarrel_02_F"]};
	case "woodencrate_01_f.p3d" : {[selectRandomWeighted _excavationCrateItemChances, "Land_WoodenCrate_01_F"] };
	case "plasticcase_01_small_f.p3d" : {[selectRandomWeighted _excavationCaseItemChances, "Land_PlasticCase_01_Small_F"]};

	case "garbagebarrel_02_buried_f.p3d" : {[selectRandomWeighted _bombRangeChances, "Land_GarbageBarrel_02_buried_F"]};
	case "burntgarbage_01_f.p3d" : {[selectRandomWeighted _bombRangeChances, "Land_BurntGarbage_01_F"]};
	case "garbageheap_01_f.p3d" : {[selectRandomWeighted _bombRangeChances, "Land_GarbageHeap_01_F"]};
	case "junkpile_f.p3d" : {[selectRandomWeighted _bombRangeChances, "Land_JunkPile_F"]};
	case "t_cacao_ripe_f.p3d" : {["cocaine", "t_cacao_ripe_f.p3d"]};
	default {["", ""]};
}) params ["_gatherItem", "_objectClassName"];

if (_gatherItem isEqualTo "" || _objectClassName isEqualTo "") exitWith {};

private _inRangeObjects = nearestObjects [player, [_objectClassName], 2.5];

private _cocaine = false;

if (_gatherItem isEqualTo "cocaine") then {
	_cocaine = true;
	_inRangeObjects = cursorObject;
};

if (_inRangeObjects isEqualTo []) exitWith {
	titleText ["Could not reach the item.", "PLAIN"];
	life_action_in_use = false;
};

private _underWater = _object in ["garbagebarrel_02_f.p3d", "woodencrate_01_f.p3d", "plasticcase_01_small_f.p3d"];
private _giveExtra = _underWater && (random 6 < 1);

private _bombRange = _object in ["garbagebarrel_02_buried_f.p3d","burntgarbage_01_f.p3d", "garbageheap_01_f.p3d","junkpile_f.p3d"];
private _boomBoom = _bombRange && (random 6< 1);

if (_boomBoom) then {
["You picked up a live one: RUN", "basic"] spawn life_fnc_handleMessage;
playSound "drilling";
private _bomb = "GrenadeHand" createVehicle [0, 0, 9999];
private _asy_pos = getPos player;
_bomb setPos _asy_pos;
_bomb setVelocity [0, 0, 0];
};


if (_giveExtra) then {
	_count = _count + 1;
};

// Field crop bushes get the same weighted bonus-yield odds as the tractor's combine device
if (_object in ["cannabis", "heroinu", "cottonR", "tobacco"]) then {
	_count = _count + (selectRandomWeighted [0, 70, 1, 20, 2, 10]);
} else {
	if (ceil(random 100) < 8) then {
		_count = _count + 1;
	};
};

if !([true, _gatherItem, _count] call life_fnc_handleInv) exitWith {
	["You don't have room for that.", "basic"] spawn life_fnc_handleMessage;
};

[_gatherItem, _count] call life_fnc_statArrUpdate;

player switchMove "AinvPercMstpSnonWnonDnon_Putdown_AmovPercMstpSnonWnonDnon";

private _name = ["getName", _gatherItem] call life_fnc_virtItemCfg;
titleText [format ["Picked up %1 %2. %3/%4", _count, _name, life_carryWeight, life_maxWeight], "PLAIN DOWN"];
[["-GATHER-", player, profileName, format ["picked up %1 %2 at position %3.", _count, _name, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

private _nearestObject = if !(_cocaine) then {_inRangeObjects select 0;};
private _objectsToDelete = if !(_cocaine) then {_inRangeObjects select {((_nearestObject) distance _x) < 0.1};};

if (_cocaine) exitWith {
	deleteVehicle cursorObject;
};

private _nearestObject = _inRangeObjects select 0;
private _objectsToDelete = _inRangeObjects select {((_nearestObject) distance _x) < 0.1};

{
	deleteVehicle _x;
	life_spawnedGatherObjects = life_spawnedGatherObjects - [_x];
} forEach _objectsToDelete;