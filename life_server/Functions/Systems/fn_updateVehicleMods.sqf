//	File: fn_updateVehicleMods
//	Author: Jesse "tkcjesse"
//	[[getPlayerUID player, _classname, _plate, _updateMods, _color, _customPlate], "TON_fnc_updateVehicleMods", 2] call life_fnc_MP;
params [
	["_uid", "", [""]],
	["_classname", "", [""]],
	["_plate", -2, [0]],
	["_updateMods", [], [[]]],
	["_color", 0, [0]],
	["_customPlate", "", [""]],
	["_isGangGarage", false, [false]],
	["_gangID", -1, [0]]
];

if (_uid isEqualTo "" || _plate isEqualTo -2 || _updateMods isEqualTo []) exitWith {};
if (_isGangGarage && _gangID isEqualTo -1) exitWith {};

_customPlate = [_customPlate] call RDB_fnc_mresString;

if (_isGangGarage) then {
	[format ["UPDATE vehicles SET mods='%1', color='%2', cus_plate='%3' WHERE gangid='%4' AND plate='%5' AND classname='%6'", [_updateMods] call RDB_fnc_mresArray, _color, _customPlate, _gangID, _plate, _classname], 1] call RDB_fnc_asyncCall;
} else {
	[format ["UPDATE vehicles SET mods='%1', color='%2', cus_plate='%3' WHERE pid='%4' AND plate='%5' AND classname='%6'", [_updateMods] call RDB_fnc_mresArray, _color, _customPlate, _uid, _plate, _classname], 1] call RDB_fnc_asyncCall;
};

if !(remoteExecutedOwner isEqualTo 0) then {
	[["Your vehicle has been successfully modified.", "basic"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;
};
