// File: fn_srvVehicleTransfer.sqf
// Description: Transfers vehicle ownership from one player to another (personal garages only)
// Fee is handled client-side via life_fnc_debitCard

// The plate is a NUMBER - fn_vehicleCreate makes it with round(random 999998) and it comes back out of
// an INT column. Typing it [""] made params discard the argument and the guard below dropped every transfer.
params [
	["_playerObject", objNull, [objNull]],
	["_receiverUID", "", [""]],
	["_receiverName", "", [""]],
	["_plate", -1, [0]]
];

if (isNull _playerObject) exitWith {};
if (_receiverUID isEqualTo "" || _plate < 0) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};

// The standard guard, same as every other vehicle function here.
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

// Taken from the caller, never from the payload: a forged plate can then only ever reach a vehicle
// the caller already owns, because the row below is matched on this UID.
private _senderUID = getPlayerUID _playerObject;
if (_senderUID isEqualTo "") exitWith {};
if (_senderUID isEqualTo _receiverUID) exitWith {};

// Check that sender still owns this vehicle in garage
private _checkQuery = format ["SELECT side FROM vehicles WHERE pid='%1' AND plate='%2' AND alive=1 AND active=0 AND isListedExchange = 0 AND gangid=0 AND saleprice=0 LIMIT 1", _senderUID, _plate];
// Single row, so no _multiArr -- asyncCall flattens it and _side below is the value, not a one-element array.
private _checkResult = [_checkQuery, 2] call RDB_fnc_asyncCall;

if (count _checkResult isEqualTo 0) exitWith {
	if (remoteExecutedOwner isNotEqualTo 0) then {
		["Transfer failed: vehicle no longer in your garage.", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
	};
};

private _side = _checkResult select 0;

// Transfer ownership: update pid to receiver UID and reset color
// insured='0' with the handover, for the same reason TON_fnc_vehOwnerSwap clears it on a chop shop claim: cover belongs to the person who bought it.
private _transferQuery = format ["UPDATE vehicles SET pid='%1', color=-1, insured='0' WHERE pid='%2' AND plate='%3' AND alive=1 AND active=0", _receiverUID, _senderUID, _plate];
[_transferQuery, 1] call RDB_fnc_asyncCall;

// Log the transfer
[["-VEHICLE_TRANSFER-", objNull, "System", format ["Vehicle (plate: %1, side: %2) transferred from %3 to %4", _plate, _side, _senderUID, _receiverUID]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

// Notify sender
if (remoteExecutedOwner isNotEqualTo 0) then {
	[format ["Vehicle successfully transferred to %1!", _receiverName], "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
};

// Notify receiver if online
private _receiverObj = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _receiverUID}, objNull];
if (!isNull _receiverObj) then {
	["You have received a vehicle transfer! Check your garage.", "basic"] remoteExec ["life_fnc_handleMessage", _receiverObj];
};
