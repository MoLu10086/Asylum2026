// File: fn_updateHouseTrunk.sqf
// Author: Tonic
// Description: Updates the storage for a house blah blah

params [
	["_playerObject", objNull, [objNull]],
	["_house", objNull, [objNull]]
];

if (isNull _playerObject) exitWith {};
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
	
if (isNull _house) exitWith {};

// Get the trunk data and house id
private _vinv = _house getVariable ["ga_vinv", [[], 0]];
private _pinv = _house getVariable ["ga_pinv", [[], 0]];
private _houseID = _house getVariable ["ga_houseID", -1];
private _houseOwner = _house getVariable ["ga_homeOwner", "PID Error"];

if (_houseID isEqualTo -1) exitWith {}; //Dafuq?

// Clean out nils
private _cleanItemArray = [];
_vinv params ["_itemArray", "_totalItemCount"];

{ if (!isNil "_x") then { _cleanItemArray pushBack _x }; } forEach _itemArray;
_vinv set [0, _cleanItemArray];

// Prepare to store in the database
_vinv = [_vinv] call RDB_fnc_mresArray;
_pinv = [_pinv] call RDB_fnc_mresArray;

// Create the query statement
private _query = format["UPDATE %1 SET virt_inv='%2', phys_inv='%3' WHERE id='%4'", SRV_houseTable, _vinv, _pinv, _houseID];
format ["-SRVTRUNK(%1) - %5(%2) POS:%6 - %3 - %4", SRV_houseTable, _houseID, _vinv, _pinv, _houseOwner, getposATL _house] call A3Log;

// Send to extDB3
[_query, 1] call RDB_fnc_asyncCall;
