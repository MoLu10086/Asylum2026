// File: fn_vehicleGarageTransferConfirm.sqf
// Description: Confirms vehicle transfer and sends to server.

disableSerialization;

private _display = findDisplay 100185;
if (isNull _display) exitWith {};

private _playerList = _display displayCtrl 100187;
private _selectedIndex = lbCurSel _playerList;

if (_selectedIndex isEqualTo -1) exitWith {
	["Please select a player to transfer the vehicle to."] spawn life_fnc_handleMessage;
};

private _receiverUID = _playerList lbData _selectedIndex;
private _receiverName = _playerList lbText _selectedIndex;

if (_receiverUID isEqualTo "" || _receiverName isEqualTo "") exitWith {
	["Invalid player selection. Please try again."] spawn life_fnc_handleMessage;
};

if (isNil {life_transferPendingData}) exitWith {
	["Transfer data lost. Please try again."] spawn life_fnc_handleMessage;
};

private _data = life_transferPendingData;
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

// Calculate transfer fee (5% of vehicle value)
private _vehCfgRow = ["getVehicleRowParsed", "", _classname] call life_fnc_vehicleConfig;
private _sellPrice = if (_vehCfgRow isEqualTo []) then {0} else {_vehCfgRow select 8};
private _transferFee = ceil(_sellPrice * 0.05);

// Attempt to deduct the transfer fee using debit card (handles cash → debit card → bank fallback)
if !([_transferFee] call life_fnc_debitCard) exitWith {
	closeDialog 0;
	private _formattedFee = [_transferFee] call life_fnc_numberText;
	["Transfer failed: insufficient funds. Transfer fee: $" + _formattedFee, "error"] spawn life_fnc_handleMessage;
	life_transferPendingData = nil;
};

["Transferring vehicle to " + _receiverName + " (fee: $" + ([_transferFee] call life_fnc_numberText) + ")..."] spawn life_fnc_handleMessage;

// Immediately remove from garage list (prevent lag exploits)
private _garageDisplay = findDisplay 100150;
if (!isNull _garageDisplay) then {
	private _vehicleList = _garageDisplay displayCtrl 100151;
	private _selectedVehicle = lbCurSel _vehicleList;
	if (_selectedVehicle isNotEqualTo -1) then {
		_vehicleList lbDelete _selectedVehicle;
	};
};

closeDialog 0;

// Send transfer request to server (no money handling needed, debitCard already handled it).
// The object, not the UID: the server derives the sender from it and checks it against remoteExecutedOwner, as TON_fnc_vehicleInsure does.
[[player, _receiverUID, _receiverName, _plate], "TON_fnc_srvVehicleTransfer", 2] spawn life_fnc_MP;

// Set cooldown to prevent garage reopening for 3 seconds (prevents duping with lag)
life_vehicleGarageCooldown = time + 3;

life_transferPendingData = nil;
