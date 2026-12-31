// File: fn_getVehicles.sqf
// Author: Tonic
// Description: Sends a request to query the database information and returns vehicles.

params [
	["_playerObj",objNull,[objNull]],
	["_type","",[""]]
];

if (isNull _playerObj) exitWith {};

private _playerUID = getPlayerUID _playerObj;
private _playerSide = side _playerObj;

if (_playerUID isEqualTo "" || _type isEqualTo "" || !(getPlayerUID _playerObj isEqualTo _playerUID)) exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[[]] remoteExec ["life_fnc_vehicleGarageMenu", remoteExecutedOwner, false];
	};
};

_playerSide = switch (_playerSide) do {
	case west: {"cop"};
	case civilian: {"civ"};
	case independent: {"med"};
	default {"Error"};
};

if (_playerSide isEqualTo "Error") exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[[]] remoteExec ["life_fnc_vehicleGarageMenu", remoteExecutedOwner, false];
	};
};

private _playerSide = if ((_playerSide isEqualTo "cop") && (call life_fnc_isDominationActive)) then {"srt"} else {_playerSide};

private _query = format["SELECT id, side, classname, type, pid, alive, active, plate, color, insured, mods, vehwear, cus_plate, alive FROM
    vehicles
WHERE
    pid = '%1'
    AND (
        (alive = '1' AND active = '0')
        OR
        (alive = '0' AND updated >= NOW() - INTERVAL 5 DAY)
    )
    AND side = '%2'
    AND type = '%3'
    AND saleprice = 0
    AND isListedExchange = 0
    AND gangid = 0
ORDER BY
    classname DESC;",_playerUID,_playerSide,_type];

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

//diag_log format["-------------- Get Garage Vehicles (%1) -------------",_playerUID];
//diag_log format["QUERY: %1",_query];
//diag_log format["Time to complete: %1 (in seconds)",(diag_tickTime - _tickTime)];
//diag_log format["Garage Query Result Count: %1",count _queryResult];
//diag_log "------------------------------------------------";

if (_queryResult isEqualType "") exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[[]] remoteExec ["life_fnc_vehicleGarageMenu", remoteExecutedOwner, false];
	};
};

if (remoteExecutedOwner isEqualTo 0) exitWith {};
[_queryResult] remoteExec ["life_fnc_vehicleGarageMenu", remoteExecutedOwner, false];
