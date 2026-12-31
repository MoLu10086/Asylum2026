// File: fn_vehicleInsure.sqf
// Author: friedrice
// Description: Marks a garaged vehicle as insured. Cover pays out once, in TON_fnc_clean1up, when the vehicle is destroyed - see the note there for why that is the only place.
//
//   The charge is taken client side before this is called, so every refusal below hands the money back
//   rather than leaving the player poorer. The row is matched on the caller's own UID, so a forged plate
//   can only ever reach something they already own.

params [
	["_playerObject", objNull, [objNull]],
	["_plate", -1, [0]],
	["_vehicleDisplayName", "", [""]],
	["_price", 0, [0]],
	["_bankBefore", -1, [0]]
];

if (isNull _playerObject) exitWith {};
if (_plate isEqualTo -1 || _vehicleDisplayName isEqualTo "") exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};

// The standard guard, same as every other vehicle function here.
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _playerUID = getPlayerUID _playerObject;
if (_playerUID isEqualTo "") exitWith {};

// remoteExecutedOwner is only readable in this scope, so the client id is bound here for the refusals below.
private _client = remoteExecutedOwner;

private _refuse = {
	params ["_msg"];
	[_msg, "basic"] remoteExec ["life_fnc_handleMessage", _client];
	if (_bankBefore >= 0) then {
		[["life_atmcash", _bankBefore], "life_fnc_netSetVar", _client, false] spawn life_fnc_MP;
	};
};

private _row = [format ["SELECT alive, active, insured FROM vehicles WHERE pid='%1' AND plate='%2'", _playerUID, _plate], 2] call RDB_fnc_asyncCall;
if !(_row isEqualType []) exitWith {["Could not read that vehicle from the garage. You have not been charged."] call _refuse};
if (_row isEqualTo []) exitWith {["That vehicle is not in your garage. You have not been charged."] call _refuse};

_row params [["_alive", 0], ["_active", -1], ["_insured", 0]];

if (_alive isEqualTo 0) exitWith {["That vehicle is destroyed and can no longer be insured. You have not been charged."] call _refuse};

// Cover is bought on a vehicle sitting in the garage. Insuring one that is already out would let a player buy cover from the phone mid-chase.
if !(_active isEqualTo 0) exitWith {["That vehicle is not in your garage. Store it before insuring it. You have not been charged."] call _refuse};

if (_insured isEqualTo 1) exitWith {["That vehicle is already insured. You have not been charged."] call _refuse};

[format ["UPDATE vehicles SET insured='1' WHERE pid='%1' AND plate='%2'", _playerUID, _plate], 1] call RDB_fnc_asyncCall;

[format ["Your %1 is now insured. If it is destroyed it will return to your garage fully repaired.", _vehicleDisplayName], "basic"] remoteExec ["life_fnc_handleMessage", _client];

["-VEHINSURED-", _playerObject, name _playerObject, format ["insured a %1 (%2) for $%3", _vehicleDisplayName, _plate, _price]] spawn TON_fnc_logIt;
