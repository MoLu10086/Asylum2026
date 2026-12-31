// File: fn_handleWireTransfer.sqf
// Author: WitZ
// Description: Do the wiretransfer stuff.
params [
	["_value", 0, [0]],
	["_sender", objNull, [objNull]],
	["_receiver", objNull, [objNull]],
	["_transferBank", 0, [0]],
	["_nearATMs", [], [[]]],
	["_adminGive", false, [false]]
];

if (isNull _sender || isNull _receiver || _value isEqualTo 0 || remoteExecutedOwner isEqualTo 0) exitWith {};

if ([_sender, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _isAdmin = (getPlayerUID _sender) in SRV_adminList;

if (_sender isEqualTo _receiver && {!_isAdmin}) exitWith {
	//["-HACKEDMONEY-", _sender, name _sender, format ["tried to wiretransfer $%1 to themselves at position %2.", [_value] call life_fnc_numberText, getPosATL player]] spawn TON_fnc_logIt;
	[_sender, [110, [_value] call life_fnc_numberText, str (getPosATL _sender)]] spawn TON_fnc_wacServer;
};

if (_value < 100) exitWith {
	//["-HACKEDMONEY-", _sender, name _sender, format ["tried to wiretransfer $%1 to %2 (%3) while minimum send fund is $100 at position %4.", [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, getPosATL _sender]] spawn TON_fnc_logIt;
	[_sender, [111, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, str (getPosATL _sender)]] spawn TON_fnc_wacServer;
};

// Bad money checks
if (_value > _transferBank) exitWith {
	//["-HACKEDMONEY-", _sender, name _sender, format ["tried to wiretransfer $%1 to %2 (%3) without having enough funds at position %4.", [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, getPosATL _sender]] spawn TON_fnc_logIt;
	[_sender, [112, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, str (getPosATL _sender)]] spawn TON_fnc_wacServer;
};

// High Value Checks
if (_value > 999999) exitWith {
	//["-HACKEDMONEY-", _sender, name _sender, format ["tried to wiretransfer $%1 to %2 (%3), over the allowed limit, at position %4.", [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, getPosATL _sender]] spawn TON_fnc_logIt;
	[_sender, [113, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, str (getPosATL _sender)]] spawn TON_fnc_wacServer;
};

// Nearby ATM checks
if ((count _nearATMs) isEqualTo 0) exitWith {
	//["-HACKEDMONEY-", _sender, name _sender, format ["tried to wiretransfer $%1 to %2 (%3) without an ATM nearby at position %4.", [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, getPosATL _sender]]  spawn life_fnc_MP;
	[_sender, [114, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, str (getPosATL _sender)]] spawn TON_fnc_wacServer;
};

//  All checks above are useless since the they trust the client to send the real data, checks below use database
if (_adminGive && !_isAdmin) exitWith {
	[_sender, [118, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver]] spawn TON_fnc_wacServer;
};

private _playerID = getPlayerUID _sender;
if !(isNil "_playerID") then { _playerID = [_playerID] call RDB_fnc_mresString; };
if ((_playerID isEqualTo "")) exitWith {};
private _queryResult = [format ["SELECT bankacc FROM players WHERE playerid='%1'", _playerID], 2, false] call RDB_fnc_asyncCall;
private _realPreBankBalance = _queryResult select 0;

if ((_value > _realPreBankBalance) && !_adminGive) exitWith {
	[_sender, [116, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, [_realPreBankBalance] call life_fnc_numberText, str (getPosATL _sender)]] spawn TON_fnc_wacServer;
};
if ((_transferBank > _realPreBankBalance) && !_adminGive) exitWith {
	[_sender, [115, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver, [_transferBank] call life_fnc_numberText, [_realPreBankBalance] call life_fnc_numberText, str (getPosATL _sender)]] spawn TON_fnc_wacServer;
};
if ((_playerID in SRV_recentWireTransfers) && !(_adminGive) && {SRV_recentWireTransfers get _playerID > serverTime - 3}) exitWith {
		[_sender, [117, [_value] call life_fnc_numberText, name _receiver, getPlayerUID _receiver]] spawn TON_fnc_wacServer;
};

SRV_recentWireTransfers set [_playerID, serverTime];

if (!_adminGive) then {
	// Take money
	private _tax = ceil (_value * 0.01);
	private _reversedValue = ((_value + _tax) * -1);
	[3, _reversedValue, "wiretransfer"] remoteExec [ "life_fnc_adjustMoney", _sender ];
};

// Give money
[_value, _sender] remoteExec ["life_fnc_clientWireTransfer", _receiver];