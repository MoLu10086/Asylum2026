// File: fn_updateRequest.sqf
// Author: Tonic
params [
  ["_playerObject", objNull, [objNull]],
  ["_name", "", [""]],
  ["_side", sideUnknown, [civilian]],
  ["_cash", 0, [0]],
  ["_bank", 5000, [0]],
  ["_talents", [], [[]]],
  ["_talExp", 0, [0]],
  ["_coords", [], [[]]]
];

if (isNull _playerObject) exitWith {};

private _uid = getPlayerUID _playerObject;
if (_uid isEqualTo "" || _name isEqualTo "") exitWith {};

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

format ["-SyncRequest- %1 (%2) requested sync. Side: %3 | Cash: %4 | Bank: %5 | Position: %6", _name, _uid, _side, [_cash] call life_fnc_numberText, [_bank] call life_fnc_numberText, _coords] call TON_fnc_diagLog;

// Parse and setup some data.
_name = [_name] call RDB_fnc_mresString;
_cash = [_cash] call RDB_fnc_numberSafe;
_bank = [_bank] call RDB_fnc_numberSafe;
_talents = [_talents] call RDB_fnc_mresArray;
_talExp = [_talExp] call RDB_fnc_numberSafe;

private _query = switch (true) do {
  case (_side isEqualTo civilian && ASY_Server isEqualTo 2): {format ["UPDATE players SET name='%1', cash='%2', bankacc='%3', civ_talents='%4', civ_exp='%5' WHERE playerid='%6'", _name, _cash, _bank, _talents, _talExp, _uid];};
  case (_side isEqualTo civilian && ASY_Server isEqualTo 1): {format ["UPDATE players SET name='%1', cash='%2', bankacc='%3', coords='%4', civ_talents='%5', civ_exp='%6' WHERE playerid='%7'", _name, _cash, _bank, _coords, _talents, _talExp, _uid];};
  case (_side isEqualTo west): {format ["UPDATE players SET name='%1', cash='%2', bankacc='%3', cop_talents='%4', cop_exp='%5' WHERE playerid='%6'", _name, _cash, _bank, _talents, _talExp, _uid];};
  case (_side isEqualTo independent): {format ["UPDATE players SET name='%1', cash='%2', bankacc='%3', med_talents='%4', med_exp='%5' WHERE playerid='%6'", _name, _cash, _bank, _talents, _talExp, _uid];};
};

[_query, 1] call RDB_fnc_asyncCall;
