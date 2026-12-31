// File: fn_setGangHouse
// Author: Jesse "tkcjesse"

params [
	["_building", objNull, [objNull]]
];

life_gang_data params [
	["_myGangID", -1, [0]],
	["_myGangName", "", [""]],
	["_myGangRank", -1, [0]]
];

if !(_myGangRank isEqualTo 1) exitWith {["You are not the gang leader and can not perform this action!", "basic"] spawn life_fnc_handleMessage;};
if !((_building getVariable ["ga_homeOwner", ""]) isEqualTo (getPlayerUID player)) exitWith {["You are not the owner of this building and can not set it to be a gang house!", "basic"] spawn life_fnc_handleMessage;};
if !((life_gang_data select 3) isEqualTo [0,0,0]) exitWith {["You already have a gang house!", "basic"] spawn life_fnc_handleMessage;};
if !((life_gangBuilding select 1) isEqualTo []) exitWith {["You already have a gang house!", "basic"] spawn life_fnc_handleMessage;};
if ((_building getVariable ["ga_houseID", -1]) isEqualTo -1) exitWith {};
life_action_in_use = true;

private _action = [
	"Are you sure you want to make this your gang building? Gang members will be able to spawn here and access certain building functions if you set this as your gang building.",
	"Convert to Gang Building?",
	"Convert",
	"Cancel"
] call BIS_fnc_guiMessage;

life_action_in_use = false;
if !(_action) exitWith {["You have chosen not to make this building a gang building at this time...","basic"] spawn life_fnc_handleMessage;};

["Establishing this house as a gang building...", "basic"] spawn life_fnc_handleMessage;

life_gangBuilding = [_building, getPosATL _building];
life_gang_data set [3, getPosATL _building];
[[player, _building, _myGangID], "TON_fnc_addGangHouse", 2] call life_fnc_MP;

private _onlineMembers = ([_myGangID] call life_fnc_getOnlineMembers) - [player];
[[_building, _myGangID], "life_fnc_setGangHouseForMembers", _onlineMembers] spawn life_fnc_MP;
