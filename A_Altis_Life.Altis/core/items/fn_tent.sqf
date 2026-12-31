// File: fn_tent.sqf
// Author: Paratus
// Description: Plants a tent down near the player.

params [
  ["_item", "", [""]]
];

private _class = switch (_item) do {
	case "tent1": {"Land_TentA_F"};
	case "tent2": {"Land_TentDome_F"};
};

private _vcap = switch (_item) do {
	case "tent1": {150};
	case "tent2": {200};
};

if ((player distance (getMarkerPos "city")) < 200 || (player distance (getMarkerPos "civ_spawn_3")) < 200 || (player distance (getMarkerPos "civ_spawn_4")) < 200 || (player distance (getMarkerPos "civ_spawn_2")) < 200) exitWith {["You are too close to a populated city to place a tent.", "basic"] spawn life_fnc_handleMessage};
if ((player distance (getMarkerPos "fed_reserve")) < 700) exitWith {["The Federal Reserve guards do not like you camping so close.", "basic"] spawn life_fnc_handleMessage};
if !([false, _item, 1] call life_fnc_handleInv) exitWith {};
closeDialog 0;

player playMove "AinvPknlMstpSnonWnonDnon_medic_1";
uiSleep 1.5;

private _tent = _class createVehicle (player modelToWorld [0, 3, 0]);
_tent setVariable ["ga_vinv", [[], 0], true];
_tent setVariable ["ga_owner", player, true];
_tent setVariable ["ga_placedItem", true, true];
_tent setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
_tent setVariable ["ga_vcap", _vcap, true];

titleText ["You pitch a tent nearby.","PLAIN DOWN"];
life_side_exp = life_side_exp + 15;
