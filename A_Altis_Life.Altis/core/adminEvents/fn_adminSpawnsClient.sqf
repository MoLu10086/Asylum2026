// File: fn_adminSpawnsClient.sqf
// Author: Fitz
// Description: Admin UI for placing and removing admin spawn points. The markers are global and drawn server side in TON_fnc_adminSpawns, so JIP clients get them too.

params [
	["_caseType", "", [""]]
];

private _markerLimit = 5;
private _spawns = if (isNil "SRV_adminSpawns") then {[]} else {SRV_adminSpawns};

if !(((call life_adminLevel) >= 3) || ((call life_eventCoordinatorLevel) >= 1)) exitWith {
	["Insufficient permissions", "basic"] spawn life_fnc_handleMessage;
};

switch (_caseType) do {

	case ("add"): {
		if ((count _spawns) >= _markerLimit) exitWith {
			[format ["There are already %1 admin spawn points, delete one before adding another.", _markerLimit], "basic"] spawn life_fnc_handleMessage;
		};

		private _action = [
			"Create an admin spawn point at your current location?",
			"Admin Spawn Add",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if !(_action) exitWith {};

		["<t align='center'>Enter a name for this spawn point.</t>", "Admin Spawn Name", "Submit"] call life_fnc_inputMenu;
		if (life_input_response isEqualTo "") exitWith {["You failed to enter a name.", "basic"] spawn life_fnc_handleMessage;};

		private _name = life_input_response;
		life_input_response = "";

		private _markerColor = ["pickColor"] call life_fnc_adminMarkerCfg;
		if (_markerColor isEqualTo "") exitWith {["You didn't pick a marker color.", "basic"] spawn life_fnc_handleMessage;};

		private _markerType = ["pickType"] call life_fnc_adminMarkerCfg;
		if (_markerType isEqualTo "") exitWith {["You didn't pick a marker icon.", "basic"] spawn life_fnc_handleMessage;};

		[["add", player, _name, _markerColor, _markerType], "TON_fnc_adminSpawns", 2] spawn life_fnc_MP;
	};

	case ("delete"): {
		if (_spawns isEqualTo []) exitWith {["There are no admin spawn points to delete.", "basic"] spawn life_fnc_handleMessage;};

		private _list = [];
		{
			_list pushBack [_x param [0, "Unknown"], str _forEachIndex];
		} forEach _spawns;

		["<t align='center'>Choose the spawn point to delete.</t>", "Delete Admin Spawn", _list, "Delete"] call life_fnc_selectMenu;
		if (life_input_response isEqualTo "") exitWith {["You didn't pick a spawn point.", "basic"] spawn life_fnc_handleMessage;};

		private _index = floor (parseNumber life_input_response);
		life_input_response = "";

		if (_index < 0 || _index >= (count _spawns)) exitWith {["That isn't one of the listed spawn points.", "basic"] spawn life_fnc_handleMessage;};

		[["delete", player, _index], "TON_fnc_adminSpawns", 2] spawn life_fnc_MP;
	};

	case ("clear"): {
		if (_spawns isEqualTo []) exitWith {["There are no admin spawn points to delete.", "basic"] spawn life_fnc_handleMessage;};

		private _action = [
			format ["Delete all %1 admin spawn points?", count _spawns],
			"Admin Spawn Clear",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if !(_action) exitWith {};

		[["clear", player, 0], "TON_fnc_adminSpawns", 2] spawn life_fnc_MP;
	};
};
