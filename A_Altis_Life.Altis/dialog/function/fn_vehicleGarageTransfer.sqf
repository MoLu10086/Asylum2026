// File: fn_vehicleGarageTransfer.sqf
// Description: Opens the vehicle transfer dialog and handles ownership transfer to another online player.

params [
	["_data", [], [[]]]
];

disableSerialization;

if (_data isEqualTo []) exitWith {};

_data params [
	"_classname",
	"_plate",
	"_color",
	"_insured",
	"_mods",
	"_vehWear",
	"_customPlate",
	"_alive"
];

if (_alive isEqualTo 0) exitWith {
	["You cannot transfer a destroyed vehicle."] spawn life_fnc_handleMessage;
};

// Build same-side eligible player list (exclude self)
private _eligiblePlayers = playableUnits - [player];
_eligiblePlayers = _eligiblePlayers select {(side _x) isEqualTo (side player)};

if (_eligiblePlayers isEqualTo []) exitWith {
	["There are no other online players on your side to transfer this vehicle to."] spawn life_fnc_handleMessage;
};

// Open the transfer dialog
["ASY_vehicleTransfer"] call life_fnc_createDialog;
waitUntil {!isNull (findDisplay 100185)};

private _display = findDisplay 100185;
private _vehicleInfo = _display displayCtrl 100186;
private _playerList = _display displayCtrl 100187;
private _confirmButton = _display displayCtrl 100188;

// Show which vehicle is being transferred
private _vehInfo = [_classname] call life_fnc_fetchVehInfo;
private _displayName = _vehInfo select 3;
private _plateDisplay = if (_customPlate isEqualTo "") then {_plate} else {_customPlate};
_vehicleInfo ctrlSetStructuredText parseText format ["<t color='#FFFFFF'>Transferring: %1 (%2)</t>", _displayName, _plateDisplay];

// Populate the player listbox
{
	private _idx = _playerList lbAdd format ["%1", [name _x] call life_fnc_cleanName];
	_playerList lbSetData [_idx, getPlayerUID _x];
} forEach _eligiblePlayers;

// Wire confirm button
_confirmButton buttonSetAction "[] spawn life_fnc_vehicleGarageTransferConfirm;";

// Store transfer data so the confirm callback can access it
life_transferPendingData = _data;
