// File: fn_adminSpawns.sqf
// Author: Fitz
// Description: Server side handling of admin placed spawn points. The position is read off the requesting admin rather than passed in, so a client can't spoof a location.
// Markers are global and made here so the engine hands them to JIP clients too.

params [
	["_caseType", "", [""]],
	["_playerObject", objNull, [objNull]],
	["_arg", "", ["", 0]],
	["_markerColor", "ColorGreen", [""]],
	["_markerType", "Contact_dot1", [""]]
];

if (_caseType isEqualTo "" || isNull _playerObject) exitWith {};

// Keep the logs honest - the caller can't claim to be someone else
if (isRemoteExecuted && {(owner _playerObject) isNotEqualTo remoteExecutedOwner}) exitWith {};

private _limit = 5;

private _notify = {
	params ["_text"];
	[[_text, "basic"], "life_fnc_handleMessage", _playerObject] spawn life_fnc_MP;
};

// Wipe and redraw the lot so the marker names always line up with the SRV_adminSpawns indexes
private _drawMarkers = {
	for "_i" from 0 to (_limit - 1) do {
		private _marker = format ["adminspawn_%1", _i];
		if (_marker in allMapMarkers) then {deleteMarker _marker};
	};

	{
		_x params [
			["_name", "", [""]],
			["_pos", [0,0,0], [[]]],
			["_color", "ColorGreen", [""]],
			["_type", "Contact_dot1", [""]]
		];

		// Every global marker command broadcasts the whole marker state, so build it locally and let the closing global setMarkerText send the finished marker in one go. That last command must stay global or clients get no marker at all.
		private _marker = createMarkerLocal [format ["adminspawn_%1", _forEachIndex], _pos];
		_marker setMarkerShapeLocal "ICON";
		_marker setMarkerTypeLocal _type;
		_marker setMarkerSizeLocal [1.1, 1.1];
		_marker setMarkerColorLocal _color;
		_marker setMarkerAlphaLocal 1;
		_marker setMarkerText format ["Admin Spawn: %1", _name];
	} forEach SRV_adminSpawns;
};

switch (_caseType) do {

	case ("add"): {
		if ((count SRV_adminSpawns) >= _limit) exitWith {
			[format ["There are already %1 admin spawn points, delete one before adding another.", _limit]] call _notify;
		};

		if !(_arg isEqualType "") exitWith {};
		if (_arg isEqualTo "") exitWith {["That spawn point needs a name."] call _notify;};

		SRV_adminSpawns pushBack [_arg, getPosATL _playerObject, _markerColor, _markerType];
		publicVariable "SRV_adminSpawns";
		call _drawMarkers;

		[format ["Admin spawn point '%1' created, %2 of %3 in use.", _arg, count SRV_adminSpawns, _limit]] call _notify;
		["-ADMINEVENT-", _playerObject, name _playerObject, format ["created admin spawn point '%1' at %2, marker %3 %4, %5 of %6 in use", _arg, getPosATL _playerObject, _markerColor, _markerType, count SRV_adminSpawns, _limit]] call TON_fnc_logIt;
	};

	case ("delete"): {
		if !(_arg isEqualType 0) exitWith {};
		if (_arg < 0 || _arg >= (count SRV_adminSpawns)) exitWith {["That admin spawn point no longer exists."] call _notify;};

		private _name = (SRV_adminSpawns select _arg) param [0, "Unknown"];
		SRV_adminSpawns deleteAt _arg;
		publicVariable "SRV_adminSpawns";
		call _drawMarkers;

		[format ["Admin spawn point '%1' deleted, %2 of %3 in use.", _name, count SRV_adminSpawns, _limit]] call _notify;
		["-ADMINEVENT-", _playerObject, name _playerObject, format ["deleted admin spawn point '%1', %2 of %3 in use", _name, count SRV_adminSpawns, _limit]] call TON_fnc_logIt;
	};

	case ("clear"): {
		private _count = count SRV_adminSpawns;
		if (_count isEqualTo 0) exitWith {["There are no admin spawn points to delete."] call _notify;};

		SRV_adminSpawns = [];
		publicVariable "SRV_adminSpawns";
		call _drawMarkers;

		[format ["All %1 admin spawn points deleted.", _count]] call _notify;
		["-ADMINEVENT-", _playerObject, name _playerObject, format ["deleted all %1 admin spawn points", _count]] call TON_fnc_logIt;
	};
};
