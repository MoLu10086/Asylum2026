// File: fn_gangGarageGetVehicles.sqf
// Author: Mr. Slick
// Description: Returns all vehicles from gang garage

params [
	["_gangID", 0, [0]],
	["_playerObj", objNull, [objNull]],
	["_playerUID", "", [""]],
	["_carType", "", [""]]
];

// Make sure our player is in said gang
private _playerInGang = (_playerObj in ([_gangID] call life_fnc_getOnlineMembers));

if (_gangID isEqualTo 0 || isNull _playerObj || _playerUID isEqualTo "" || _carType isEqualTo "" || !_playerInGang) exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[[]] remoteExec ["life_fnc_gangGarageMenu", remoteExecutedOwner, false];
	};
};

private _query = format ["SELECT id, side, classname, type, gangid, alive, active, plate, color, insured, mods, vehwear, cus_plate FROM vehicles WHERE gangid='%1' AND alive='1' AND active='0' AND side='%2' AND type='%3' AND saleprice=0 AND isListedExchange=0 ORDER BY classname DESC", _gangID, "civ", _carType];
private _tickTime = diag_tickTime;
private _queryResult = [_query, 2, true] call RDB_fnc_asyncCall;

private "_new";
{
	// mods array
	_new = [_x select 10] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [10, _new];

	// vehwear array
	_new = [_x select 11] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [11, _new];
} forEach _queryResult;

if (_queryResult isEqualType "") exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[[]] remoteExec ["life_fnc_gangGarageMenu", remoteExecutedOwner, false];
	};
};

if (remoteExecutedOwner isEqualTo 0) exitWith {};
[_queryResult] remoteExec ["life_fnc_gangGarageMenu", remoteExecutedOwner, false];
