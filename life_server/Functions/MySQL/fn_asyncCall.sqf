// File: fn_asyncCall.sqf
// Author: Tonic
// Description: Commits an asynchronous call to ExtDB

// Parameters:
// 0: STRING (Query to be ran).
// 1: INTEGER (1 = ASYNC + not return for update/insert, 2 = ASYNC + return for query's).
// 3: BOOL (True to return a single array, false to return multiple entries mainly for garage).

params [
	["_queryStmt","",[""]],
	["_mode",1,[0]],
	["_multiArr",false,[false]]
];

private _key = "extDB3" callExtension format["%1:%2:%3",_mode,(call life_sql_id),_queryStmt];

if (_mode isEqualTo 1) exitWith {true};

_key = parseSimpleArray _key;
_key = _key select 1;
private _queryResult = "extDB3" callExtension format ["4:%1", _key];

// Make sure the data is received
if (_queryResult isEqualTo "[3]") then {
	for "_i" from 0 to 1 step 0 do {
		if !(_queryResult isEqualTo "[3]") exitWith {};
		if (canSuspend) then {uiSleep 0.03};
		_queryResult = "extDB3" callExtension format ["4:%1", _key];
	};
};

if (_queryResult isEqualTo "[5]") then {
	private _loop = true;
	for "_i" from 0 to 1 step 0 do {
		_queryResult = "";
		for "_i" from 0 to 1 step 0 do {
			private _pipe = "extDB3" callExtension format ["5:%1", _key];
			if (_pipe isEqualTo "") exitWith {_loop = false};
			_queryResult = _queryResult + _pipe;
		};
		if !(_loop) exitWith {};
	};
};

_queryResult = parseSimpleArray _queryResult;
if ((_queryResult select 0) isEqualTo 0) exitWith {[]};
private _return = _queryResult select 1;

if (!_multiArr && !(_return isEqualTo [])) then {
	_return = _return select 0;
};

_return;
