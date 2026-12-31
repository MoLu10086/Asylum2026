// File: fn_setCleanTime.sqf
params [
	["_object", objNull, [objNull]],
	["_time", 900, [0]]
];
if (isNull _object) exitWith {};
if (call life_fnc_isDominationActive) exitWith {
	_object setVariable ["ga_dom_objectCleanTime", serverTime + _time, 2];
};

// See if it's already in the array, if so increment the time since it was tinkered with?
private _index = SRV_cleanUpArray findIf {(_x select 0) isEqualTo _object};

if !(_index isEqualTo -1) then {
	(SRV_cleanUpArray select _index) set [1, serverTime + _time];
} else {
	_time = serverTime + _time;
	SRV_cleanUpArray pushBack [_object, _time];
};
